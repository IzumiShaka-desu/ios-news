import SwiftUI

@MainActor
final class SourcesRouter: SourcesRouterProtocol {
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    static func createModule(category: NewsCategory, dependencies: AppDependencies) -> some View {
        let router = SourcesRouter(dependencies: dependencies)
        let interactor = SourcesInteractor(apiClient: dependencies.apiClient)
        let presenter = SourcesPresenter(category: category, interactor: interactor, router: router)
        return SourcesView(presenter: presenter)
    }

    func makeArticlesView(for source: Source) -> AnyView {
        AnyView(ArticlesRouter.createModule(source: source, dependencies: dependencies))
    }
}
