import CoreData
import Foundation
import os

private let logger = Logger(subsystem: "com.ranchlegends", category: "CoreData")

final class CoreDataStack {
    static let shared = CoreDataStack()

    let container: NSPersistentContainer

    /// Indicates whether the persistent store failed to load and fell back to in-memory.
    @Published private(set) var hasError: Bool = false

    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    private init() {
        let model = CoreDataStack.createManagedObjectModel()
        container = NSPersistentContainer(name: "RanchLegends", managedObjectModel: model)
        container.persistentStoreDescriptions.forEach {
            $0.shouldMigrateStoreAutomatically = true
            $0.shouldInferMappingModelAutomatically = true
        }
        container.loadPersistentStores { [weak self] _, error in
            if let error = error {
                logger.error("CoreData store failed to load: \(error.localizedDescription). Falling back to in-memory store.")
                self?.hasError = true
                // Fallback to in-memory store
                let description = NSPersistentStoreDescription()
                description.type = NSInMemoryStoreType
                self?.container.persistentStoreDescriptions = [description]
                self?.container.loadPersistentStores { _, fallbackError in
                    if let fallbackError = fallbackError {
                        logger.error("In-memory fallback also failed: \(fallbackError.localizedDescription)")
                    }
                }
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    /// For unit testing with in-memory store
    init(inMemory: Bool) {
        let model = CoreDataStack.createManagedObjectModel()
        container = NSPersistentContainer(name: "RanchLegends", managedObjectModel: model)
        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }
        container.persistentStoreDescriptions.forEach {
            $0.shouldMigrateStoreAutomatically = true
            $0.shouldInferMappingModelAutomatically = true
        }
        container.loadPersistentStores { [weak self] _, error in
            if let error = error {
                logger.error("CoreData store failed to load: \(error.localizedDescription)")
                self?.hasError = true
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func newBackgroundContext() -> NSManagedObjectContext {
        container.newBackgroundContext()
    }

    func save(context: NSManagedObjectContext? = nil) {
        let ctx = context ?? viewContext
        guard ctx.hasChanges else { return }
        do {
            try ctx.save()
        } catch {
            logger.error("CoreData save error: \(error.localizedDescription)")
        }
    }

    // MARK: - Programmatic Model

    static func createManagedObjectModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let animalEntity = createAnimalEntity()
        let itemEntity = createItemEntity()
        let breedingRecordEntity = createBreedingRecordEntity()
        let bestiaryEntryEntity = createBestiaryEntryEntity()
        let auctionListingEntity = createAuctionListingEntity()

        model.entities = [animalEntity, itemEntity, breedingRecordEntity, bestiaryEntryEntity, auctionListingEntity]
        return model
    }

    // MARK: - Entity Definitions

    private static func createAnimalEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "AnimalEntity"
        entity.managedObjectClassName = "AnimalEntity"

        entity.properties = [
            attribute("id", .UUIDAttributeType, optional: false),
            attribute("speciesId", .stringAttributeType, optional: false),
            attribute("name", .stringAttributeType, optional: false),
            attribute("nickname", .stringAttributeType, optional: true),
            attribute("grade", .stringAttributeType, optional: false),
            attribute("size", .stringAttributeType, optional: false),
            attribute("colorVariant", .stringAttributeType, optional: false),
            attribute("level", .integer16AttributeType, optional: false, defaultValue: 1),
            attribute("happiness", .doubleAttributeType, optional: false, defaultValue: 50.0),
            attribute("stamina", .doubleAttributeType, optional: false, defaultValue: 100.0),
            attribute("bond", .doubleAttributeType, optional: false, defaultValue: 0.0),
            attribute("growthStage", .stringAttributeType, optional: false, defaultValue: "adult"),
            attribute("parentAId", .UUIDAttributeType, optional: true),
            attribute("parentBId", .UUIDAttributeType, optional: true),
            attribute("itemUsedId", .stringAttributeType, optional: true),
            attribute("generation", .integer16AttributeType, optional: false, defaultValue: 0),
            attribute("lineageDepth", .integer16AttributeType, optional: false, defaultValue: 0),
            attribute("variantGene", .stringAttributeType, optional: true),
            attribute("purityScore", .doubleAttributeType, optional: false, defaultValue: 1.0),
            attribute("discoveredAt", .dateAttributeType, optional: false),
            attribute("isOnMarketplace", .booleanAttributeType, optional: false, defaultValue: false),
            attribute("hybridSpriteDefData", .binaryDataAttributeType, optional: true),
        ]

        return entity
    }

    private static func createItemEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "ItemEntity"
        entity.managedObjectClassName = "ItemEntity"

        entity.properties = [
            attribute("id", .stringAttributeType, optional: false),
            attribute("name", .stringAttributeType, optional: false),
            attribute("itemType", .stringAttributeType, optional: false),
            attribute("element", .stringAttributeType, optional: true),
            attribute("shopPriceGold", .integer32AttributeType, optional: false, defaultValue: 0),
            attribute("gemPrice", .integer16AttributeType, optional: false, defaultValue: 0),
            attribute("isAdDrop", .booleanAttributeType, optional: false, defaultValue: false),
            attribute("itemDescription", .stringAttributeType, optional: false, defaultValue: ""),
            attribute("effect", .stringAttributeType, optional: false, defaultValue: ""),
            attribute("quantity", .integer32AttributeType, optional: false, defaultValue: 0),
        ]

        return entity
    }

    private static func createBreedingRecordEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "BreedingRecordEntity"
        entity.managedObjectClassName = "BreedingRecordEntity"

        entity.properties = [
            attribute("id", .UUIDAttributeType, optional: false),
            attribute("parentAId", .UUIDAttributeType, optional: false),
            attribute("parentBId", .UUIDAttributeType, optional: false),
            attribute("itemUsedId", .stringAttributeType, optional: true),
            attribute("resultAnimalId", .UUIDAttributeType, optional: false),
            attribute("resultSpeciesId", .stringAttributeType, optional: false, defaultValue: ""),
            attribute("breedingDate", .dateAttributeType, optional: false),
        ]

        return entity
    }

    private static func createBestiaryEntryEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "BestiaryEntryEntity"
        entity.managedObjectClassName = "BestiaryEntryEntity"

        entity.properties = [
            attribute("id", .UUIDAttributeType, optional: false),
            attribute("speciesId", .stringAttributeType, optional: false),
            attribute("firstDiscoveredAt", .dateAttributeType, optional: true),
            attribute("isUnlocked", .booleanAttributeType, optional: false, defaultValue: false),
        ]

        return entity
    }

    private static func createAuctionListingEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "AuctionListingEntity"
        entity.managedObjectClassName = "AuctionListingEntity"

        entity.properties = [
            attribute("id", .UUIDAttributeType, optional: false),
            attribute("animalId", .UUIDAttributeType, optional: false),
            attribute("ownerId", .stringAttributeType, optional: false, defaultValue: "player"),
            attribute("minBid", .integer32AttributeType, optional: false, defaultValue: 0),
            attribute("currentBid", .integer32AttributeType, optional: false, defaultValue: 0),
            attribute("listedAt", .dateAttributeType, optional: false),
            attribute("expiresAt", .dateAttributeType, optional: false),
            attribute("status", .stringAttributeType, optional: false, defaultValue: "active"),
            attribute("npcWinnerId", .stringAttributeType, optional: true),
            attribute("finalPrice", .integer32AttributeType, optional: false, defaultValue: 0),
            attribute("bidEventsJSON", .stringAttributeType, optional: true),
            attribute("auctionMode", .stringAttributeType, optional: false, defaultValue: "quick"),
            attribute("speciesId", .stringAttributeType, optional: true),
        ]

        return entity
    }

    // MARK: - Attribute Helper

    private static func attribute(
        _ name: String,
        _ type: NSAttributeType,
        optional: Bool,
        defaultValue: Any? = nil
    ) -> NSAttributeDescription {
        let attr = NSAttributeDescription()
        attr.name = name
        attr.attributeType = type
        attr.isOptional = optional
        if let defaultValue = defaultValue {
            attr.defaultValue = defaultValue
        }
        return attr
    }
}
