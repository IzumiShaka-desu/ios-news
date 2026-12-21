import SwiftUI

struct CategoriesView: View {
    @State var presenter: CategoriesPresenter

    private let columns = [
        GridItem(.flexible(), spacing: Theme.Spacing.m),
        GridItem(.flexible(), spacing: Theme.Spacing.m)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                header
                LazyVGrid(columns: columns, spacing: Theme.Spacing.m) {
                    ForEach(presenter.categories) { category in
                        NavigationLink(value: category) {
                            CategoryCard(category: category)
                        }
                        .buttonStyle(CardPressStyle())
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .canvasBackground()
        .navigationTitle("News")
        .navigationDestination(for: NewsCategory.self) { category in
            presenter.destination(for: category)
        }
        .onAppear { presenter.onAppear() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionEyebrow(text: "Desks")
            Text("Choose a desk to see the publishers covering it.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, Theme.Spacing.xs)
    }
}

private struct CategoryCard: View {
    let category: NewsCategory

    var body: some View {
        let tint = Theme.Palette.tint(for: category)

        VStack(alignment: .leading, spacing: Theme.Spacing.m) {
            Image(systemName: category.systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 40, height: 40)
                .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(category.title)
                    .font(.editorial(.title3))
                    .foregroundStyle(Theme.Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text("Top headlines")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.l)
        .cardSurface()
        .overlay(alignment: .topTrailing) {
            // Thin accent rule marks the card's desk colour without shouting.
            Rectangle()
                .fill(tint)
                .frame(width: 28, height: 3)
                .padding(Theme.Spacing.l)
        }
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Shows sources in \(category.title)")
    }
}
