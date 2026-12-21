import SwiftUI
import UIKit

@MainActor
final class ArticleDetailRouter: ArticleDetailRouterProtocol {
    static func createModule(article: Article) -> some View {
        let presenter = ArticleDetailPresenter(article: article, router: ArticleDetailRouter())
        return ArticleDetailView(presenter: presenter)
    }

    func openInBrowser(_ url: URL) {
        UIApplication.shared.open(url)
    }
}
