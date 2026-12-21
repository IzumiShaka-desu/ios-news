import SwiftUI

struct ArticleDetailView: View {
    @State var presenter: ArticleDetailPresenter

    var body: some View {
        content
            .navigationTitle(presenter.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if let url = presenter.url {
                        ShareLink(item: url)
                            .tint(Theme.Palette.accent)
                        Button {
                            presenter.openInBrowser()
                        } label: {
                            Image(systemName: "safari")
                        }
                        .tint(Theme.Palette.accent)
                        .accessibilityLabel("Open in Safari")
                    }
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if let url = presenter.url {
            ZStack(alignment: .top) {
                WebView(
                    url: url,
                    onStart: { presenter.didStartLoading() },
                    onFinish: { presenter.didFinishLoading() },
                    onFail: { presenter.didFailLoading($0) }
                )
                .id(presenter.reloadToken)
                .opacity(presenter.isLoading ? 0 : 1)

                if presenter.isLoading {
                    ArticleSkeletonPage(title: presenter.article.displayTitle)
                        .transition(.opacity)
                }

                if presenter.isLoading || presenter.errorMessage != nil {
                    IndeterminateBar(isAnimating: presenter.isLoading)
                }

                if let message = presenter.errorMessage {
                    ErrorStateView(message: message) { presenter.retry() }
                }
            }
            .animation(.easeOut(duration: 0.2), value: presenter.isLoading)
        } else {
            EmptyStateView(
                title: "Invalid Link",
                message: "This article doesn't have a valid URL.",
                systemImage: "link"
            )
        }
    }
}

/// Stand-in article page shown while the web view loads, so the jump to real
/// content reads as a page filling in rather than a blank screen.
private struct ArticleSkeletonPage: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.l) {
            Text(title)
                .font(.editorial(.title3, weight: .bold))
                .foregroundStyle(Theme.Palette.ink)
                .lineLimit(3)

            SkeletonBlock(height: 180, radius: Theme.Radius.small)

            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                ForEach(0..<6, id: \.self) { index in
                    SkeletonBlock(width: index == 5 ? 160 : nil, height: 11)
                }
            }

            Spacer()
        }
        .padding(Theme.Spacing.l)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.Palette.canvas.ignoresSafeArea())
        .accessibilityLabel("Loading article")
    }
}

/// Thin accent bar sliding across the top edge while the page loads.
private struct IndeterminateBar: View {
    let isAnimating: Bool
    @State private var offset: CGFloat = -1

    var body: some View {
        GeometryReader { geometry in
            Capsule()
                .fill(Theme.Palette.accent)
                .frame(width: geometry.size.width * 0.35, height: 2.5)
                .offset(x: offset * geometry.size.width)
                .onAppear {
                    guard isAnimating else { return }
                    withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: false)) {
                        offset = 1
                    }
                }
        }
        .frame(height: 2.5)
        .allowsHitTesting(false)
    }
}
