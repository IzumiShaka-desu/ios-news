import Foundation

/// Screen-level state shared by every list module.
enum ViewState: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case failed(String)
}
