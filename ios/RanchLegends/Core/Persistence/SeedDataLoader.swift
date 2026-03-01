import CoreData
import Foundation
import os

private let logger = Logger(subsystem: "com.ranchlegends", category: "SeedData")

@MainActor
final class SeedDataLoader {
    private let stack: CoreDataStack

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    private static let seedLoadedKey = "com.ranchlegends.seedDataLoaded"

    var isSeedDataLoaded: Bool {
        UserDefaults.standard.bool(forKey: Self.seedLoadedKey)
    }

    /// Load registries into memory — must be called on every launch.
    func loadRegistries() {
        loadSpeciesData()
        loadItemData()
    }

    /// Seed CoreData on first launch only, then initialize bestiary.
    func loadSeedDataIfNeeded() {
        // Registries are always loaded first
        loadRegistries()

        guard !isSeedDataLoaded else { return }

        seedItemsToDatabase()
        initializeBestiary()

        UserDefaults.standard.set(true, forKey: Self.seedLoadedKey)
    }

    // MARK: - Species Data (registry only)

    func loadSpeciesData() {
        guard let data = loadJSON(filename: "animals") else { return }
        do {
            let species = try JSONDecoder().decode([AnimalSpecies].self, from: data)
            SpeciesRegistry.shared.load(species: species)
        } catch {
            logger.error("Failed to decode animals.json: \(error.localizedDescription)")
        }
    }

    // MARK: - Item Data (registry only)

    func loadItemData() {
        guard let data = loadJSON(filename: "items") else { return }
        do {
            let items = try JSONDecoder().decode([Item].self, from: data)
            ItemRegistry.shared.load(items: items)
        } catch {
            logger.error("Failed to decode items.json: \(error.localizedDescription)")
        }
    }

    // MARK: - Seed items to CoreData (first launch only)

    private func seedItemsToDatabase() {
        guard let data = loadJSON(filename: "items") else { return }
        do {
            let items = try JSONDecoder().decode([Item].self, from: data)
            let context = stack.viewContext
            for item in items {
                let entity = NSEntityDescription.insertNewObject(
                    forEntityName: "ItemEntity", into: context
                ) as! ItemEntity
                entity.update(from: item)
            }
            stack.save(context: context)
        } catch {
            logger.error("Failed to seed items to CoreData: \(error.localizedDescription)")
        }
    }

    // MARK: - Bestiary Initialization

    func initializeBestiary() {
        let context = stack.viewContext
        let species = SpeciesRegistry.shared.allSpecies()

        for sp in species {
            let entity = NSEntityDescription.insertNewObject(
                forEntityName: "BestiaryEntryEntity", into: context
            ) as! BestiaryEntryEntity
            entity.id = UUID()
            entity.speciesId = sp.id
            entity.isUnlocked = false
            entity.firstDiscoveredAt = nil
        }

        stack.save(context: context)
    }

    // MARK: - Force Reseed (used after full reset)

    /// Clears the seed flag and re-seeds items + bestiary from scratch.
    func forceReseed() {
        UserDefaults.standard.removeObject(forKey: Self.seedLoadedKey)
        seedItemsToDatabase()
        initializeBestiary()
        UserDefaults.standard.set(true, forKey: Self.seedLoadedKey)
    }

    // MARK: - Give Starter Animal

    func giveStarterAnimal() -> Animal? {
        guard let starter = SpeciesRegistry.shared.starterSpecies else { return nil }

        let animal = Animal(
            id: UUID(),
            speciesId: starter.id,
            name: starter.name,
            grade: starter.grade,
            size: .normal,
            colorVariant: .normal,
            level: 1,
            happiness: 50,
            stamina: 100,
            bond: 0,
            growthStage: .adult,
            parentAId: nil,
            parentBId: nil,
            itemUsedId: nil,
            generation: 0,
            lineageDepth: 0,
            variantGene: nil,
            purityScore: 1.0,
            discoveredAt: Date(),
            isOnMarketplace: false
        )

        let repo = AnimalRepository(stack: stack)
        repo.save(animal: animal)

        // Mark in bestiary
        markBestiaryDiscovery(speciesId: starter.id)
        BreedingEngine.shared.markDiscovered(starter.id)

        return animal
    }

    // MARK: - Bestiary Discovery

    func markBestiaryDiscovery(speciesId: String) {
        let context = stack.viewContext
        let request = NSFetchRequest<BestiaryEntryEntity>(entityName: "BestiaryEntryEntity")
        request.predicate = NSPredicate(format: "speciesId == %@", speciesId)
        request.fetchLimit = 1

        do {
            if let entry = try context.fetch(request).first {
                if !entry.isUnlocked {
                    entry.isUnlocked = true
                    entry.firstDiscoveredAt = Date()
                    stack.save(context: context)
                }
            }
        } catch {
            logger.error("Bestiary discovery error: \(error.localizedDescription)")
        }
    }

    // MARK: - JSON Loading Helper

    private func loadJSON(filename: String) -> Data? {
        // Try bundle first
        if let url = Bundle.main.url(forResource: filename, withExtension: "json") {
            return try? Data(contentsOf: url)
        }

        // Fallback: look in Resources/Data/ relative to bundle
        if let url = Bundle.main.url(forResource: filename, withExtension: "json", subdirectory: "Data") {
            return try? Data(contentsOf: url)
        }

        logger.warning("Could not find \(filename).json in bundle")
        return nil
    }
}
