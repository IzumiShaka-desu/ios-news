import Foundation

enum NewsEndpoint {
    /// GET /v2/top-headlines/sources. NewsAPI returns every source at once (no paging).
    case sources(category: NewsCategory)
    /// GET /v2/everything filtered by one source, with optional keyword search.
    case articles(sourceID: String, query: String?, page: Int, pageSize: Int)

    var path: String {
        switch self {
        case .sources: "/v2/top-headlines/sources"
        case .articles: "/v2/everything"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case let .sources(category):
            return [URLQueryItem(name: "category", value: category.rawValue)]

        case let .articles(sourceID, query, page, pageSize):
            var items = [
                URLQueryItem(name: "sources", value: sourceID),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "pageSize", value: String(pageSize)),
                URLQueryItem(name: "sortBy", value: "publishedAt"),
            ]
            if let query, !query.isEmpty {
                items.append(URLQueryItem(name: "q", value: query))
            }
            return items
        }
    }
}
