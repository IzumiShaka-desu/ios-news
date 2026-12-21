import SwiftUI

@MainActor
final class ArticlesRouter: ArticlesRouterProtocol {
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    static func createModule(source: Source, dependencies: AppDependencies) -> some View {
        let router = ArticlesRouter(dependencies: dependencies)
        let interactor = ArticlesInteractor(apiClient: dependencies.apiClient)
        let presenter = ArticlesPresenter(source: source, interactor: interactor, router: router)
        return ArticlesView(presenter: presenter)
    }

    func makeArticleDetailView(for article: Article) -> AnyView {
        AnyView(ArticleDetailRouter.createModule(article: article))
    }
}
