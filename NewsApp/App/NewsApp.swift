import SwiftUI

@main
struct NewsApp: App {
    private let dependencies = AppDependencies.live()

    init() {
        Self.configureNavigationBar()
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                CategoriesRouter.createModule(dependencies: dependencies)
            }
            .tint(Theme.Palette.accent)
        }
    }

    /// Serif navigation titles on a paper-coloured bar, to match the in-app typography.
    private static func configureNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Theme.Palette.canvas)
        appearance.shadowColor = UIColor(Theme.Palette.hairline)

        let ink = UIColor(Theme.Palette.ink)
        appearance.largeTitleTextAttributes = [
            .font: UIFont.serif(forTextStyle: .largeTitle, weight: .bold),
            .foregroundColor: ink
        ]
        appearance.titleTextAttributes = [
            .font: UIFont.serif(forTextStyle: .headline, weight: .semibold),
            .foregroundColor: ink
        ]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }
}

private extension UIFont {
    /// Serif variant of a text style that still scales with Dynamic Type.
    static func serif(forTextStyle style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: style).pointSize, weight: weight)
        guard let descriptor = base.fontDescriptor.withDesign(.serif) else { return base }
        return UIFont(descriptor: descriptor, size: 0)
    }
}
