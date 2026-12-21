import SwiftUI

/// Letter badge standing in for a source logo (NewsAPI ships no images for sources).
struct MonogramBadge: View {
    let name: String
    var size: CGFloat = 44

    private var initials: String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
        return letters.isEmpty ? "?" : letters.uppercased()
    }

    var body: some View {
        let tint = Theme.Palette.monogram(for: name)
        Text(initials)
            .font(.system(size: size * 0.38, weight: .bold, design: .serif))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Small bordered label for metadata such as language or country.
struct MetaPill: View {
    let text: String
    var systemImage: String?

    var body: some View {
        HStack(spacing: 3) {
            if let systemImage {
                Image(systemName: systemImage).font(.system(size: 9, weight: .semibold))
            }
            Text(text)
        }
        .font(.system(size: 11, weight: .semibold))
        .foregroundStyle(.secondary)
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(Theme.Palette.surfaceSunken, in: Capsule())
    }
}

/// Eyebrow line above a screen's content: thin accent rule plus all-caps label.
struct SectionEyebrow: View {
    let text: String
    var tint: Color = Theme.Palette.accent

    var body: some View {
        HStack(spacing: Theme.Spacing.s) {
            Rectangle()
                .fill(tint)
                .frame(width: 18, height: 2)
            Text(text.uppercased())
                .font(.eyebrow)
                .kerning(1.2)
                .foregroundStyle(.secondary)
        }
    }
}

/// Article image with a neutral placeholder; never leaves an empty hole in the layout.
struct ArticleImage: View {
    let url: URL?
    var radius: CGFloat = Theme.Radius.small

    var body: some View {
        Rectangle()
            .fill(Theme.Palette.surfaceSunken)
            .overlay {
                if let url {
                    AsyncImage(url: url, transaction: Transaction(animation: .easeOut(duration: 0.2))) { phase in
                        switch phase {
                        case let .success(image):
                            image.resizable().scaledToFill()
                        case .failure:
                            placeholderIcon
                        default:
                            ShimmerView()
                        }
                    }
                } else {
                    placeholderIcon
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .accessibilityHidden(true)
    }

    private var placeholderIcon: some View {
        Image(systemName: "photo")
            .font(.title3)
            .foregroundStyle(.tertiary)
    }
}

/// Moving highlight used by image placeholders and skeleton rows.
struct ShimmerView: View {
    @State private var offset: CGFloat = -1

    var body: some View {
        LinearGradient(
            colors: [.clear, Color.primary.opacity(0.07), .clear],
            startPoint: .leading,
            endPoint: .trailing
        )
        .scaleEffect(x: 3, anchor: .center)
        .offset(x: offset * 200)
        .onAppear {
            withAnimation(.linear(duration: 1.3).repeatForever(autoreverses: false)) {
                offset = 1
            }
        }
    }
}

/// Grey block that mimics a line of text while the real content loads.
struct SkeletonBlock: View {
    var width: CGFloat?
    var height: CGFloat = 12
    var radius: CGFloat = 4

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Theme.Palette.surfaceSunken)
            .frame(width: width, height: height)
            .overlay { ShimmerView().clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous)) }
    }
}

/// Makes a whole card react to a tap without the default list highlight.
struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
