import SwiftUI

/// First-load placeholder: skeleton rows shaped like the real content, so the
/// screen keeps its structure instead of collapsing into a lone spinner.
struct LoadingStateView: View {
    enum Style {
        case article
        case source
    }

    var style: Style = .article
    var rowCount = 6

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.m) {
                ForEach(0..<rowCount, id: \.self) { _ in
                    row
                        .padding(Theme.Spacing.m)
                        .cardSurface()
                }
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.top, Theme.Spacing.s)
        }
        .canvasBackground()
        .accessibilityLabel("Loading")
    }

    @ViewBuilder
    private var row: some View {
        switch style {
        case .article:
            HStack(alignment: .top, spacing: Theme.Spacing.m) {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    SkeletonBlock(width: 70, height: 9)
                    SkeletonBlock(height: 14)
                    SkeletonBlock(width: 180, height: 14)
                    SkeletonBlock(width: 120, height: 10)
                }
                SkeletonBlock(width: 84, height: 84, radius: Theme.Radius.small)
            }
        case .source:
            HStack(spacing: Theme.Spacing.m) {
                SkeletonBlock(width: 44, height: 44, radius: Theme.Radius.medium)
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    SkeletonBlock(width: 140, height: 14)
                    SkeletonBlock(height: 10)
                }
            }
        }
    }
}

/// Full-screen failure panel with a single clear way out.
struct ErrorStateView: View {
    let message: String
    let retry: @MainActor () -> Void

    var body: some View {
        StatePanel(
            systemImage: "exclamationmark.triangle.fill",
            tint: Theme.Palette.accent,
            title: "Something went wrong",
            message: message
        ) {
            Button(action: retry) {
                Text("Try Again")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.Palette.accent)
            .controlSize(.large)
        }
    }
}

/// Nothing to show: empty category, empty source, or a search with no matches.
struct EmptyStateView: View {
    let title: String
    let message: String
    var systemImage = "tray"

    var body: some View {
        StatePanel(
            systemImage: systemImage,
            tint: .secondary,
            title: title,
            message: message
        )
    }
}

/// Shared frame for the error and empty states: icon, title, message, optional action.
private struct StatePanel<Actions: View>: View {
    let systemImage: String
    let tint: Color
    let title: String
    let message: String
    @ViewBuilder var actions: Actions

    var body: some View {
        VStack(spacing: Theme.Spacing.l) {
            Image(systemName: systemImage)
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 60, height: 60)
                .background(tint.opacity(0.12), in: Circle())

            VStack(spacing: Theme.Spacing.s) {
                Text(title)
                    .font(.editorial(.title3))
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            actions
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: 420)
        .cardSurface(radius: Theme.Radius.large)
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Palette.canvas.ignoresSafeArea())
    }
}

extension StatePanel where Actions == EmptyView {
    init(systemImage: String, tint: Color, title: String, message: String) {
        self.init(systemImage: systemImage, tint: tint, title: title, message: message) { EmptyView() }
    }
}

/// Last row of a paginated list: spinner, inline retry, or end-of-list rule.
struct PaginationFooter: View {
    let isLoading: Bool
    let errorMessage: String?
    let hasMore: Bool
    var endMessage = "End of results"
    let retry: @MainActor () -> Void

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
                    .tint(Theme.Palette.accent)
            } else if let errorMessage {
                VStack(spacing: Theme.Spacing.s) {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Retry", action: retry)
                        .font(.footnote.weight(.semibold))
                        .buttonStyle(.bordered)
                        .tint(Theme.Palette.accent)
                }
            } else if !hasMore {
                HStack(spacing: Theme.Spacing.m) {
                    rule
                    Text(endMessage)
                        .font(.eyebrow)
                        .kerning(1)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .layoutPriority(1)
                    rule
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.l)
    }

    private var rule: some View {
        Rectangle()
            .fill(Theme.Palette.hairline)
            .frame(height: 1)
    }
}
