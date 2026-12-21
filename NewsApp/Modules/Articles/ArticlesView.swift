import SwiftUI

struct ArticlesView: View {
    @State var presenter: ArticlesPresenter

    var body: some View {
        content
            .navigationTitle(presenter.source.name)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $presenter.searchQuery,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search articles"
            )
            .task(id: presenter.searchQuery) { await presenter.searchQueryChanged() }
            .navigationDestination(for: Article.self) { article in
                presenter.destination(for: article)
            }
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .idle, .loading:
            LoadingStateView(style: .article)
        case let .failed(message):
            ErrorStateView(message: message) {
                Task { await presenter.reload() }
            }
        case .empty:
            EmptyStateView(
                title: "No Articles",
                message: presenter.searchQuery.isEmpty
                    ? "This source has no articles right now."
                    : "No articles match \"\(presenter.searchQuery)\".",
                systemImage: "doc.text.magnifyingglass"
            )
        case .loaded:
            articleList
        }
    }

    private var articleList: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.m) {
                masthead

                ForEach(Array(presenter.articles.enumerated()), id: \.element.id) { index, article in
                    NavigationLink(value: article) {
                        // The newest article leads the page; the rest run as compact rows.
                        if index == 0 {
                            LeadArticleCard(article: article)
                        } else {
                            ArticleRow(article: article)
                        }
                    }
                    .buttonStyle(CardPressStyle())
                    .onAppear {
                        Task { await presenter.loadMoreIfNeeded(currentItem: article) }
                    }
                }

                PaginationFooter(
                    isLoading: presenter.isLoadingMore,
                    errorMessage: presenter.inlineError,
                    hasMore: presenter.hasMorePages,
                    endMessage: presenter.reachedPlanLimit
                        ? "Free plan limit · \(presenter.articles.count)"
                        : "End of results · \(presenter.articles.count)"
                ) {
                    Task { await presenter.loadMore() }
                }
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.bottom, Theme.Spacing.l)
        }
        .canvasBackground()
        .refreshable { await presenter.reload(showLoading: false) }
    }

    private var masthead: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionEyebrow(text: presenter.searchQuery.isEmpty ? "Latest" : "Results")
            Text(presenter.source.name)
                .font(.editorial(.title2, weight: .bold))
                .foregroundStyle(Theme.Palette.ink)
            if let description = presenter.source.description, !description.isEmpty {
                Text(description)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
    }
}

/// Big opening card: wide image, serif headline, standfirst.
private struct LeadArticleCard: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ArticleImage(url: article.imageURL, radius: 0)
                .aspectRatio(16 / 9, contentMode: .fit)

            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                ArticleByline(article: article)

                Text(article.displayTitle)
                    .font(.editorial(.title3, weight: .bold))
                    .foregroundStyle(Theme.Palette.ink)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)

                if let description = article.description, !description.isEmpty {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(Theme.Spacing.l)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
        .cardSurface()
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Compact row: text first, thumbnail on the trailing edge.
private struct ArticleRow: View {
    let article: Article

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.m) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                ArticleByline(article: article)

                Text(article.displayTitle)
                    .font(.editorial(.subheadline))
                    .foregroundStyle(Theme.Palette.ink)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)

                if let description = article.description, !description.isEmpty {
                    Text(description)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }

            Spacer(minLength: 0)

            ArticleImage(url: article.imageURL)
                .frame(width: 88, height: 88)
        }
        .padding(Theme.Spacing.m)
        .cardSurface()
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Author (or source) and age of the article, in one dim line.
private struct ArticleByline: View {
    let article: Article

    private var parts: [String] {
        var parts: [String] = []
        if let author = article.author?.trimmingCharacters(in: .whitespacesAndNewlines), !author.isEmpty {
            parts.append(author)
        } else if let name = article.source.name {
            parts.append(name)
        }
        if let date = article.publishedDate {
            parts.append(Self.timestamp(for: date))
        }
        return parts
    }

    var body: some View {
        if !parts.isEmpty {
            Text(parts.joined(separator: " · "))
                .font(.eyebrow)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    /// Relative wording stays readable for a week, then switches to a plain date.
    private static func timestamp(for date: Date) -> String {
        let days = Calendar.current.dateComponents([.day], from: date, to: .now).day ?? 0
        return abs(days) < 7
            ? date.formatted(.relative(presentation: .named))
            : date.formatted(date: .abbreviated, time: .omitted)
    }
}
