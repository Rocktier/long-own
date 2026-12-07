import Foundation
import LongownCore

public protocol ItemRepository: Sendable {
    func allItems() async -> [OwnedItem]
    func item(id: UUID) async -> OwnedItem?
    func add(_ item: OwnedItem) async
    func update(_ item: OwnedItem) async
    func remove(id: UUID) async
    func activeCount() async -> Int
}

/// Test/seeding repository. SwiftData replaces it in the shipping app.
public actor InMemoryItemRepository: ItemRepository {
    private var items: [UUID: OwnedItem] = [:]

    public init() {}

    public func allItems() async -> [OwnedItem] {
        items.values.sorted { $0.purchasedAt > $1.purchasedAt }
    }

    public func item(id: UUID) async -> OwnedItem? {
        items[id]
    }

    public func add(_ item: OwnedItem) async {
        items[item.id] = item
    }

    public func update(_ item: OwnedItem) async {
        items[item.id] = item
    }

    public func remove(id: UUID) async {
        items.removeValue(forKey: id)
    }

    public func activeCount() async -> Int {
        items.values.filter { $0.status == .active }.count
    }
}
