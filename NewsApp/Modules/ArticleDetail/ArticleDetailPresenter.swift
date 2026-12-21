import Foundation

@MainActor
@Observable
final class ArticleDetailPresenter {
    let article: Article

    private(set) var isLoading = true
    private(set) var errorMessage: String?
    /// Changing this recreates the web view, which is how "Try Again" reloads it.
    private(set) var reloadToken = UUID()

    private let router: ArticleDetailRouterProtocol

    init(article: Article, router: ArticleDetailRouterProtocol) {
        self.article = article
        self.router = router
    }

    var url: URL? { article.articleURL }

    var title: String { article.source.name ?? "Article" }

    func didStartLoading() {
        isLoading = true
        errorMessage = nil
    }

    func didFinishLoading() {
        isLoading = false
    }

    func didFailLoading(_ error: Error) {
        let nsError = error as NSError
        // -999 fires when a page redirects or a new load starts; it is not a real failure.
        guard nsError.code != NSURLErrorCancelled else { return }
        isLoading = false
        errorMessage = nsError.code == NSURLErrorNotConnectedToInternet
            ? NetworkError.noConnection.userMessage
            : "This article couldn't be loaded."
    }

    func retry() {
        errorMessage = nil
        isLoading = true
        reloadToken = UUID()
    }

    func openInBrowser() {
        guard let url else { return }
        router.openInBrowser(url)
    }
}
