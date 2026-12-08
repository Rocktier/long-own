import SwiftUI

public struct SettingsView: View {
    @Environment(\.theme) private var theme

    private let themeID: String
    private let currencyCode: String
    private let isPro: Bool
    private let onTheme: (String) -> Void
    private let onCurrency: (String) -> Void
    private let onExportCSV: () -> Void
    private let onExportJSON: () -> Void
    private let onExportPDF: () -> Void
    private let onPro: () -> Void

    private static let currencies = [
        "USD", "EUR", "GBP", "JPY", "KRW", "CNY", "HKD", "TWD", "SGD",
        "AUD", "CAD", "VND", "THB", "MYR", "IDR", "BRL", "AED", "SAR", "CHF",
    ]

    public init(
        themeID: String,
        currencyCode: String,
        isPro: Bool,
        onTheme: @escaping (String) -> Void,
        onCurrency: @escaping (String) -> Void,
        onExportCSV: @escaping () -> Void,
        onExportJSON: @escaping () -> Void,
        onExportPDF: @escaping () -> Void,
        onPro: @escaping () -> Void
    ) {
        self.themeID = themeID
        self.currencyCode = currencyCode
        self.isPro = isPro
        self.onTheme = onTheme
        self.onCurrency = onCurrency
        self.onExportCSV = onExportCSV
        self.onExportJSON = onExportJSON
        self.onExportPDF = onExportPDF
        self.onPro = onPro
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(String(localized: "Theme"), selection: Binding(
                        get: { themeID },
                        set: { onTheme($0) }
                    )) {
                        ForEach(Theme.all) { theme in
                            Text(theme.name).tag(theme.id)
                        }
                    }
                    Picker(String(localized: "Default Currency"), selection: Binding(
                        get: { currencyCode },
                        set: { onCurrency($0) }
                    )) {
                        ForEach(Self.currencies, id: \.self) { Text($0).tag($0) }
                    }
                } header: {
                    SectionTitle(String(localized: "Appearance"))
                }

                Section {
                    Button { onExportCSV() } label: {
                        Label(String(localized: "Export CSV"), systemImage: "square.and.arrow.up")
                    }
                    Button { onExportJSON() } label: {
                        Label(String(localized: "Export JSON Backup"), systemImage: "externaldrive")
                    }
                    Button { onExportPDF() } label: {
                        Label(String(localized: "Export PDF Inventory"), systemImage: "doc.text")
                    }
                    .accessibilityIdentifier("settings.export.pdf")
                } header: {
                    SectionTitle(String(localized: "Data"))
                } footer: {
                    Text(String(localized: "Private by default: data stays on device and in your private iCloud container."))
                }

                Section {
                    if isPro {
                        Label(String(localized: "Pro unlocked"), systemImage: "checkmark.circle.fill")
                            .foregroundStyle(theme.accent)
                    } else {
                        Button { onPro() } label: {
                            Label(String(localized: "Unlock Pro — one-time"), systemImage: "sparkles")
                        }
                        .accessibilityIdentifier("settings.pro")
                    }
                } header: {
                    SectionTitle(String(localized: "Longown Pro"))
                }
            }
            .navigationTitle(String(localized: "Settings"))
        }
        .background(theme.background.ignoresSafeArea())
    }
}
