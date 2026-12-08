import SwiftUI
import ImageIO

/// Shared low-saturation card surface. Dark: 6% white; light: 4% black.
public struct CardSurface<Content: View>: View {
    @Environment(\.theme) private var theme
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.appearance == .dark
                          ? Color.white.opacity(0.06)
                          : Color.black.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(theme.foreground.opacity(0.08), lineWidth: 1)
            )
    }
}

public struct SectionTitle: View {
    private let text: String

    public init(_ text: String) { self.text = text }

    public var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
            .kerning(1.2)
    }
}

/// Photo thumbnail or initial badge. Never decodes an uncompressed original.
public struct ItemThumb: View {
    private let data: Data?
    private let name: String
    private let accent: Color

    public init(data: Data?, name: String, accent: Color) {
        self.data = data
        self.name = name
        self.accent = accent
    }

    private var cgImage: CGImage? {
        guard let data else { return nil }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }

    public var body: some View {
        Group {
            if let cgImage {
                Image(decorative: cgImage, scale: 1)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    accent.opacity(0.22)
                    Text(String(name.prefix(1)).uppercased())
                        .font(.title2.weight(.bold))
                        .foregroundStyle(accent)
                }
            }
        }
        .frame(width: 52, height: 52)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityHidden(true)
    }
}
