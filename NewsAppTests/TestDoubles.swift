import SwiftUI
@testable import NewsApp

final class MockSourcesInteractor: SourcesInteractorProtocol {
    var result: Result<[Source], Error>

    init(result: Result<[Source], Error>) {
        self.result = result
    }

    func fetchSources(category: NewsCategory) async throws -> [Source] {
        try result.get()
    }
}

@MainActor
final class MockSourcesRouter: SourcesRouterProtocol {
    func makeArticlesView(for source: Source) -> AnyView { AnyView(EmptyView()) }
}

final class MockArticlesInteractor: ArticlesInteractorProtocol {
    var pages: [Int: Result<ArticlesPage, Error>] = [:]
    private(set) var requestedQueries: [String?] = []

    func fetchArticles(sourceID: String, query: String?, page: Int, pageSize: Int) async throws -> ArticlesPage {
        requestedQueries.append(query)
        let empty = ArticlesPage(articles: [], fetchedCount: 0, totalResults: 0)
        return try (pages[page] ?? .success(empty)).get()
    }
}

@MainActor
final class MockArticlesRouter: ArticlesRouterProtocol {
    func makeArticleDetailView(for article: Article) -> AnyView { AnyView(EmptyView()) }
}

extension Source {
    static func stub(_ index: Int) -> Source {
        Source(
            id: "source-\(index)",
            name: "Source \(index)",
            description: nil,
            url: nil,
            category: nil,
            language: "en",
            country: "us"
        )
    }
}

extension Article {
    static func stub(_ index: Int) -> Article {
        Article(
            source: .init(id: "source", name: "Source"),
            author: nil,
            title: "Title \(index)",
            description: nil,
            url: "https://example.com/\(index)",
            urlToImage: nil,
            publishedAt: nil,
            content: nil
        )
    }
}

extension ArticlesPage {
    static func stub(range: ClosedRange<Int>, totalResults: Int) -> ArticlesPage {
        let articles = range.map(Article.stub)
        return ArticlesPage(articles: articles, fetchedCount: articles.count, totalResults: totalResults)
    }
}
