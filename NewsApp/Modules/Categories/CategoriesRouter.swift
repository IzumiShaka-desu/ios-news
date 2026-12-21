import SwiftUI

@MainActor
final class CategoriesRouter: CategoriesRouterProtocol {
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    /// Module assembly: wires View, Presenter, Interactor and Router together.
    static func createModule(dependencies: AppDependencies) -> some View {
        let router = CategoriesRouter(dependencies: dependencies)
        let presenter = CategoriesPresenter(interactor: CategoriesInteractor(), router: router)
        return CategoriesView(presenter: presenter)
    }

    func makeSourcesView(for category: NewsCategory) -> AnyView {
        AnyView(SourcesRouter.createModule(category: category, dependencies: dependencies))
    }
}
