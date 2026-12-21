import Foundation

// This module has no Interactor: the article is already loaded and the web view
// fetches the page itself, so there is no business logic to put there.

@MainActor
protocol ArticleDetailRouterProtocol {
    func openInBrowser(_ url: URL)
}
