import CoreData
import Foundation
import SwiftUI

// MARK: - Bestiary Display Entry

struct BestiaryDisplayEntry: Identifiable {
    let id: String          // speciesId
    let species: AnimalSpecies
    let isDiscovered: Bool
    let firstDiscoveredAt: Date?
}

// MARK: - Bestiary ViewModel

@MainActor
final class BestiaryViewModel: ObservableObject {

    // MARK: Published

    @Published var displayEntries: [BestiaryDisplayEntry] = []
    @Published var selectedFamily: AnimalFamily? = nil   // nil = All
    @Published var searchText: String = ""

    // MARK: Private

    private let repository = BestiaryRepository()

    // MARK: - Computed: Filtered Entries

    var filteredEntries: [BestiaryDisplayEntry] {
        var result = displayEntries

        if let family = selectedFamily {
            result = result.filter { $0.species.family == family }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.isDiscovered && $0.species.name.lowercased().contains(query)
            }
        }

        return result
    }

    // MARK: - Computed: Stats

    var discoveredCount: Int {
        displayEntries.filter { $0.isDiscovered }.count
    }

    var totalCount: Int {
        displayEntries.count
    }

    var completionText: String {
        "\(discoveredCount) / \(totalCount) Discovered"
    }

    var progressByFamily: [AnimalFamily: (discovered: Int, total: Int)] {
        // Single pass — O(n) instead of O(n × families).
        var discoveredMap: [AnimalFamily: Int] = [:]
        var totalMap: [AnimalFamily: Int] = [:]
        for entry in displayEntries {
            let family = entry.species.family
            totalMap[family, default: 0] += 1
            if entry.isDiscovered {
                discoveredMap[family, default: 0] += 1
            }
        }
        return Dictionary(uniqueKeysWithValues: AnimalFamily.allCases.map { family in
            (family, (discovered: discoveredMap[family, default: 0], total: totalMap[family, default: 0]))
        })
    }

    // MARK: - Load

    func loadEntries(context: NSManagedObjectContext? = nil) {
        let ctx = context ?? CoreDataStack.shared.viewContext
        let allSpecies = SpeciesRegistry.shared.allSpecies()
        let unlockedEntities = repository.fetchAll(context: ctx)

        // Build a lookup: speciesId → entity
        var unlockedMap: [String: BestiaryEntryEntity] = [:]
        for entity in unlockedEntities {
            unlockedMap[entity.speciesId] = entity
        }

        displayEntries = allSpecies.map { species in
            if let entity = unlockedMap[species.id], entity.isUnlocked {
                return BestiaryDisplayEntry(
                    id: species.id,
                    species: species,
                    isDiscovered: true,
                    firstDiscoveredAt: entity.firstDiscoveredAt
                )
            } else {
                return BestiaryDisplayEntry(
                    id: species.id,
                    species: species,
                    isDiscovered: false,
                    firstDiscoveredAt: nil
                )
            }
        }
    }

    // MARK: - Unlock (called after hatching)

    func unlock(speciesId: String, context: NSManagedObjectContext? = nil) {
        let ctx = context ?? CoreDataStack.shared.viewContext
        let wasNew = repository.unlock(speciesId: speciesId, context: ctx)
        if wasNew {
            // Refresh only the affected entry for efficiency
            if let idx = displayEntries.firstIndex(where: { $0.id == speciesId }) {
                let species = displayEntries[idx].species
                displayEntries[idx] = BestiaryDisplayEntry(
                    id: speciesId,
                    species: species,
                    isDiscovered: true,
                    firstDiscoveredAt: Date()
                )
            } else {
                // Fallback: full reload
                loadEntries(context: ctx)
            }
        }
    }
}
