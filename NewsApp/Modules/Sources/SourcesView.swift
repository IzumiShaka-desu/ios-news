import SwiftUI

struct SourcesView: View {
    @State var presenter: SourcesPresenter

    var body: some View {
        content
            .navigationTitle(presenter.category.title)
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $presenter.searchQuery,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search sources"
            )
            .navigationDestination(for: Source.self) { source in
                presenter.destination(for: source)
            }
            .task { await presenter.onAppear() }
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .idle, .loading:
            LoadingStateView(style: .source)
        case let .failed(message):
            ErrorStateView(message: message) {
                Task { await presenter.retry() }
            }
        case .empty:
            EmptyStateView(
                title: "No Sources",
                message: presenter.searchQuery.isEmpty
                    ? "There are no sources in this category."
                    : "No sources match \"\(presenter.searchQuery)\".",
                systemImage: "magnifyingglass"
            )
        case .loaded:
            sourceList
        }
    }

    private var sourceList: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.m) {
                SectionEyebrow(
                    text: "\(presenter.matchCount) source\(presenter.matchCount == 1 ? "" : "s")",
                    tint: Theme.Palette.tint(for: presenter.category)
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, Theme.Spacing.xs)

                ForEach(presenter.visibleSources) { source in
                    NavigationLink(value: source) {
                        SourceRow(source: source)
                    }
                    .buttonStyle(CardPressStyle())
                    .onAppear { presenter.loadMoreIfNeeded(currentItem: source) }
                }

                PaginationFooter(
                    isLoading: presenter.canLoadMore,
                    errorMessage: nil,
                    hasMore: presenter.canLoadMore,
                    endMessage: "End of list · \(presenter.matchCount)",
                    retry: {}
                )
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .canvasBackground()
    }
}

private struct SourceRow: View {
    let source: Source

    private var meta: [String] {
        [source.language, source.country].compactMap { $0?.uppercased() }
    }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.m) {
            MonogramBadge(name: source.name)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(source.name)
                    .font(.editorial(.headline))
                    .foregroundStyle(Theme.Palette.ink)
                    .lineLimit(2)

                if let description = source.description, !description.isEmpty {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if !meta.isEmpty {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(meta, id: \.self) { value in
                            MetaPill(text: value)
                        }
                    }
                    .padding(.top, 2)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.tertiary)
                .padding(.top, Theme.Spacing.xs)
        }
        .padding(Theme.Spacing.m)
        .cardSurface()
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
