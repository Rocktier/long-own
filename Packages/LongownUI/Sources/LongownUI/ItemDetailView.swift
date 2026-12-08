import SwiftUI
import LongownCore

public struct ItemDetailView: View {
    @Environment(\.theme) private var theme

    private let item: OwnedItem
    private let currencyCode: String
    private let photoData: Data?
    private let onRetire: () -> Void
    private let onSold: () -> Void
    private let onEdit: () -> Void
    private let onShare: (ShareTemplate) -> Void
    private let onAddUse: () -> Void

    public init(
        item: OwnedItem,
        currencyCode: String,
        photoData: Data? = nil,
        onRetire: @escaping () -> Void,
        onSold: @escaping () -> Void,
        onEdit: @escaping () -> Void,
        onShare: @escaping (ShareTemplate) -> Void,
        onAddUse: @escaping () -> Void
    ) {
        self.item = item
        self.currencyCode = currencyCode
        self.photoData = photoData
        self.onRetire = onRetire
        self.onSold = onSold
        self.onEdit = onEdit
        self.onShare = onShare
        self.onAddUse = onAddUse
    }

    private var days: Int { OwnershipEngine.daysHeld(of: item) }
    private var rate: Double { OwnershipEngine.effectiveCost(of: item) }
    private var milestone: MilestoneProgress { MilestoneEngine.progress(for: item) }
    private var warranty: WarrantyInfo { WarrantyEngine.info(for: item) }

    private var milestoneFraction: Double {
        guard let next = milestone.nextThreshold, next > 0 else { return 1 }
        return min(1, max(0, next / max(rate, next)))
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    ItemThumb(data: photoData, name: item.name, accent: theme.accent)
                        .frame(width: 72, height: 72)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.name).font(.title2.weight(.semibold))
                        Text(item.category.rawValue.capitalized)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(item.status.rawValue.capitalized)
                            .font(.caption)
                            .foregroundStyle(theme.accent)
                    }
                    Spacer()
                }

                CardSurface {
                    VStack(alignment: .leading, spacing: 10) {
                        CostRateText(rate: rate, currencyCode: currencyCode, unit: item.trackingMode == .perUse ? String(localized: "use") : String(localized: "day"))
                        HStack(spacing: 20) {
                            StatBlock(
                                value: "\(days)",
                                label: String(localized: "Days Held")
                            )
                            StatBlock(
                                value: CurrencyFormat.string(OwnershipEngine.netCost(of: item), code: currencyCode),
                                label: String(localized: "Net Cost")
                            )
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                CardSurface {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(String(localized: "Milestone"))
                        ProgressBar(
                            progress: milestoneFraction,
                            label: milestoneLabel
                        )
                        if let reached = milestone.reachedThresholds.first {
                            Text(String(format: NSLocalizedString("Already below %@ / day", comment: ""), CurrencyFormat.string(reached, code: currencyCode)))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if warranty.status != .none {
                    CardSurface {
                        VStack(alignment: .leading, spacing: 6) {
                            SectionTitle(String(localized: "Warranty"))
                            Text(warrantyLabel)
                                .font(.subheadline)
                                .foregroundStyle(warranty.status == .expired ? .secondary : theme.accent)
                                .monospacedDigit()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                if item.trackingMode == .perUse {
                    Button { onAddUse() } label: {
                        Label(String(localized: "+1 Use"), systemImage: "plus.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.accent)
                    .foregroundStyle(theme.buttonText)
                }

                if item.status == .active {
                    HStack(spacing: 12) {
                        Button { onRetire() } label: {
                            Label(String(localized: "Mark Retired"), systemImage: "archivebox")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(theme.accent)
                        .accessibilityIdentifier("detail.retire")
                        Button { onSold() } label: {
                            Label(String(localized: "Mark Sold"), systemImage: "dollarsign.circle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(theme.accent)
                        .accessibilityIdentifier("detail.sold")
                    }
                }

                Button { onShare(.singleItem) } label: {
                    Label(String(localized: "Preview Share Card"), systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accent)
                .foregroundStyle(theme.buttonText)
                .accessibilityIdentifier("detail.share")
            }
            .padding()
        }
        .background(theme.background.ignoresSafeArea())
        .navigationTitle(item.name)
        .toolbar {
            Button(String(localized: "Edit")) { onEdit() }
        }
    }

    private var milestoneLabel: String {
        guard let next = milestone.nextThreshold else {
            return String(localized: "All milestones reached")
        }
        if let days = milestone.daysToNext {
            return String(format: NSLocalizedString("%lld more days to %@ / day", comment: ""), days, CurrencyFormat.string(next, code: currencyCode))
        }
        return String(format: NSLocalizedString("Next: %@ / day", comment: ""), CurrencyFormat.string(next, code: currencyCode))
    }

    private var warrantyLabel: String {
        guard let remaining = warranty.remainingDays else { return String(localized: "No warranty date") }
        switch warranty.status {
        case .expired: return String(localized: "Warranty expired")
        case .expiringSoon: return String(format: NSLocalizedString("%lld days left — expiring soon", comment: ""), remaining)
        case .active: return String(format: NSLocalizedString("%lld days left", comment: ""), remaining)
        case .none: return String(localized: "No warranty date")
        }
    }
}
