import SwiftUI
import ImageIO
import UniformTypeIdentifiers
import LongownCore
import LongownData

public enum ShareTemplate: String, CaseIterable, Sendable, Identifiable {
    case singleItem
    case milestoneJourney
    case collectionSnapshot

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .singleItem: return String(localized: "Single Item")
        case .milestoneJourney: return String(localized: "Milestone Journey")
        case .collectionSnapshot: return String(localized: "Collection Snapshot")
        }
    }
}

/// MVP 1.0 acquisition engine. Three templates, price privacy, 3:4 / 9:16,
/// restrained brand mark. No price shaming, no countdown.
public struct ShareStudioView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss

    private let items: [OwnedItem]
    private let summary: OwnershipSummary
    private let currencyCode: String
    private let photos: [UUID: Data]
    private let onExport: (Data) -> Void

    @State private var template: ShareTemplate
    @State private var hidePrice = false
    @State private var tall = true

    public init(
        items: [OwnedItem],
        summary: OwnershipSummary,
        currencyCode: String,
        photos: [UUID: Data] = [:],
        initialTemplate: ShareTemplate = .singleItem,
        onExport: @escaping (Data) -> Void
    ) {
        self.items = items
        self.summary = summary
        self.currencyCode = currencyCode
        self.photos = photos
        self._template = State(initialValue: initialTemplate)
        self.onExport = onExport
    }

    private var featured: OwnedItem? {
        items.filter { $0.status == .active }
            .max { OwnershipEngine.daysHeld(of: $0) < OwnershipEngine.daysHeld(of: $1) }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Picker(String(localized: "Template"), selection: $template) {
                    ForEach(ShareTemplate.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)

                poster
                    .frame(width: tall ? 270 : 270, height: tall ? 480 : 360)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(radius: 8)

                Toggle(String(localized: "Hide purchase price"), isOn: $hidePrice)
                    .font(.subheadline)
                    .accessibilityIdentifier("share.hidePrice")

                Picker(String(localized: "Format"), selection: $tall) {
                    Text("3:4").tag(true)
                    Text("9:16").tag(false)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("share.format")

                Button { render() } label: {
                    Label(String(localized: "Save Sharing Card"), systemImage: "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accent)
                .foregroundStyle(theme.buttonText)
                .accessibilityIdentifier("share.save")
            }
            .padding()
        }
        .background(theme.background.ignoresSafeArea())
        .navigationTitle(String(localized: "Share Card"))
        .toolbar {
            Button(String(localized: "Close")) { dismiss() }
                .accessibilityIdentifier("share.close")
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    @ViewBuilder
    private var poster: some View {
        Group {
            switch template {
            case .singleItem: singlePoster
            case .milestoneJourney: journeyPoster
            case .collectionSnapshot: collectionPoster
            }
        }
        .environment(\.theme, theme)
    }

    private var singlePoster: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(String(localized: "Cost Per Day"))
            Spacer()
            if let item = featured {
                ItemThumb(
                    data: photos[item.id],
                    name: item.name,
                    accent: theme.accent
                )
                .frame(width: 64, height: 64)
                Text(item.name).font(.title3.weight(.semibold))
                CostRateText(
                    rate: OwnershipEngine.effectiveCost(of: item),
                    currencyCode: currencyCode,
                    style: .system(size: 38, weight: .bold)
                )
                Text(String(format: NSLocalizedString("%lld days held", comment: ""), OwnershipEngine.daysHeld(of: item)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text(String(localized: "No active item yet"))
                    .foregroundStyle(.secondary)
            }
            if !hidePrice, let item = featured {
                Text(CurrencyFormat.string(item.price, code: currencyCode))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Spacer()
            brandMark
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(theme.background)
        .foregroundStyle(theme.foreground)
    }

    private var journeyPoster: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(String(localized: "Milestone Journey"))
            Spacer()
            Text(String(localized: "Day 1 → Today"))
                .font(.caption)
                .foregroundStyle(.secondary)
            if let item = featured {
                let first = CurrencyFormat.string(item.price, code: currencyCode)
                let now = CurrencyFormat.string(OwnershipEngine.effectiveCost(of: item), code: currencyCode)
                if hidePrice {
                    Text(now).font(.largeTitle.weight(.bold)).monospacedDigit()
                } else {
                    HStack(spacing: 8) {
                        Text(first).font(.title2).foregroundStyle(.secondary).monospacedDigit()
                        Image(systemName: "arrow.right")
                        Text(now).font(.title.weight(.bold)).monospacedDigit()
                    }
                }
                Text(String(format: NSLocalizedString("%lld days of ownership", comment: ""), OwnershipEngine.daysHeld(of: item)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            brandMark
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(theme.background)
        .foregroundStyle(theme.foreground)
    }

    private var collectionPoster: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(String(localized: "My Long Owners"))
            Text(CurrencyFormat.string(summary.dailyBurn, code: currencyCode))
                .font(.largeTitle.weight(.bold))
                .monospacedDigit()
            Text(String(format: NSLocalizedString("per day across %lld items", comment: ""), summary.activeCount))
                .font(.caption)
                .foregroundStyle(.secondary)
            Divider().opacity(0.3)
            ForEach(items.filter { $0.status == .active }.prefix(3)) { item in
                HStack {
                    Text(item.name).lineLimit(1)
                    Spacer()
                    Text(CurrencyFormat.string(OwnershipEngine.effectiveCost(of: item), code: currencyCode))
                        .monospacedDigit()
                        .foregroundStyle(theme.accent)
                }
                .font(.subheadline)
            }
            Spacer()
            brandMark
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(theme.background)
        .foregroundStyle(theme.foreground)
    }

    private var brandMark: some View {
        Text("Longown · Cost Per Day")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.secondary)
            .kerning(0.5)
    }

    private func render() {
        let size = CGSize(width: tall ? 1080 : 1080, height: tall ? 1440 : 1920)
        let renderer = ImageRenderer(content: poster.frame(width: size.width, height: size.height))
        guard let image = renderer.cgImage else { return }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            data, UTType.jpeg.identifier as CFString, 1, nil
        ) else { return }
        CGImageDestinationAddImage(
            destination, image,
            [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary
        )
        guard CGImageDestinationFinalize(destination) else { return }
        onExport(data as Data)
    }
}
