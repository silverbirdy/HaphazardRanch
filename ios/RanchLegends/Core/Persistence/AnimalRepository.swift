import CoreData
import Foundation
import os

private let logger = Logger(subsystem: "com.ranchlegends", category: "Persistence")

final class AnimalRepository {
    private let stack: CoreDataStack

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    func fetchAll(context: NSManagedObjectContext? = nil) -> [Animal] {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<AnimalEntity>(entityName: "AnimalEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "discoveredAt", ascending: false)]
        do {
            let animals = try ctx.fetch(request).map { $0.toAnimal() }
            return filterRegisteredSpecies(animals)
        } catch {
            logger.error("AnimalRepository fetchAll error: \(error.localizedDescription)")
            return []
        }
    }

    func fetchById(id: UUID, context: NSManagedObjectContext? = nil) -> Animal? {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<AnimalEntity>(entityName: "AnimalEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        do {
            guard let animal = try ctx.fetch(request).first?.toAnimal() else { return nil }
            return isRegisteredSpecies(animal.speciesId) ? animal : nil
        } catch {
            logger.error("AnimalRepository fetchById error: \(error.localizedDescription)")
            return nil
        }
    }

    func fetchBySpecies(speciesId: String, context: NSManagedObjectContext? = nil) -> [Animal] {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<AnimalEntity>(entityName: "AnimalEntity")
        request.predicate = NSPredicate(format: "speciesId == %@", speciesId)
        request.sortDescriptors = [NSSortDescriptor(key: "discoveredAt", ascending: false)]
        do {
            let animals = try ctx.fetch(request).map { $0.toAnimal() }
            return filterRegisteredSpecies(animals)
        } catch {
            logger.error("AnimalRepository fetchBySpecies error: \(error.localizedDescription)")
            return []
        }
    }

    @discardableResult
    func save(animal: Animal, context: NSManagedObjectContext? = nil) -> Bool {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<AnimalEntity>(entityName: "AnimalEntity")
        request.predicate = NSPredicate(format: "id == %@", animal.id as CVarArg)
        request.fetchLimit = 1

        do {
            let existing = try ctx.fetch(request).first
            if let entity = existing {
                entity.update(from: animal)
            } else {
                guard let entity = NSEntityDescription.insertNewObject(
                    forEntityName: "AnimalEntity", into: ctx
                ) as? AnimalEntity else {
                    logger.error("AnimalRepository save: failed to cast inserted object to AnimalEntity")
                    return false
                }
                entity.update(from: animal)
            }
            stack.save(context: ctx)
            return true
        } catch {
            logger.error("AnimalRepository save error: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func delete(animalId: UUID, context: NSManagedObjectContext? = nil) -> Bool {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<AnimalEntity>(entityName: "AnimalEntity")
        request.predicate = NSPredicate(format: "id == %@", animalId as CVarArg)
        request.fetchLimit = 1

        do {
            if let entity = try ctx.fetch(request).first {
                ctx.delete(entity)
                stack.save(context: ctx)
                return true
            }
            return false
        } catch {
            logger.error("AnimalRepository delete error: \(error.localizedDescription)")
            return false
        }
    }

    func fetchAdults(context: NSManagedObjectContext? = nil) -> [Animal] {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<AnimalEntity>(entityName: "AnimalEntity")
        request.predicate = NSPredicate(format: "growthStage == %@", GrowthStage.adult.rawValue)
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        do {
            let animals = try ctx.fetch(request).map { $0.toAnimal() }
            return filterRegisteredSpecies(animals)
        } catch {
            logger.error("AnimalRepository fetchAdults error: \(error.localizedDescription)")
            return []
        }
    }

    func count(context: NSManagedObjectContext? = nil) -> Int {
        let ctx = context ?? stack.viewContext
        let request = NSFetchRequest<AnimalEntity>(entityName: "AnimalEntity")
        do {
            return try ctx.count(for: request)
        } catch {
            return 0
        }
    }

    private func filterRegisteredSpecies(_ animals: [Animal]) -> [Animal] {
        guard !SpeciesRegistry.shared.allSpecies().isEmpty else { return animals }
        return animals.filter { isRegisteredSpecies($0.speciesId) }
    }

    private func isRegisteredSpecies(_ speciesId: String) -> Bool {
        // Synthetic hybrids (H_*) are generated at runtime by BreedingEngine
        // and won't exist in the static SpeciesRegistry.
        if speciesId.hasPrefix("H_") {
            return true
        }
        return SpeciesRegistry.shared.species(byId: speciesId) != nil
    }
}
