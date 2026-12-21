import SwiftUI

protocol SourcesInteractorProtocol {
    func fetchSources(category: NewsCategory) async throws -> [Source]
}

@MainActor
protocol SourcesRouterProtocol {
    func makeArticlesView(for source: Source) -> AnyView
}
