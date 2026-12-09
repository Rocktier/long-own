import SwiftUI
import Observation
import LongownCore
import LongownData
import LongownUI

struct ContentView: View {
    @Environment(AppModel.self) private var model
    @Environment(StoreManager.self) private var store
    @Environment(ThemeController.self) private var themeController
    @Environment(\.colorScheme) private var systemScheme

    @State private var sellItem: OwnedItem?
    
    private var theme: Theme { themeController.resolve(for: systemScheme) }

    var body: some View {
        @Bindable var model = model
        TabView { tabContent }
            .tint(theme.accent)
            .environment(\.theme, theme)
            .sheet(isPresented: Binding(
                get: { model.showingAdd || model.editingItem != nil },
                set: { if !$0 { model.showingAdd = false; model.editingItem = nil } }
            )) {
                addSheet
            }
            // 分享 sheet 必须挂在详情 sheet 内容内：同一 presenter 同时只能存在一个 sheet，
            // 挂 TabView 层会在详情已弹出时被静默丢弃。
            .sheet(item: $model.selectedItem) { item in
                NavigationStack { detailSheet(item) }
                    .sheet(item: $model.shareTemplate) { template in
                        NavigationStack {
                            ShareStudioView(
                                items: model.items,
                                summary: model.summary,
                                currencyCode: model.currencyCode,
                                photos: model.photos,
                                initialTemplate: template,
                                onExport: { model.saveShareImage($0) },
                                onClose: { model.shareTemplate = nil }
                            )
                        }
                        .sheet(item: $model.shareFile) { ShareLink(item: $0.url) }
                    }
            }
            .sheet(item: $model.exportFile) { ShareLink(item: $0.url) }
            .sheet(isPresented: $model.showingPaywall) { paywall }
            .alert(String(localized: "Unable to save"), isPresented: Binding(
                get: { model.limitMessage != nil },
                set: { if !$0 { model.limitMessage = nil } }
            )) {
                Button(String(localized: "OK"), role: .cancel) {}
            } message: {
                Text(model.limitMessage ?? "")
            }
            .alert(String(localized: "Sold Price"), isPresented: Binding(
                get: { sellItem != nil },
                set: { if !$0 { sellItem = nil } }
            )) {
                TextField("0.00", text: $model.soldPriceInput)
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                Button(String(localized: "Confirm")) {
                    if let item = sellItem { Task { await model.markSold(item) } }
                    sellItem = nil
                }
                Button(String(localized: "Cancel"), role: .cancel) { sellItem = nil }
            }
    }

    @ViewBuilder
    private var tabContent: some View {
        NavigationStack {
            ItemsView(
                items: model.items,
                summary: model.summary,
                filter: model.filter,
                currencyCode: model.currencyCode,
                photos: model.photos,
                onFilter: { model.filter = $0 },
                onAdd: { model.showingAdd = true },
                onSelect: { model.selectedItem = $0 },
                onLoadSamples: { Task { await model.loadSampleItems() } }
            )
        }
        .tabItem {
            Label(String(localized: "Items"), systemImage: "square.stack")
                .accessibilityIdentifier("tab.items")
        }

        NavigationStack {
            InsightsView(
                items: model.items,
                summary: model.summary,
                currencyCode: model.currencyCode
            )
        }
        .tabItem {
            Label(String(localized: "Insights"), systemImage: "chart.bar")
                .accessibilityIdentifier("tab.insights")
        }

        NavigationStack {
            SettingsView(
                themeID: themeController.themeID,
                currencyCode: model.currencyCode,
                isPro: store.isUnlocked,
                onTheme: { themeController.themeID = $0 },
                onCurrency: { model.currencyCode = $0 },
                onExportCSV: { model.exportCSV() },
                onExportJSON: { model.exportJSON() },
                onExportPDF: { model.exportPDF() },
                onPro: { model.showingPaywall = true }
            )
        }
        .tabItem {
            Label(String(localized: "Settings"), systemImage: "gearshape")
                .accessibilityIdentifier("tab.settings")
        }
    }

    @ViewBuilder
    private var addSheet: some View {
        if let editing = model.editingItem {
            AddItemSheet(
                editing: editing,
                canSave: true,
                onSave: { saveDraft($0, editing: editing) },
                onLimitReached: reachedLimit
            )
        } else {
            AddItemSheet(
                defaultCurrency: model.currencyCode,
                canSave: model.canAdd,
                onSave: { saveDraft($0, editing: nil) },
                onLimitReached: reachedLimit
            )
        }
    }

    private func saveDraft(_ draft: OwnedItemDraft, editing: OwnedItem?) {
        Task {
            if let editing {
                var updated = editing
                updated.name = draft.name
                updated.categoryRaw = draft.category.rawValue
                updated.price = draft.price
                updated.currencyCode = draft.currencyCode
                updated.purchasedAt = draft.purchasedAt
                updated.warrantyExpiresAt = draft.warrantyExpiresAt
                updated.note = draft.note
                await model.update(updated)
                if let data = draft.photoData {
                    try? await model.setPhoto(data, for: updated.id)
                }
            } else {
                await model.add(draft: draft)
            }
            model.editingItem = nil
            model.showingAdd = false
        }
    }

    private func reachedLimit() {
        model.limitMessage = String(localized: "Free plan holds 10 active items. Archive one or unlock Pro.")
        model.showingPaywall = true
    }

    @ViewBuilder
    private func detailSheet(_ item: OwnedItem) -> some View {
        ItemDetailView(
            item: item,
            currencyCode: model.currencyCode,
            photoData: model.photos[item.id],
            onRetire: { Task { await model.markRetired(item) } },
            onSold: { sellItem = item },
            onEdit: { model.editingItem = item },
            onShare: { model.shareTemplate = $0 },
            onAddUse: { Task { await model.addUse(item) } },
            onClose: { model.selectedItem = nil }
        )
    }

    private var paywall: some View {
        PaywallView(
            product: store.product,
            isUnlocked: store.isUnlocked,
            onPurchase: {
                Task {
                    do { try await store.purchase() }
                    catch { model.limitMessage = error.localizedDescription }
                }
            },
            onRestore: {
                Task {
                    do { try await store.restore() }
                    catch { model.limitMessage = error.localizedDescription }
                }
            },
            onError: { model.limitMessage = $0 }
        )
    }
}
