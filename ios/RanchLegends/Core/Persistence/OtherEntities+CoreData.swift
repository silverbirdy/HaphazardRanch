import CoreData
import Foundation

// MARK: - ItemEntity

@objc(ItemEntity)
public class ItemEntity: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var name: String
    @NSManaged public var itemType: String
    @NSManaged public var element: String?
    @NSManaged public var shopPriceGold: Int32
    @NSManaged public var gemPrice: Int16
    @NSManaged public var isAdDrop: Bool
    @NSManaged public var itemDescription: String
    @NSManaged public var effect: String
    @NSManaged public var quantity: Int32
}

extension ItemEntity {
    func toItem() -> Item {
        Item(
            id: id,
            name: name,
            itemType: ItemType(rawValue: itemType) ?? .utility,
            element: element,
            shopPriceGold: Int(shopPriceGold),
            gemPrice: Int(gemPrice),
            isAdDrop: isAdDrop,
            description: itemDescription,
            effect: effect,
            quantity: Int(quantity)
        )
    }

    func update(from item: Item) {
        id = item.id
        name = item.name
        itemType = item.itemType.rawValue
        element = item.element
        shopPriceGold = Int32(item.shopPriceGold)
        gemPrice = Int16(item.gemPrice)
        isAdDrop = item.isAdDrop
        itemDescription = item.description
        effect = item.effect
    }
}

// MARK: - BreedingRecordEntity

@objc(BreedingRecordEntity)
public class BreedingRecordEntity: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var parentAId: UUID
    @NSManaged public var parentBId: UUID
    @NSManaged public var itemUsedId: String?
    @NSManaged public var resultAnimalId: UUID
    @NSManaged public var resultSpeciesId: String
    @NSManaged public var breedingDate: Date
}

// MARK: - BestiaryEntryEntity

@objc(BestiaryEntryEntity)
public class BestiaryEntryEntity: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var speciesId: String
    @NSManaged public var firstDiscoveredAt: Date?
    @NSManaged public var isUnlocked: Bool
}

