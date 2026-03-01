import Foundation

enum ItemType: String, Codable, CaseIterable {
    case elementStone
    case fantasyCatalyst
    case prehistoricCatalyst
    case colorVariant
    case size
    case utility
    case premium
}

struct Item: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let itemType: ItemType
    let element: String?
    let shopPriceGold: Int
    let gemPrice: Int
    let isAdDrop: Bool
    let description: String
    let effect: String
    /// Player-owned quantity. Populated from CoreData; always 0 when decoded from JSON.
    var quantity: Int

    private enum CodingKeys: String, CodingKey {
        case id, name, itemType, element, shopPriceGold, gemPrice, isAdDrop, description, effect
    }

    init(id: String, name: String, itemType: ItemType, element: String?,
         shopPriceGold: Int, gemPrice: Int, isAdDrop: Bool,
         description: String, effect: String, quantity: Int = 0) {
        self.id = id; self.name = name; self.itemType = itemType
        self.element = element; self.shopPriceGold = shopPriceGold
        self.gemPrice = gemPrice; self.isAdDrop = isAdDrop
        self.description = description; self.effect = effect
        self.quantity = quantity
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        itemType = try c.decode(ItemType.self, forKey: .itemType)
        element = try c.decodeIfPresent(String.self, forKey: .element)
        shopPriceGold = try c.decode(Int.self, forKey: .shopPriceGold)
        gemPrice = try c.decode(Int.self, forKey: .gemPrice)
        isAdDrop = try c.decode(Bool.self, forKey: .isAdDrop)
        description = try c.decode(String.self, forKey: .description)
        effect = try c.decode(String.self, forKey: .effect)
        quantity = 0
    }

    /// Whether this item is used in the breeding slot (vs inventory use)
    var isBreedingSlotItem: Bool {
        switch itemType {
        case .elementStone, .fantasyCatalyst, .prehistoricCatalyst,
             .colorVariant, .size, .premium:
            return true
        case .utility:
            return false
        }
    }

    /// Whether this item unlocks Rare+ outcomes
    var unlocksRare: Bool {
        switch itemType {
        case .elementStone: return true
        default: return false
        }
    }

    /// Whether this item unlocks Epic/Legendary outcomes
    var unlocksEpicOrHigher: Bool {
        switch itemType {
        case .fantasyCatalyst, .prehistoricCatalyst, .premium: return true
        default: return false
        }
    }

    static func == (lhs: Item, rhs: Item) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Item Registry

final class ItemRegistry {
    static let shared = ItemRegistry()

    private var itemMap: [String: Item] = [:]
    private var itemList: [Item] = []

    private init() {}

    func load(items: [Item]) {
        itemList = items
        itemMap = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
    }

    func item(byId id: String) -> Item? {
        itemMap[id]
    }

    func allItems() -> [Item] {
        itemList
    }

    func items(byType type: ItemType) -> [Item] {
        itemList.filter { $0.itemType == type }
    }
}
