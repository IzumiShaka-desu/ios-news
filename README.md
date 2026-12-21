# News App (iOS)

[![CI](https://github.com/IzumiShaka-desu/ios-news/actions/workflows/ci.yml/badge.svg)](https://github.com/IzumiShaka-desu/ios-news/actions/workflows/ci.yml)

Native iOS app that browses news by category → source → article using [NewsAPI](https://newsapi.org), built with **VIPER + SwiftUI**.

## Setup

1. Get an API key from <https://newsapi.org/register>.
2. Create the secrets file (git-ignored) and put your key in it:
   ```sh
   cp Config/Secrets.xcconfig.example Config/Secrets.xcconfig
   ```
3. Generate the Xcode project with [XcodeGen](https://github.com/yonaskolb/XcodeGen):
   ```sh
   brew install xcodegen
   xcodegen generate
   open NewsApp.xcodeproj
   ```
4. Run the `NewsApp` scheme. `⌘U` runs the unit tests.

Requirements: Xcode 16+, iOS 17+.

## Architecture: VIPER

Every screen is a module in `NewsApp/Modules/<Name>/`:

| Part | Role |
|---|---|
| **View** | SwiftUI view. Renders presenter state and forwards user events. No logic. |
| **Presenter** | `@Observable @MainActor` class. Holds view state, pagination, search, and decides what to show. |
| **Interactor** | Business/data logic: calls the API and cleans the data (e.g. drops `[Removed]` articles). |
| **Entity** | Plain models in `NewsApp/Entities`. |
| **Router** | Builds its module (`createModule`) and the next module for navigation. |
| **Contract** | Protocols for the Interactor and Router, so the Presenter can be unit-tested with mocks. |

```
CategoriesView ─▶ CategoriesPresenter ─▶ CategoriesRouter ─▶ SourcesModule
SourcesView    ─▶ SourcesPresenter    ─▶ SourcesInteractor (API) / SourcesRouter ─▶ ArticlesModule
ArticlesView   ─▶ ArticlesPresenter   ─▶ ArticlesInteractor (API) / ArticlesRouter ─▶ ArticleDetailModule
ArticleDetailView (WKWebView) ─▶ ArticleDetailPresenter ─▶ ArticleDetailRouter (open in Safari)
```

Navigation uses `NavigationStack` with value-based `NavigationLink`s. Each view's `navigationDestination` asks its presenter, which asks the router to build the next module. The views never create other modules themselves.

## User stories

| # | Story | Where |
|---|---|---|
| 1 | List of news categories | `Modules/Categories` (fixed list from NewsAPI's docs) |
| 2 | Sources of a category | `Modules/Sources` → `GET /v2/top-headlines/sources?category=` |
| 3 | Articles of a source | `Modules/Articles` → `GET /v2/everything?sources=` |
| 4 | Article detail in a web view | `Modules/ArticleDetail` (`WKWebView`) |
| 5 | Search sources and articles | Sources: local filter. Articles: `q=` parameter, debounced 500 ms |
| 6 | Endless scrolling on sources and articles | Articles: server paging. Sources: client-side paging (see below) |
| 7 | Positive and negative cases | See below |

### Notes and negative cases

- **Sources endpoint has no paging**: NewsAPI returns all sources at once, so the presenter filters the full list and reveals it 10 at a time.
- **Free plan limit**: the developer plan only returns the first 100 results. NewsAPI answers with `maximumResultsReached`, which ends pagination instead of showing an error; the list footer then reads "Free plan limit · 100".
- Missing or invalid API key, no internet, timeout, rate limit and server errors all have their own message.
- End of a list is always labelled: "End of list · <n>" on sources, "End of results · <n>" on articles.
- First-page error → full-screen error with Try Again. Next-page error → inline retry in the footer, loaded articles stay.
- Empty category, empty source, and searches with no results have empty states.
- Responses from an outdated search are ignored (generation counter), and duplicate articles across pages are removed.
- Articles removed by publishers (`[Removed]`) are filtered out. Malformed image or article URLs don't break decoding.
- Web view: loading indicator, error with retry, and redirect cancellations (`-999`) aren't treated as errors.

## Design

The look is a single layer under `NewsApp/Core/UI/`:

- `Theme.swift` — tokens: paper canvas, card surface, editorial red accent, per-category tints, spacing, radii, and the serif headline font. Change the app's look here, not in the screens.
- `Components.swift` — shared parts: monogram badge (NewsAPI has no source logos), metadata pills, section eyebrow, image with placeholder and shimmer, skeleton blocks, card press style.
- `StateViews.swift` — loading skeletons shaped like the real rows, error and empty panels, pagination footer.

Screens are cards on a canvas: a category grid, source rows with monogram and language/country pills, and an article list whose newest item leads as a large card with a 16:9 image. Light and dark mode both come from the tokens.

## CI

`.github/workflows/ci.yml` runs on every push and pull request to `main`: it
installs XcodeGen, writes `Config/Secrets.xcconfig` from the `NEWS_API_KEY`
repository secret (falling back to a placeholder, since the unit tests use test
doubles), regenerates the project and runs the test suite on whichever iPhone
simulator the runner image provides (creating one if none is installed). The `.xcresult` bundle is uploaded as an artifact.

## TODO

- [ ] More tests (APIClient with a URLProtocol stub)
- [ ] TestFlight delivery lane (needs an Apple Developer account and signing certificates in secrets)
