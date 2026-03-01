import Foundation

struct AnimalSpecies: Identifiable, Codable {
    let id: String
    let name: String
    let family: AnimalFamily
    let typeTags: [String]
    let grade: AnimalGrade
    let basePrice: Int
    let unlockMethod: String
    let requiredParentAId: String?
    let requiredParentBId: String?
    let requiredItemId: String?
    let mutationProbability: Double?

    /// Whether this species is the starter animal
    var isStarter: Bool {
        unlockMethod == "STARTER"
    }

    /// Whether this species requires specific breeding (not mutation)
    var requiresSpecificBreeding: Bool {
        requiredParentAId != nil && requiredParentBId != nil
    }

    /// Whether this species requires an item to breed
    var requiresItem: Bool {
        requiredItemId != nil
    }
}

// MARK: - Species Registry

final class SpeciesRegistry {
    static let shared = SpeciesRegistry()

    private var speciesMap: [String: AnimalSpecies] = [:]
    private var speciesList: [AnimalSpecies] = []

    private init() {}

    func load(species: [AnimalSpecies]) {
        speciesList = species
        speciesMap = Dictionary(uniqueKeysWithValues: species.map { ($0.id, $0) })
    }

    func species(byId id: String) -> AnimalSpecies? {
        speciesMap[id]
    }

    func allSpecies() -> [AnimalSpecies] {
        speciesList
    }

    func species(byFamily family: AnimalFamily) -> [AnimalSpecies] {
        speciesList.filter { $0.family == family }
    }

    func species(byGrade grade: AnimalGrade) -> [AnimalSpecies] {
        speciesList.filter { $0.grade == grade }
    }

    var starterSpecies: AnimalSpecies? {
        speciesList.first { $0.isStarter }
    }
}
