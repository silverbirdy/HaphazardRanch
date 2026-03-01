import CoreData
import Foundation
import os

private let logger = Logger(subsystem: "com.ranchlegends", category: "Persistence")

final class ItemRepository {
    private let stack: CoreDataStack

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    func fetchAll(context: NSManagedObjectContext? = nil) -> [Item] {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        do {
            return try ctx.fetch(request).map { $0.toItem() }
        } catch {
            logger.error("ItemRepository fetchAll error: \(error.localizedDescription)")
            return []
        }
    }

    func fetchById(id: String, context: NSManagedObjectContext? = nil) -> Item? {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.predicate = NSPredicate(format: "id == %@", id)
        request.fetchLimit = 1
        do {
            return try ctx.fetch(request).first?.toItem()
        } catch {
            logger.error("ItemRepository fetchById error: \(error.localizedDescription)")
            return nil
        }
    }

    /// Returns all items the player currently owns (quantity > 0), sorted by type then name.
    func fetchOwned(context: NSManagedObjectContext? = nil) -> [Item] {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.predicate = NSPredicate(format: "quantity > 0")
        request.sortDescriptors = [
            NSSortDescriptor(key: "itemType", ascending: true),
            NSSortDescriptor(key: "name", ascending: true)
        ]
        do {
            return try ctx.fetch(request).map { $0.toItem() }
        } catch {
            logger.error("ItemRepository fetchOwned error: \(error.localizedDescription)")
            return []
        }
    }

    func fetchByType(type: ItemType, context: NSManagedObjectContext? = nil) -> [Item] {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.predicate = NSPredicate(format: "itemType == %@", type.rawValue)
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        do {
            return try ctx.fetch(request).map { $0.toItem() }
        } catch {
            logger.error("ItemRepository fetchByType error: \(error.localizedDescription)")
            return []
        }
    }

    @discardableResult
    func save(item: Item, context: NSManagedObjectContext? = nil) -> Bool {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.predicate = NSPredicate(format: "id == %@", item.id)
        request.fetchLimit = 1

        do {
            let existing = try ctx.fetch(request).first
            if let entity = existing {
                entity.update(from: item)
            } else {
                let entity = NSEntityDescription.insertNewObject(
                    forEntityName: "ItemEntity", into: ctx
                ) as! ItemEntity
                entity.update(from: item)
            }
            stack.save(context: ctx)
            return true
        } catch {
            logger.error("ItemRepository save error: \(error.localizedDescription)")
            return false
        }
    }
}
