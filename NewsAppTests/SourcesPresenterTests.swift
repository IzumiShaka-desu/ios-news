import XCTest
@testable import NewsApp

@MainActor
final class SourcesPresenterTests: XCTestCase {

    private func makeSUT(result: Result<[Source], Error>) -> SourcesPresenter {
        SourcesPresenter(
            category: .general,
            interactor: MockSourcesInteractor(result: result),
            router: MockSourcesRouter(),
            pageSize: 10
        )
    }

    func test_onAppear_showsFirstPageOnly() async {
        let sut = makeSUT(result: .success((1...25).map(Source.stub)))

        await sut.onAppear()

        XCTAssertEqual(sut.state, .loaded)
        XCTAssertEqual(sut.visibleSources.count, 10)
        XCTAssertTrue(sut.canLoadMore)
    }

    func test_loadMore_revealsNextPagesUntilEnd() async throws {
        let sut = makeSUT(result: .success((1...25).map(Source.stub)))
        await sut.onAppear()

        sut.loadMoreIfNeeded(currentItem: try XCTUnwrap(sut.visibleSources.last))
        XCTAssertEqual(sut.visibleSources.count, 20)

        sut.loadMoreIfNeeded(currentItem: try XCTUnwrap(sut.visibleSources.last))
        XCTAssertEqual(sut.visibleSources.count, 25)
        XCTAssertFalse(sut.canLoadMore)
    }

    func test_loadMore_ignoresItemsThatAreNotLast() async throws {
        let sut = makeSUT(result: .success((1...25).map(Source.stub)))
        await sut.onAppear()

        sut.loadMoreIfNeeded(currentItem: try XCTUnwrap(sut.visibleSources.first))

        XCTAssertEqual(sut.visibleSources.count, 10)
    }

    func test_search_filtersByName() async {
        let sut = makeSUT(result: .success((1...25).map(Source.stub)))
        await sut.onAppear()

        sut.searchQuery = "Source 2"

        // "Source 2" and "Source 20"..."Source 25"
        XCTAssertEqual(sut.visibleSources.count, 7)
        XCTAssertEqual(sut.state, .loaded)
    }

    func test_search_withoutMatches_showsEmpty() async {
        let sut = makeSUT(result: .success((1...5).map(Source.stub)))
        await sut.onAppear()

        sut.searchQuery = "nothing matches this"

        XCTAssertEqual(sut.state, .empty)
    }

    func test_fetchFailure_showsErrorState() async {
        let sut = makeSUT(result: .failure(NetworkError.noConnection))

        await sut.onAppear()

        XCTAssertEqual(sut.state, .failed(NetworkError.noConnection.userMessage))
    }
}
