import Foundation

final class SourcesInteractor: SourcesInteractorProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchSources(category: NewsCategory) async throws -> [Source] {
        let response: SourcesResponse = try await apiClient.send(.sources(category: category))
        return response.sources
    }
}
