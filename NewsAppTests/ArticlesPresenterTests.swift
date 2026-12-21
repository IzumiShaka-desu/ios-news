import XCTest
@testable import NewsApp

@MainActor
final class ArticlesPresenterTests: XCTestCase {
    private var interactor: MockArticlesInteractor!
    private var sut: ArticlesPresenter!

    override func setUp() async throws {
        interactor = MockArticlesInteractor()
        sut = ArticlesPresenter(
            source: .stub(1),
            interactor: interactor,
            router: MockArticlesRouter(),
            pageSize: 20,
            debounce: .zero
        )
    }

    func test_firstLoad_showsArticles() async {
        interactor.pages[1] = .success(.stub(range: 1...20, totalResults: 45))

        await sut.searchQueryChanged()

        XCTAssertEqual(sut.state, .loaded)
        XCTAssertEqual(sut.articles.count, 20)
        XCTAssertTrue(sut.hasMorePages)
    }

    func test_loadMore_appendsUntilTotalResults() async {
        interactor.pages[1] = .success(.stub(range: 1...20, totalResults: 25))
        interactor.pages[2] = .success(.stub(range: 21...25, totalResults: 25))

        await sut.searchQueryChanged()
        await sut.loadMore()

        XCTAssertEqual(sut.articles.count, 25)
        XCTAssertFalse(sut.hasMorePages)
    }

    func test_maximumResultsReached_endsPaginationWithoutError() async {
        interactor.pages[1] = .success(.stub(range: 1...20, totalResults: 500))
        interactor.pages[2] = .failure(NetworkError.maximumResultsReached)

        await sut.searchQueryChanged()
        await sut.loadMore()

        XCTAssertEqual(sut.state, .loaded)
        XCTAssertFalse(sut.hasMorePages)
        XCTAssertNil(sut.inlineError)
    }

    func test_loadMoreFailure_keepsArticlesAndShowsInlineError() async {
        interactor.pages[1] = .success(.stub(range: 1...20, totalResults: 45))
        interactor.pages[2] = .failure(NetworkError.noConnection)

        await sut.searchQueryChanged()
        await sut.loadMore()

        XCTAssertEqual(sut.articles.count, 20)
        XCTAssertEqual(sut.inlineError, NetworkError.noConnection.userMessage)
    }

    func test_firstPageFailure_showsErrorState() async {
        interactor.pages[1] = .failure(NetworkError.unauthorized)

        await sut.searchQueryChanged()

        XCTAssertEqual(sut.state, .failed(NetworkError.unauthorized.userMessage))
    }

    func test_emptyResult_showsEmptyState() async {
        await sut.searchQueryChanged()

        XCTAssertEqual(sut.state, .empty)
    }

    func test_duplicateArticlesAcrossPages_areRemoved() async {
        interactor.pages[1] = .success(.stub(range: 1...20, totalResults: 40))
        interactor.pages[2] = .success(.stub(range: 15...34, totalResults: 40))

        await sut.searchQueryChanged()
        await sut.loadMore()

        XCTAssertEqual(sut.articles.count, 34)
        XCTAssertEqual(Set(sut.articles.map(\.id)).count, 34)
    }

    func test_searchQuery_isSentTrimmed() async {
        sut.searchQuery = "  bitcoin  "

        await sut.searchQueryChanged()

        XCTAssertEqual(interactor.requestedQueries.last, "bitcoin")
    }
}
