import SwiftUI

/// The sources endpoint returns everything in one response, so search and endless
/// scrolling are done on the client: filter the full list, then reveal it page by page.
@MainActor
@Observable
final class SourcesPresenter {
    let category: NewsCategory

    var searchQuery = "" {
        didSet { applyFilter() }
    }

    private(set) var state: ViewState = .idle
    private(set) var visibleSources: [Source] = []
    private var filteredSources: [Source] = []

    @ObservationIgnored private var allSources: [Source] = []
    @ObservationIgnored private var hasLoaded = false

    private let pageSize: Int
    private let interactor: SourcesInteractorProtocol
    private let router: SourcesRouterProtocol

    init(
        category: NewsCategory,
        interactor: SourcesInteractorProtocol,
        router: SourcesRouterProtocol,
        pageSize: Int = 10
    ) {
        self.category = category
        self.interactor = interactor
        self.router = router
        self.pageSize = pageSize
    }

    var canLoadMore: Bool { visibleSources.count < filteredSources.count }

    /// Every source matching the current search, including the ones not revealed yet.
    var matchCount: Int { filteredSources.count }

    func onAppear() async {
        guard state == .idle else { return }
        await load()
    }

    func retry() async {
        await load()
    }

    func loadMoreIfNeeded(currentItem: Source) {
        guard currentItem.id == visibleSources.last?.id, canLoadMore else { return }
        let nextCount = min(visibleSources.count + pageSize, filteredSources.count)
        visibleSources = Array(filteredSources.prefix(nextCount))
    }

    func destination(for source: Source) -> AnyView {
        router.makeArticlesView(for: source)
    }

    private func load() async {
        state = .loading
        do {
            allSources = try await interactor.fetchSources(category: category)
            hasLoaded = true
            applyFilter()
        } catch {
            state = .failed(NetworkError.message(for: error))
        }
    }

    private func applyFilter() {
        guard hasLoaded else { return }
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        filteredSources = query.isEmpty
            ? allSources
            : allSources.filter {
                $0.name.localizedCaseInsensitiveContains(query)
                    || ($0.description?.localizedCaseInsensitiveContains(query) ?? false)
            }
        visibleSources = Array(filteredSources.prefix(pageSize))
        state = filteredSources.isEmpty ? .empty : .loaded
    }
}
