import Foundation

/// NewsAPI has a fixed set of categories, so there is no endpoint for them.
enum NewsCategory: String, CaseIterable, Identifiable, Hashable, Sendable {
    case business
    case entertainment
    case general
    case health
    case science
    case sports
    case technology

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var systemImage: String {
        switch self {
        case .business: "briefcase"
        case .entertainment: "film"
        case .general: "newspaper"
        case .health: "heart.text.square"
        case .science: "atom"
        case .sports: "sportscourt"
        case .technology: "cpu"
        }
    }
}
