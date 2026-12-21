import SwiftUI

struct ArticlesPage {
    let articles: [Article]
    /// Raw item count from the API before removed articles were filtered out.
    let fetchedCount: Int
    let totalResults: Int
}

protocol ArticlesInteractorProtocol {
    func fetchArticles(sourceID: String, query: String?, page: Int, pageSize: Int) async throws -> ArticlesPage
}

@MainActor
protocol ArticlesRouterProtocol {
    func makeArticleDetailView(for article: Article) -> AnyView
}
