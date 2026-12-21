import Foundation

final class CategoriesInteractor: CategoriesInteractorProtocol {
    func fetchCategories() -> [NewsCategory] {
        NewsCategory.allCases
    }
}
