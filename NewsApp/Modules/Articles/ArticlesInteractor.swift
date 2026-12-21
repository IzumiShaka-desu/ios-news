import Foundation

final class ArticlesInteractor: ArticlesInteractorProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchArticles(sourceID: String, query: String?, page: Int, pageSize: Int) async throws -> ArticlesPage {
        let response: ArticlesResponse = try await apiClient.send(
            .articles(sourceID: sourceID, query: query, page: page, pageSize: pageSize)
        )
        return ArticlesPage(
            articles: response.articles.filter { !$0.isRemoved },
            fetchedCount: response.articles.count,
            totalResults: response.totalResults
        )
    }
}
