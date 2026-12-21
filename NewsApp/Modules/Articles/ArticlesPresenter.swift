import SwiftUI

@MainActor
@Observable
final class ArticlesPresenter {
    let source: Source
    var searchQuery = ""

    private(set) var state: ViewState = .idle
    private(set) var articles: [Article] = []
    private(set) var hasMorePages = true
    private(set) var isLoadingMore = false
    /// Error shown in the list footer when there are already articles on screen.
    private(set) var inlineError: String?
    /// True when paging stopped because the developer plan only returns 100 results.
    private(set) var reachedPlanLimit = false

    @ObservationIgnored private var currentPage = 0
    @ObservationIgnored private var loadedItemCount = 0
    @ObservationIgnored private var activeQuery: String?
    /// Bumped on every reload so responses from an older query are ignored.
    @ObservationIgnored private var generation = 0

    private let pageSize: Int
    private let debounce: Duration
    private let interactor: ArticlesInteractorProtocol
    private let router: ArticlesRouterProtocol

    init(
        source: Source,
        interactor: ArticlesInteractorProtocol,
        router: ArticlesRouterProtocol,
        pageSize: Int = 20,
        debounce: Duration = .milliseconds(500)
    ) {
        self.source = source
        self.interactor = interactor
        self.router = router
        self.pageSize = pageSize
        self.debounce = debounce
    }

    private var normalizedQuery: String {
        searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Called from `.task(id: searchQuery)`. Loads immediately the first time,
    /// debounces later changes, and does nothing when coming back from the detail screen.
    func searchQueryChanged() async {
        let query = normalizedQuery
        guard query != activeQuery else { return }
        if activeQuery != nil {
            do {
                try await Task.sleep(for: debounce)
            } catch {
                return
            }
        }
        activeQuery = query
        await reload()
    }

    /// - Parameter showLoading: false for pull-to-refresh, so the current list stays visible.
    func reload(showLoading: Bool = true) async {
        generation += 1
        let gen = generation
        currentPage = 0
        loadedItemCount = 0
        hasMorePages = true
        isLoadingMore = false
        inlineError = nil
        reachedPlanLimit = false
        if showLoading {
            articles = []
            state = .loading
        }
        await fetchPage(1, generation: gen)
    }

    func loadMoreIfNeeded(currentItem: Article) async {
        guard currentItem.id == articles.last?.id else { return }
        await loadMore()
    }

    func loadMore() async {
        guard state == .loaded, hasMorePages, !isLoadingMore else { return }
        let gen = generation
        isLoadingMore = true
        inlineError = nil
        await fetchPage(currentPage + 1, generation: gen)
        if gen == generation { isLoadingMore = false }
    }

    func destination(for article: Article) -> AnyView {
        router.makeArticleDetailView(for: article)
    }

    private func fetchPage(_ page: Int, generation gen: Int) async {
        do {
            let query = activeQuery ?? ""
            let result = try await interactor.fetchArticles(
                sourceID: source.id,
                query: query.isEmpty ? nil : query,
                page: page,
                pageSize: pageSize
            )
            guard gen == generation else { return }

            currentPage = page
            if page == 1 {
                loadedItemCount = result.fetchedCount
                articles = Self.removingDuplicates(result.articles, existing: [])
            } else {
                loadedItemCount += result.fetchedCount
                articles += Self.removingDuplicates(result.articles, existing: articles)
            }
            hasMorePages = result.fetchedCount > 0 && loadedItemCount < result.totalResults
            state = articles.isEmpty ? .empty : .loaded
        } catch {
            guard gen == generation else { return }
            handle(error, page: page)
        }
    }

    private func handle(_ error: Error, page: Int) {
        if let networkError = error as? NetworkError {
            switch networkError {
            case .cancelled:
                return
            case .maximumResultsReached:
                // Free plan limit: treat it as the end of the list, not as an error.
                hasMorePages = false
                reachedPlanLimit = !articles.isEmpty
                state = articles.isEmpty ? .empty : .loaded
                return
            default:
                break
            }
        }
        if error is CancellationError { return }

        let message = NetworkError.message(for: error)
        if articles.isEmpty {
            state = .failed(message)
        } else {
            inlineError = message
        }
    }

    /// `/everything` can return the same article on two pages; duplicate IDs break `ForEach`.
    private static func removingDuplicates(_ newArticles: [Article], existing: [Article]) -> [Article] {
        var seen = Set(existing.map(\.id))
        return newArticles.filter { seen.insert($0.id).inserted }
    }
}
