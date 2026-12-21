import Foundation

struct SourcesResponse: Decodable {
    let sources: [Source]
}

struct ArticlesResponse: Decodable {
    let totalResults: Int
    let articles: [Article]
}

struct NewsAPIErrorResponse: Decodable {
    let code: String?
    let message: String?
}
