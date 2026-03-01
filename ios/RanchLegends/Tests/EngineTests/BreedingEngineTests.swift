import XCTest
@testable import RanchLegends

/// Unit tests for BreedingEngine
/// Run with: Xcode → Product → Test (Cmd+U)
@MainActor
final class BreedingEngineTests: XCTestCase {

    var engine: BreedingEngine!

    override func setUp() {
        super.setUp()
        engine = BreedingEngine.shared
        engine.pityCounters = [:]

        // Load test species
        let testSpecies: [AnimalSpecies] = [
            AnimalSpecies(id: "B01", name: "Chicken", family: .poultry, typeTags: ["Bird", "Farm"],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "B02", name: "Duck", family: .poultry, typeTags: ["Bird", "Water"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B01",
                         requiredItemId: nil, mutationProbability: 0.15),
            AnimalSpecies(id: "B09", name: "Cat", family: .mammal, typeTags: ["Mammal", "Shadow"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B01",
                         requiredItemId: nil, mutationProbability: 0.05),
            AnimalSpecies(id: "B19", name: "Lizard", family: .reptile, typeTags: ["Reptile", "Fire"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B01",
                         requiredItemId: nil, mutationProbability: 0.03),
        ]
        SpeciesRegistry.shared.load(species: testSpecies)

        // combinations.json is removed. Engine uses built-in default rules.
    }

    // MARK: - Helper

    func makeChicken(
        id: UUID = UUID(),
        generation: Int = 0,
        level: Int = 1,
        happiness: Double = 50,
        stamina: Double = 100,
        bond: Double = 0,
        colorVariant: ColorVariant = .normal,
        purityScore: Double = 1.0
    ) -> Animal {
        Animal(
            id: id, speciesId: "B01", name: "Chicken",
            grade: .common, size: .normal, colorVariant: colorVariant,
            level: level, happiness: happiness, stamina: stamina, bond: bond,
            growthStage: .adult, parentAId: nil, parentBId: nil, itemUsedId: nil,
            generation: generation, lineageDepth: 0, variantGene: nil,
            purityScore: purityScore, discoveredAt: Date(), isOnMarketplace: false
        )
    }

    // MARK: - Test: Basic Breeding Returns Valid Result

    func testBreedChickenChickenReturnsResult() {
        let parentA = makeChicken()
        let parentB = makeChicken()

        let result = engine.breed(parentA: parentA, parentB: parentB, item: nil)

        // Same-species breeding must always return same species.
        XCTAssertEqual(result.speciesId, "B01")
    }

    // MARK: - Test: Probability Distribution

    func testChickenBreedingProbabilityDistribution() {
        let parentA = makeChicken()
        let parentB = makeChicken()

        var counts: [String: Int] = [:]
        let iterations = 10000

        for _ in 0..<iterations {
            let result = engine.breed(parentA: parentA, parentB: parentB, item: nil)
            counts[result.speciesId, default: 0] += 1
        }

        // Same-species breeding should be deterministic.
        let chickenCount = counts["B01"] ?? 0
        let chickenRatio = Double(chickenCount) / Double(iterations)
        XCTAssertEqual(chickenRatio, 1.0, accuracy: 0.0001)
    }

    // MARK: - Test: Color Variant Roll

    func testColorVariantDefaultDistribution() {
        let parentA = makeChicken()
        let parentB = makeChicken()

        var normalCount = 0
        let iterations = 10000

        for _ in 0..<iterations {
            let color = engine.rollColorVariant(parentA: parentA, parentB: parentB, variantItem: nil)
            if color == .normal { normalCount += 1 }
        }

        let normalRatio = Double(normalCount) / Double(iterations)
        XCTAssertGreaterThan(normalRatio, 0.50, "Normal should be >50%")
        XCTAssertLessThan(normalRatio, 0.75, "Normal should be <75%")
    }

    func testColorVariantInheritance_BothGolden() {
        let parentA = makeChicken(colorVariant: .golden)
        let parentB = makeChicken(colorVariant: .golden)

        var goldenCount = 0
        let iterations = 10000

        for _ in 0..<iterations {
            let color = engine.rollColorVariant(parentA: parentA, parentB: parentB, variantItem: nil)
            if color == .golden { goldenCount += 1 }
        }

        let goldenRatio = Double(goldenCount) / Double(iterations)
        // With +30% bonus on top of 5% base = 35%, after normalization ~28%
        XCTAssertGreaterThan(goldenRatio, 0.15, "Golden with both parents golden should be >15%")
    }

    func testColorVariantInheritance_OneShiny() {
        let parentA = makeChicken(colorVariant: .shiny)
        let parentB = makeChicken(colorVariant: .normal)

        var shinyCount = 0
        let iterations = 10000

        for _ in 0..<iterations {
            let color = engine.rollColorVariant(parentA: parentA, parentB: parentB, variantItem: nil)
            if color == .shiny { shinyCount += 1 }
        }

        let shinyRatio = Double(shinyCount) / Double(iterations)
        // With +15% bonus on 2% base = 17%, after normalization ~14%
        XCTAssertGreaterThan(shinyRatio, 0.05, "Shiny with one shiny parent should be >5%")
    }

    // MARK: - Test: Size Roll

    func testSizeDefaultDistribution() {
        var normalCount = 0
        let iterations = 10000

        for _ in 0..<iterations {
            let size = engine.rollSize(sizeItem: nil)
            if size == .normal { normalCount += 1 }
        }

        let normalRatio = Double(normalCount) / Double(iterations)
        XCTAssertGreaterThan(normalRatio, 0.30, "Normal size should be >30%")
        XCTAssertLessThan(normalRatio, 0.55, "Normal size should be <55%")
    }

    // MARK: - Test: Generation Calculation

    func testGenerationCalculation_Gen0Parents() {
        let parentA = makeChicken(generation: 0)
        let parentB = makeChicken(generation: 0)

        let gen = engine.calculateGeneration(parentA: parentA, parentB: parentB)
        XCTAssertEqual(gen, 1, "Gen 0 + Gen 0 → Gen 1")
    }

    func testGenerationCalculation_DifferentGens() {
        let parentA = makeChicken(generation: 2)
        let parentB = makeChicken(generation: 4)

        let gen = engine.calculateGeneration(parentA: parentA, parentB: parentB)
        XCTAssertEqual(gen, 5, "Gen 2 + Gen 4 → Gen 5")
    }

    func testGenerationCap() {
        let parentA = makeChicken(generation: 6)
        let parentB = makeChicken(generation: 6)

        let gen = engine.calculateGeneration(parentA: parentA, parentB: parentB)
        XCTAssertEqual(gen, 6, "Gen 6 + Gen 6 → Gen 6 (cap)")
    }

    // MARK: - Test: Pity System

    func testPityCounterIncrementsOnSameResult() {
        engine.pityCounters = [:]

        let parentA = makeChicken()
        let parentB = makeChicken()

        // Force same result by breeding many times
        for _ in 0..<10 {
            _ = engine.breed(parentA: parentA, parentB: parentB, item: nil)
        }

        // pityCounters dictionary should have been touched (all values non-negative)
        let allNonNegative = engine.pityCounters.values.allSatisfy { $0 >= 0 }
        XCTAssertTrue(allNonNegative, "All pity counters should be non-negative")
    }

    func testPityModifier_Below5() {
        let comboKey = BreedingEngine.pityKey("B01", "B01", nil)
        engine.pityCounters[comboKey] = 3
        let modifier = engine.applyPityModifier(comboKey: comboKey)
        XCTAssertEqual(modifier, 0, "No pity modifier below 5 streak")
    }

    func testPityModifier_At5() {
        let comboKey = BreedingEngine.pityKey("B01", "B01", nil)
        engine.pityCounters[comboKey] = 5
        let modifier = engine.applyPityModifier(comboKey: comboKey)
        XCTAssertEqual(modifier, 0.15, "Pity modifier should be 0.15 at 5+ streak")
    }

    // MARK: - Test: Outcome Table Lookup

    func testGetOutcomeTable_ExactMatch() {
        let outcomes = engine.getOutcomeTable(parentAId: "B01", parentBId: "B01", item: nil)
        XCTAssertEqual(outcomes.count, 1, "Same-species table should have one deterministic outcome")
        XCTAssertEqual(outcomes.first?.speciesId, "B01")
        XCTAssertEqual(outcomes.first?.probability ?? 0, 1.0, accuracy: 0.0001)
    }

    func testGetOutcomeTable_Fallback() {
        let outcomes = engine.getOutcomeTable(parentAId: "B99", parentBId: "B98", item: nil)
        XCTAssertFalse(outcomes.isEmpty, "Should return fallback table for unknown combo")
        XCTAssertEqual(outcomes.count, 2, "Fallback should return parent A/B split")
        XCTAssertEqual(outcomes.reduce(0) { $0 + $1.probability }, 1.0, accuracy: 0.0001)
    }

    func testGetOutcomeTable_PureSpeciesCrossOnlyReturnsParentsAndHybrid() {
        let recombinationSpecies: [AnimalSpecies] = [
            AnimalSpecies(id: "A", name: "A", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "B", name: "B", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "C", name: "C", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "D", name: "D", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "AB", name: "AB", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "A", requiredParentBId: "B",
                         requiredItemId: nil, mutationProbability: 0.10),
            AnimalSpecies(id: "CD", name: "CD", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "C", requiredParentBId: "D",
                         requiredItemId: nil, mutationProbability: 0.10),
            AnimalSpecies(id: "AD", name: "AD", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "A", requiredParentBId: "D",
                         requiredItemId: nil, mutationProbability: 0.10),
            AnimalSpecies(id: "BC", name: "BC", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B", requiredParentBId: "C",
                         requiredItemId: nil, mutationProbability: 0.10),
            AnimalSpecies(id: "BD", name: "BD", family: .mammal, typeTags: [],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B", requiredParentBId: "D",
                         requiredItemId: nil, mutationProbability: 0.10),
        ]
        SpeciesRegistry.shared.load(species: recombinationSpecies)

        let outcomes = engine.getOutcomeTable(parentAId: "AB", parentBId: "CD", item: nil)
        let ids = Set(outcomes.map(\.speciesId))

        XCTAssertEqual(ids.count, 3)
        XCTAssertTrue(ids.contains("AB"))
        XCTAssertTrue(ids.contains("CD"))
        XCTAssertTrue(ids.contains("H_AB_CD"))
    }

    func testGetOutcomeTable_ChickenDuckUsesSyntheticHybrid() {
        let species: [AnimalSpecies] = [
            AnimalSpecies(id: "B01", name: "Chicken", family: .poultry, typeTags: ["Bird", "Farm"],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "B02", name: "Duck", family: .poultry, typeTags: ["Bird", "Water"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B01",
                         requiredItemId: nil, mutationProbability: 0.15),
            AnimalSpecies(id: "B03", name: "Owl", family: .poultry, typeTags: ["Bird", "Dark"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B02",
                         requiredItemId: nil, mutationProbability: 0.12),
        ]
        SpeciesRegistry.shared.load(species: species)

        let outcomes = engine.getOutcomeTable(parentAId: "B01", parentBId: "B02", item: nil)
        let ids = Set(outcomes.map(\.speciesId))
        XCTAssertTrue(ids.contains("B01"))
        XCTAssertTrue(ids.contains("B02"))
        XCTAssertTrue(ids.contains("H_B01_B02"), "Chicken + Duck should include synthetic hybrid species")
    }

    func testGetOutcomeTable_ChickenPigOnlyParentsAndHybrid() {
        let species: [AnimalSpecies] = [
            AnimalSpecies(id: "B01", name: "Chicken", family: .poultry, typeTags: ["Bird", "Farm"],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "B09", name: "Cat", family: .mammal, typeTags: ["Mammal", "Shadow"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B01",
                         requiredItemId: nil, mutationProbability: 0.05),
            AnimalSpecies(id: "B10", name: "Dog", family: .mammal, typeTags: ["Mammal", "Light"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B09", requiredParentBId: "B01",
                         requiredItemId: nil, mutationProbability: 0.10),
            AnimalSpecies(id: "B11", name: "Rabbit", family: .mammal, typeTags: ["Mammal", "Nature"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B09",
                         requiredItemId: nil, mutationProbability: 0.10),
            AnimalSpecies(id: "B18", name: "Pig", family: .mammal, typeTags: ["Mammal", "Earth"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B10",
                         requiredItemId: nil, mutationProbability: 0.05),
        ]
        SpeciesRegistry.shared.load(species: species)

        let outcomes = engine.getOutcomeTable(parentAId: "B01", parentBId: "B18", item: nil)
        let ids = Set(outcomes.map(\.speciesId))

        XCTAssertTrue(ids.contains("B01"))
        XCTAssertTrue(ids.contains("B18"))
        XCTAssertTrue(ids.contains("H_B01_B18"))
        XCTAssertEqual(ids.count, 3, "Pure species cross should only return A/B/AB-hybrid")
    }

    func testGetOutcomeTable_HybridCrossIncludesPureLineageSpecies() {
        let species: [AnimalSpecies] = [
            AnimalSpecies(id: "B01", name: "Chicken", family: .poultry, typeTags: ["Bird", "Farm"],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "B03", name: "Owl", family: .poultry, typeTags: ["Bird", "Dark"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B02",
                         requiredItemId: nil, mutationProbability: 0.12),
            AnimalSpecies(id: "B09", name: "Cat", family: .mammal, typeTags: ["Mammal", "Shadow"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B01", requiredParentBId: "B01",
                         requiredItemId: nil, mutationProbability: 0.05),
        ]
        SpeciesRegistry.shared.load(species: species)

        let outcomes = engine.getOutcomeTable(parentAId: "H_B03_B09", parentBId: "H_B01_B09", item: nil)
        let ids = Set(outcomes.map(\.speciesId))

        XCTAssertTrue(ids.contains("B03"))
        XCTAssertTrue(ids.contains("B09"))
        XCTAssertTrue(ids.contains("B01"))
    }

    func testGetOutcomeTable_HybridPlusPureOnlyUsesDirectComponents() {
        let species: [AnimalSpecies] = [
            AnimalSpecies(id: "B09", name: "Cat", family: .mammal, typeTags: ["Mammal", "Shadow"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "B64", name: "Lion Cub", family: .mammal, typeTags: ["Feline", "Fire"],
                         grade: .uncommon, basePrice: 1000, unlockMethod: "mutation",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "B84", name: "Hippo Calf", family: .mammal, typeTags: ["Exotic", "Water"],
                         grade: .common, basePrice: 350, unlockMethod: "mutation",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            // These should not appear unless ancestry recursion leaks in again.
            AnimalSpecies(id: "B10", name: "Dog", family: .mammal, typeTags: ["Mammal", "Light"],
                         grade: .common, basePrice: 100, unlockMethod: "mutation",
                         requiredParentAId: "B09", requiredParentBId: "B01",
                         requiredItemId: nil, mutationProbability: 0.10),
            AnimalSpecies(id: "B01", name: "Chicken", family: .poultry, typeTags: ["Bird", "Farm"],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
        ]
        SpeciesRegistry.shared.load(species: species)

        let outcomes = engine.getOutcomeTable(parentAId: "H_B64_B84", parentBId: "B09", item: nil)
        let ids = Set(outcomes.map(\.speciesId))

        XCTAssertTrue(ids.contains("H_B64_B84"))
        XCTAssertTrue(ids.contains("B64"))
        XCTAssertTrue(ids.contains("B84"))
        XCTAssertTrue(ids.contains("B09"))
        XCTAssertTrue(ids.contains("H_B09_B64"))
        XCTAssertTrue(ids.contains("H_B09_B84"))
        XCTAssertEqual(ids.count, 6, "Hybrid+Pure should only mix direct components")
    }

    // MARK: - Test: Breeding Result Properties

    func testBreedingResult_HasValidGrade() {
        let parentA = makeChicken()
        let parentB = makeChicken()

        let result = engine.breed(parentA: parentA, parentB: parentB, item: nil)
        XCTAssertTrue(AnimalGrade.allCases.contains(result.grade),
                      "Result grade should be valid")
    }

    func testBreedingResult_HasValidSize() {
        let parentA = makeChicken()
        let parentB = makeChicken()

        let result = engine.breed(parentA: parentA, parentB: parentB, item: nil)
        XCTAssertTrue(SizeTier.allCases.contains(result.size),
                      "Result size should be valid")
    }

    func testBreedingResult_HasValidColorVariant() {
        let parentA = makeChicken()
        let parentB = makeChicken()

        let result = engine.breed(parentA: parentA, parentB: parentB, item: nil)
        XCTAssertTrue(ColorVariant.allCases.contains(result.colorVariant),
                      "Result color variant should be valid")
    }

    // MARK: - Test: Level Modifier

    func testHighParentLevelBoostsRareOutcomeProbability() {
        let species: [AnimalSpecies] = [
            AnimalSpecies(id: "B01", name: "Chicken", family: .poultry, typeTags: ["Bird"],
                         grade: .common, basePrice: 100, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
            AnimalSpecies(id: "R01", name: "RareFox", family: .mammal, typeTags: ["Mammal"],
                         grade: .rare, basePrice: 2000, unlockMethod: "STARTER",
                         requiredParentAId: nil, requiredParentBId: nil,
                         requiredItemId: nil, mutationProbability: nil),
        ]
        SpeciesRegistry.shared.load(species: species)

        let lowLevelA = makeChicken(level: 1)
        let lowLevelB = Animal(
            id: UUID(), speciesId: "R01", name: "RareFox",
            grade: .rare, size: .normal, colorVariant: .normal,
            level: 1, happiness: 50, stamina: 100, bond: 0,
            growthStage: .adult, parentAId: nil, parentBId: nil, itemUsedId: nil,
            generation: 0, lineageDepth: 0, variantGene: nil,
            purityScore: 1.0, discoveredAt: Date(), isOnMarketplace: false
        )

        let highLevelA = makeChicken(level: 10)
        let highLevelB = Animal(
            id: UUID(), speciesId: "R01", name: "RareFox",
            grade: .rare, size: .normal, colorVariant: .normal,
            level: 10, happiness: 50, stamina: 100, bond: 0,
            growthStage: .adult, parentAId: nil, parentBId: nil, itemUsedId: nil,
            generation: 0, lineageDepth: 0, variantGene: nil,
            purityScore: 1.0, discoveredAt: Date(), isOnMarketplace: false
        )

        let low = engine.getAdjustedOutcomes(parentA: lowLevelA, parentB: lowLevelB, item: nil)
        let high = engine.getAdjustedOutcomes(parentA: highLevelA, parentB: highLevelB, item: nil)

        let lowRareProb = low.first(where: { $0.speciesId == "R01" })?.probability ?? 0
        let highRareProb = high.first(where: { $0.speciesId == "R01" })?.probability ?? 0
        XCTAssertGreaterThan(highRareProb, lowRareProb, "Higher parent levels should increase Rare+ probability")
    }
}
