import SwiftUI
import LongownCore

/// The one money surface. Always monospaced, zero-decimal aware, never a hand-built "$".
public struct CostRateText: View {
    let rate: Double
    let currencyCode: String
    let unit: String
    var style: Font

    public init(
        rate: Double,
        currencyCode: String,
        unit: String = String(localized: "day"),
        style: Font = .system(size: 34, weight: .semibold)
    ) {
        self.rate = rate
        self.currencyCode = currencyCode
        self.unit = unit
        self.style = style
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(CurrencyFormat.string(rate, code: currencyCode))
                .font(style)
                .monospacedDigit()
                .minimumScaleFactor(0.6)
            Text("/ \(unit)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .accessibilityElement(children: .combine)
    }
}
