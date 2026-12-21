import SwiftUI

@MainActor
@Observable
final class CategoriesPresenter {
    private(set) var categories: [NewsCategory] = []

    private let interactor: CategoriesInteractorProtocol
    private let router: CategoriesRouterProtocol

    init(interactor: CategoriesInteractorProtocol, router: CategoriesRouterProtocol) {
        self.interactor = interactor
        self.router = router
    }

    func onAppear() {
        guard categories.isEmpty else { return }
        categories = interactor.fetchCategories()
    }

    func destination(for category: NewsCategory) -> AnyView {
        router.makeSourcesView(for: category)
    }
}
