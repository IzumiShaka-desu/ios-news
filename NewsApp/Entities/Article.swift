import Foundation

struct Article: Decodable, Identifiable, Hashable, Sendable {
    struct SourceInfo: Decodable, Hashable, Sendable {
        let id: String?
        let name: String?
    }

    let source: SourceInfo
    let author: String?
    let title: String?
    let description: String?
    // URLs are decoded as String on purpose: one malformed URL must not fail the whole page.
    let url: String
    let urlToImage: String?
    let publishedAt: String?
    let content: String?

    var id: String { url }

    var displayTitle: String {
        guard let title, !title.trimmingCharacters(in: .whitespaces).isEmpty else { return "Untitled" }
        return title
    }

    var articleURL: URL? { URL(string: url) }

    var imageURL: URL? { urlToImage.flatMap { URL(string: $0) } }

    var publishedDate: Date? { publishedAt.flatMap(Self.parseDate) }

    /// NewsAPI keeps placeholders for articles removed by the publisher.
    var isRemoved: Bool { title == "[Removed]" || url == "https://removed.com" }

    private static func parseDate(_ string: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: string) { return date }
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: string)
    }
}
