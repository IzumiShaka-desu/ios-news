import SwiftUI

/// Design tokens. Every colour, radius, spacing and font in the app comes from here,
/// so the look can be changed in one file instead of screen by screen.
enum Theme {
    enum Palette {
        /// Warm paper behind every screen; near-black in dark mode.
        static let canvas = dynamic(light: 0xF4F2EE, dark: 0x0E0F12)
        /// Cards and rows that sit on the canvas.
        static let surface = dynamic(light: 0xFFFFFF, dark: 0x1A1C20)
        /// Pressed state / image placeholders.
        static let surfaceSunken = dynamic(light: 0xEBE8E2, dark: 0x24272C)
        /// Editorial red used for the brand, the accent rule and primary actions.
        static let accent = dynamic(light: 0xA61B22, dark: 0xF05A50)
        static let hairline = dynamic(light: 0xDCD8D0, dark: 0x2E3238)
        static let ink = dynamic(light: 0x14161A, dark: 0xF2F1EE)

        /// Per-category tints, kept here so `NewsCategory` stays free of SwiftUI.
        static func tint(for category: NewsCategory) -> Color {
            switch category {
            case .business: dynamic(light: 0x1F5C4A, dark: 0x4FB899)
            case .entertainment: dynamic(light: 0x7A2E86, dark: 0xC57AD0)
            case .general: dynamic(light: 0x2B3A67, dark: 0x8AA0E0)
            case .health: dynamic(light: 0xA61B22, dark: 0xF07B74)
            case .science: dynamic(light: 0x1C5A80, dark: 0x6BB6DE)
            case .sports: dynamic(light: 0x8A5A12, dark: 0xE0A854)
            case .technology: dynamic(light: 0x3B4450, dark: 0xA8B2C0)
            }
        }

        /// Stable monogram colour for a source: same name always gets the same tint.
        static func monogram(for key: String) -> Color {
            let tints = NewsCategory.allCases.map(tint(for:))
            let index = abs(key.unicodeScalars.reduce(5381) { ($0 &* 33) &+ Int($1.value) }) % tints.count
            return tints[index]
        }

        private static func dynamic(light: UInt32, dark: UInt32) -> Color {
            Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
        }
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 14
        static let large: CGFloat = 20
    }
}

extension Font {
    /// Serif headlines give the app its newsroom voice; body text stays in the system sans.
    static func editorial(_ style: Font.TextStyle, weight: Font.Weight = .semibold) -> Font {
        .system(style, design: .serif, weight: weight)
    }

    /// Small all-caps labels used for eyebrows and section headers.
    static let eyebrow = Font.system(.caption, design: .default, weight: .semibold)
}

extension View {
    /// Canvas background + edge-to-edge scrolling, applied once per screen.
    func canvasBackground() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(Theme.Palette.canvas.ignoresSafeArea())
    }

    /// Raised card used for sources, articles and state panels.
    func cardSurface(radius: CGFloat = Theme.Radius.medium) -> some View {
        background(Theme.Palette.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Theme.Palette.hairline, lineWidth: 0.5)
            }
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
