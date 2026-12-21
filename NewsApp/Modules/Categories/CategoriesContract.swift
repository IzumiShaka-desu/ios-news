import SwiftUI

// VIPER contract for the Categories module.
// View -> Presenter -> Interactor (data) / Router (navigation + module assembly).

protocol CategoriesInteractorProtocol {
    func fetchCategories() -> [NewsCategory]
}

@MainActor
protocol CategoriesRouterProtocol {
    func makeSourcesView(for category: NewsCategory) -> AnyView
}
