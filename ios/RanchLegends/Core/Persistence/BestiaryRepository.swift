import CoreData
import Foundation
import os

private let logger = Logger(subsystem: "com.ranchlegends", category: "Bestiary")

final class BestiaryRepository {
    private let stack: CoreDataStack

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    // MARK: - Fetch All

    func fetchAll(context: NSManagedObjectContext? = nil) -> [BestiaryEntryEntity] {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<BestiaryEntryEntity>(entityName: "BestiaryEntryEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "speciesId", ascending: true)]
        do {
            return try ctx.fetch(request)
        } catch {
            logger.error("BestiaryRepository fetchAll error: \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Fetch Single Entry

    func fetchEntry(speciesId: String, context: NSManagedObjectContext? = nil) -> BestiaryEntryEntity? {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<BestiaryEntryEntity>(entityName: "BestiaryEntryEntity")
        request.predicate = NSPredicate(format: "speciesId == %@", speciesId)
        request.fetchLimit = 1
        do {
            return try ctx.fetch(request).first
        } catch {
            logger.error("BestiaryRepository fetchEntry error: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Check Unlocked

    func isUnlocked(speciesId: String, context: NSManagedObjectContext? = nil) -> Bool {
        guard let entry = fetchEntry(speciesId: speciesId, context: context) else {
            return false
        }
        return entry.isUnlocked
    }

    // MARK: - Unlock (create or update)

    @discardableResult
    func unlock(speciesId: String, context: NSManagedObjectContext? = nil) -> Bool {
        let ctx = context ?? stack.viewContext

        // If entry already exists and is unlocked, nothing to do
        if let existing = fetchEntry(speciesId: speciesId, context: ctx) {
            guard !existing.isUnlocked else { return false }
            existing.isUnlocked = true
            existing.firstDiscoveredAt = Date()
            stack.save(context: ctx)
            return true
        }

        // Create new entry
        guard let entity = NSEntityDescription.insertNewObject(
            forEntityName: "BestiaryEntryEntity", into: ctx
        ) as? BestiaryEntryEntity else {
            logger.error("BestiaryRepository unlock: failed to create entity for \(speciesId)")
            return false
        }
        entity.id = UUID()
        entity.speciesId = speciesId
        entity.isUnlocked = true
        entity.firstDiscoveredAt = Date()
        stack.save(context: ctx)
        return true
    }
}
