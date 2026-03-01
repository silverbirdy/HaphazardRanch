import Foundation

// MARK: - Breeding Result

struct BreedingResult {
    let speciesId: String
    let grade: AnimalGrade
    let colorVariant: ColorVariant
    let size: SizeTier
    let generation: Int
    let variantGene: String?
    let geneticPurity: GeneticPurity
    let purityScore: Double
    let isNewDiscovery: Bool
}

// MARK: - Breeding Outcome Definitions

struct BreedingOutcome: Codable {
    let speciesId: String
    let probability: Double
    let grade: String
    let isLocked: Bool
}

// MARK: - Grade Modifiers

struct GradeModifiers {
    var levelBonus: Double = 0
    var pityBonus: Double = 0
    var adBoostBonus: Double = 0
    var purityBonus: Double = 0
    var generationBonus: Double = 0

    var totalRarePlusBonus: Double {
        levelBonus + pityBonus + adBoostBonus + purityBonus + generationBonus
    }
}

// MARK: - Breeding Engine

@MainActor
final class BreedingEngine {
    static let shared = BreedingEngine()

    private var discoveredSpecies: Set<String> = []

    /// Pity counters: per-combo tracking of consecutive same-result breeds
    /// Key = "parentAId|parentBId|itemId" (sorted), Value = consecutive count
    var pityCounters: [String: Int] = [:]
    /// Last result species per combo key
    private var lastResultSpecies: [String: String] = [:]

    private init() {}

    func setDiscoveredSpecies(_ species: Set<String>) {
        discoveredSpecies = species
    }

    func markDiscovered(_ speciesId: String) {
        discoveredSpecies.insert(speciesId)
    }

    // MARK: - Core Breeding

    func breed(
        parentA: Animal,
        parentB: Animal,
        item: Item?,
        bonusRareChance: Double = 0
    ) -> BreedingResult {
        // 1. Get outcome table
        let outcomes = getOutcomeTable(
            parentAId: parentA.speciesId,
            parentBId: parentB.speciesId,
            item: item
        )

        // 2. Calculate modifiers
        var modifiers = GradeModifiers()
        let levelSum = parentA.level + parentB.level
        if levelSum >= 20 {
            modifiers.levelBonus = 0.05
        }
        modifiers.adBoostBonus = bonusRareChance
        let comboKey = Self.pityKey(parentA.speciesId, parentB.speciesId, item?.id)
        modifiers.pityBonus = applyPityModifier(comboKey: comboKey)

        // Purity bonus
        let avgPurity = (parentA.purityScore + parentB.purityScore) / 2.0
        if GeneticPurity.from(score: avgPurity) == .purebred {
            modifiers.purityBonus = 0.12
        }

        // Generation bonus: +3% per gen above 1 (average)
        let avgGen = Double(parentA.generation + parentB.generation) / 2.0
        if avgGen > 1 {
            modifiers.generationBonus = (avgGen - 1) * 0.03
        }

        // 3. Roll species from outcome table
        let selectedOutcome = rollOutcome(outcomes: outcomes, modifiers: modifiers)
        let selectedSpeciesId = selectedOutcome.speciesId

        // 4a. Grade: inherited from parents (rarer parents → rarer offspring)
        let selectedGrade = calculateInheritedGrade(parentA: parentA, parentB: parentB, modifiers: modifiers)

        // 4. Update pity counter (per-combo)
        if selectedSpeciesId == lastResultSpecies[comboKey] {
            pityCounters[comboKey, default: 0] += 1
        } else {
            pityCounters[comboKey] = 0
        }
        lastResultSpecies[comboKey] = selectedSpeciesId

        // 5. Roll color variant
        let color = rollColorVariant(parentA: parentA, parentB: parentB, variantItem: item)

        // 6. Roll size
        let size = rollSize(sizeItem: item)

        // 7. Calculate generation
        let generation = calculateGeneration(parentA: parentA, parentB: parentB)

        // 8. Calculate purity
        let purityScore = calculatePurityScore(parentA: parentA, parentB: parentB, resultSpeciesId: selectedSpeciesId)
        let geneticPurity = GeneticPurity.from(score: purityScore)

        // 9. Variant gene inheritance
        let variantGene: String? = {
            if color != .normal { return color.rawValue }
            if parentA.variantGene != nil { return parentA.variantGene }
            if parentB.variantGene != nil { return parentB.variantGene }
            return nil
        }()

        // 10. Check if new discovery
        let isNewDiscovery = !discoveredSpecies.contains(selectedSpeciesId)

        return BreedingResult(
            speciesId: selectedSpeciesId,
            grade: selectedGrade,
            colorVariant: color,
            size: size,
            generation: generation,
            variantGene: variantGene,
            geneticPurity: geneticPurity,
            purityScore: purityScore,
            isNewDiscovery: isNewDiscovery
        )
    }

    // MARK: - Outcome Table

    func getOutcomeTable(
        parentAId: String,
        parentBId: String,
        item: Item?
    ) -> [BreedingOutcome] {
        if parentAId == parentBId {
            let gradeRaw = SpeciesRegistry.shared.species(byId: parentAId)?.grade.rawValue ?? "common"
            return [
                BreedingOutcome(
                    speciesId: parentAId,
                    probability: 1.0,
                    grade: gradeRaw,
                    isLocked: false
                ),
            ]
        }

        let allSpecies = SpeciesRegistry.shared.allSpecies()
        let speciesById = Dictionary(uniqueKeysWithValues: allSpecies.map { ($0.id, $0) })
        let parentAGradeRaw = speciesById[parentAId]?.grade.rawValue ?? "common"
        let parentBGradeRaw = speciesById[parentBId]?.grade.rawValue ?? "common"
        _ = item

        let pureCross = isPureSpeciesId(parentAId)
            && isPureSpeciesId(parentBId)
            && speciesById[parentAId] != nil
            && speciesById[parentBId] != nil
        if pureCross {
            let hybridSpeciesId = syntheticHybridSpeciesId(parentAId, parentBId)
            let hybridGradeRaw = hybridGradeRaw(parentAId: parentAId, parentBId: parentBId, speciesById: speciesById)
            return normalizeOutcomes([
                BreedingOutcome(speciesId: parentAId, probability: 0.35, grade: parentAGradeRaw, isLocked: false),
                BreedingOutcome(speciesId: parentBId, probability: 0.35, grade: parentBGradeRaw, isLocked: false),
                BreedingOutcome(speciesId: hybridSpeciesId, probability: 0.30, grade: hybridGradeRaw, isLocked: false),
            ])
        }

        // Unknown pure-species IDs fall back to a simple parent split.
        let parentAKnownOrHybrid = speciesById[parentAId] != nil || parentAId.hasPrefix("H_")
        let parentBKnownOrHybrid = speciesById[parentBId] != nil || parentBId.hasPrefix("H_")
        if !parentAKnownOrHybrid || !parentBKnownOrHybrid {
            return defaultOutcomeTable(parentAId: parentAId, parentBId: parentBId)
        }

        let allelesA = directAlleles(from: parentAId)
        let allelesB = directAlleles(from: parentBId)

        var weightMap: [String: Double] = [:]
        func addWeight(_ speciesId: String, _ weight: Double) {
            guard weight > 0 else { return }
            weightMap[speciesId, default: 0] += weight
        }

        // Parent species are always valid outcomes for cross breeding.
        addWeight(parentAId, 3.0)
        addWeight(parentBId, 3.0)

        // Component singles only: no ancestry recursion, no unrelated recipe expansion.
        for speciesId in allelesA.union(allelesB) where speciesId != parentAId && speciesId != parentBId {
            guard speciesById[speciesId] != nil else { continue }
            addWeight(speciesId, 1.1)
        }

        // Cross hybrids from one allele of each parent side.
        for a in allelesA {
            for b in allelesB where a != b {
                let hybridId = syntheticHybridSpeciesId(a, b)
                if hybridId == parentAId || hybridId == parentBId { continue }
                addWeight(hybridId, 0.9)
            }
        }

        guard !weightMap.isEmpty else {
            return defaultOutcomeTable(parentAId: parentAId, parentBId: parentBId)
        }

        let outcomes = weightMap.map { speciesId, weight -> BreedingOutcome in
            let species = speciesById[speciesId] ?? SpeciesRegistry.shared.species(byId: speciesId)
            let gradeRaw: String
            if let species {
                gradeRaw = species.grade.rawValue
            } else if let components = parseHybridComponents(speciesId), components.count >= 2 {
                gradeRaw = hybridGradeRaw(parentAId: components[0], parentBId: components[1], speciesById: speciesById)
            } else {
                gradeRaw = "common"
            }
            return BreedingOutcome(
                speciesId: speciesId,
                probability: weight,
                grade: gradeRaw,
                isLocked: false
            )
        }
        guard !outcomes.isEmpty else {
            return defaultOutcomeTable(parentAId: parentAId, parentBId: parentBId)
        }
        return normalizeOutcomes(outcomes)
    }

    private func defaultOutcomeTable(parentAId: String, parentBId: String) -> [BreedingOutcome] {
        // Different species: 50% A, 50% B
        [
            BreedingOutcome(speciesId: parentAId, probability: 0.50, grade: "common", isLocked: false),
            BreedingOutcome(speciesId: parentBId, probability: 0.50, grade: "common", isLocked: false),
        ]
    }

    private func isPureSpeciesId(_ speciesId: String) -> Bool {
        !speciesId.hasPrefix("H_")
    }

    private func parseHybridComponents(_ speciesId: String) -> [String]? {
        guard speciesId.hasPrefix("H_") else { return nil }
        let parts = String(speciesId.dropFirst(2))
            .split(separator: "_")
            .map(String.init)
        guard parts.count >= 2 else { return nil }
        return parts
    }

    private func directAlleles(from speciesId: String) -> Set<String> {
        if let components = parseHybridComponents(speciesId) {
            return Set(components)
        }
        return [speciesId]
    }

    private func syntheticHybridSpeciesId(_ parentAId: String, _ parentBId: String) -> String {
        let sorted = [parentAId, parentBId].sorted()
        return "H_\(sorted[0])_\(sorted[1])"
    }

    private func hybridGradeRaw(
        parentAId: String,
        parentBId: String,
        speciesById: [String: AnimalSpecies]
    ) -> String {
        let parentAGrade = speciesById[parentAId]?.grade ?? .common
        let parentBGrade = speciesById[parentBId]?.grade ?? .common
        let grades = AnimalGrade.allCases
        let indexA = grades.firstIndex(of: parentAGrade) ?? 0
        let indexB = grades.firstIndex(of: parentBGrade) ?? 0
        return grades[(indexA + indexB) / 2].rawValue
    }

    private func normalizeOutcomes(_ outcomes: [BreedingOutcome]) -> [BreedingOutcome] {
        let total = outcomes.reduce(0.0) { $0 + $1.probability }
        guard total > 0 else { return outcomes }

        return outcomes.map {
            BreedingOutcome(
                speciesId: $0.speciesId,
                probability: $0.probability / total,
                grade: $0.grade,
                isLocked: $0.isLocked
            )
        }
    }

    // MARK: - Roll Functions

    private func rollOutcome(
        outcomes: [BreedingOutcome],
        modifiers: GradeModifiers
    ) -> BreedingOutcome {
        guard !outcomes.isEmpty else {
            return BreedingOutcome(speciesId: "B01", probability: 1.0, grade: "common", isLocked: false)
        }

        // Apply modifier: boost Rare+ outcomes
        var adjusted = outcomes.map { outcome -> (outcome: BreedingOutcome, adjustedProb: Double) in
            let grade = AnimalGrade(rawValue: outcome.grade) ?? .common
            var prob = outcome.probability
            if grade >= .rare {
                prob += modifiers.totalRarePlusBonus * outcome.probability
            }
            return (outcome, max(0, prob))
        }

        // Normalize probabilities
        let totalProb = adjusted.reduce(0.0) { $0 + $1.adjustedProb }
        if totalProb > 0 {
            adjusted = adjusted.map { ($0.outcome, $0.adjustedProb / totalProb) }
        }

        // Roll
        let roll = Double.random(in: 0..<1)
        var cumulative = 0.0
        for entry in adjusted {
            cumulative += entry.adjustedProb
            if roll < cumulative {
                return entry.outcome
            }
        }

        // Fallback: floating-point normalization error left cumulative just below roll.
        // Return the last (highest-probability) outcome rather than crashing.
        return outcomes.last ?? BreedingOutcome(speciesId: "B01", probability: 1.0, grade: "common", isLocked: false)
    }

    func rollColorVariant(
        parentA: Animal,
        parentB: Animal,
        variantItem: Item?
    ) -> ColorVariant {
        // Start with base probabilities
        var probs: [ColorVariant: Double] = [:]
        for variant in ColorVariant.allCases {
            probs[variant] = variant.baseProbability
        }

        // Apply variant item boost
        if let item = variantItem, item.itemType == .colorVariant {
            switch item.id {
            case "CV01": probs[.spotted] = 0.35
            case "CV02": probs[.melanistic] = 0.15
            case "CV03": probs[.albino] = 0.10
            case "CV04": probs[.golden] = 0.08
            case "CV05": probs[.shiny] = 0.05
            case "CV06":
                // Rainbow Essence: all rare variants ×5
                for variant in [ColorVariant.spotted, .melanistic, .albino, .golden, .shiny] {
                    probs[variant] = (probs[variant] ?? 0) * 5
                }
            default: break
            }
        }

        // Apply parental inheritance
        let parentAVariant = parentA.colorVariant
        let parentBVariant = parentB.colorVariant

        if parentAVariant != .normal && parentBVariant != .normal {
            if parentAVariant == parentBVariant {
                // Both parents same non-normal: +30%
                probs[parentAVariant] = (probs[parentAVariant] ?? 0) + 0.30
            } else {
                // Different non-normal: +10% each
                probs[parentAVariant] = (probs[parentAVariant] ?? 0) + 0.10
                probs[parentBVariant] = (probs[parentBVariant] ?? 0) + 0.10
            }
        } else if parentAVariant != .normal {
            // One parent non-normal: +15%
            probs[parentAVariant] = (probs[parentAVariant] ?? 0) + 0.15
        } else if parentBVariant != .normal {
            probs[parentBVariant] = (probs[parentBVariant] ?? 0) + 0.15
        }

        // Normalize
        let total = probs.values.reduce(0, +)
        if total > 0 {
            for key in probs.keys {
                probs[key] = (probs[key] ?? 0) / total
            }
        }

        // Roll
        let roll = Double.random(in: 0..<1)
        var cumulative = 0.0
        for variant in ColorVariant.allCases {
            cumulative += probs[variant] ?? 0
            if roll < cumulative {
                return variant
            }
        }

        return .normal
    }

    func rollSize(sizeItem: Item?) -> SizeTier {
        var probs: [SizeTier: Double] = [:]
        for size in SizeTier.allCases {
            probs[size] = size.baseProbability
        }

        // Apply size item
        if let item = sizeItem, item.itemType == .size {
            switch item.id {
            case "SI01": probs[.tiny] = 0.60
            case "SI02": probs[.large] = 0.60
            case "SI03": probs[.giant] = 0.30
            case "SI04":
                probs = [.tiny: 0, .small: 0, .normal: 1.0, .large: 0, .giant: 0]
                return .normal
            default: break
            }
        }

        // Normalize
        let total = probs.values.reduce(0, +)
        if total > 0 {
            for key in probs.keys {
                probs[key] = (probs[key] ?? 0) / total
            }
        }

        // Roll
        let roll = Double.random(in: 0..<1)
        var cumulative = 0.0
        for size in SizeTier.allCases {
            cumulative += probs[size] ?? 0
            if roll < cumulative {
                return size
            }
        }

        return .normal
    }

    /// Grade is inherited from parents: floor(avg) as base, modifiers can upgrade by 1
    /// common=0, uncommon=1, rare=2, epic=3, legendary=4
    private func calculateInheritedGrade(
        parentA: Animal,
        parentB: Animal,
        modifiers: GradeModifiers
    ) -> AnimalGrade {
        let grades = AnimalGrade.allCases
        let indexA = grades.firstIndex(of: parentA.grade) ?? 0
        let indexB = grades.firstIndex(of: parentB.grade) ?? 0
        // Floor average: e.g. uncommon(1)+rare(2) = 1 → uncommon base
        let baseIndex = (indexA + indexB) / 2
        // Upgrade chance driven by breeding modifiers (purity, generation, pity, ad boost…)
        var finalIndex = baseIndex
        let upgradeChance = modifiers.totalRarePlusBonus
        if upgradeChance > 0, Double.random(in: 0..<1) < upgradeChance {
            finalIndex = min(baseIndex + 1, grades.count - 1)
        }
        return grades[finalIndex]
    }

    func calculateGeneration(parentA: Animal, parentB: Animal) -> Int {
        min(6, max(parentA.generation, parentB.generation) + 1)
    }

    // MARK: - Pity System

    /// After 5+ same results for a specific combo, add +15% to highest grade available
    func applyPityModifier(comboKey: String) -> Double {
        if (pityCounters[comboKey] ?? 0) >= 5 {
            return 0.15
        }
        return 0
    }

    /// Generate a sorted pity key for a parent combo (order-independent)
    static func pityKey(_ parentAId: String, _ parentBId: String, _ itemId: String?) -> String {
        let sorted = [parentAId, parentBId].sorted()
        let itemPart = itemId ?? "none"
        return "\(sorted[0])|\(sorted[1])|\(itemPart)"
    }

    // MARK: - Purity Calculation

    private func calculatePurityScore(
        parentA: Animal,
        parentB: Animal,
        resultSpeciesId: String
    ) -> Double {
        let speciesA = SpeciesRegistry.shared.species(byId: parentA.speciesId)
        let speciesB = SpeciesRegistry.shared.species(byId: parentB.speciesId)
        let resultSpecies = SpeciesRegistry.shared.species(byId: resultSpeciesId)

        let avgPurity = (parentA.purityScore + parentB.purityScore) / 2.0

        // Check if same family
        let familyA = speciesA?.family
        let familyB = speciesB?.family
        let familyResult = resultSpecies?.family

        if familyA == familyB && familyA == familyResult {
            // Same family: maintain purity
            return avgPurity * 1.0
        } else {
            // Cross family: reduce purity
            return avgPurity * 0.7
        }
    }

    // MARK: - Helpers

    /// Get all possible outcomes for display (probability preview) — raw, without modifiers
    func getPossibleOutcomes(
        parentAId: String,
        parentBId: String,
        item: Item?
    ) -> [(speciesId: String, probability: Double, grade: AnimalGrade)] {
        let outcomes = getOutcomeTable(parentAId: parentAId, parentBId: parentBId, item: item)
        return outcomes.map { outcome in
            (
                speciesId: outcome.speciesId,
                probability: outcome.probability,
                grade: AnimalGrade(rawValue: outcome.grade) ?? .common
            )
        }
    }

    /// Get outcomes adjusted with current modifiers for accurate probability preview
    func getAdjustedOutcomes(
        parentA: Animal,
        parentB: Animal,
        item: Item?
    ) -> [(speciesId: String, probability: Double, grade: AnimalGrade)] {
        let outcomes = getOutcomeTable(parentAId: parentA.speciesId, parentBId: parentB.speciesId, item: item)

        // Calculate modifiers (same logic as breed())
        var modifiers = GradeModifiers()
        let levelSum = parentA.level + parentB.level
        if levelSum >= 20 {
            modifiers.levelBonus = 0.05
        }
        let avgPurity = (parentA.purityScore + parentB.purityScore) / 2.0
        if GeneticPurity.from(score: avgPurity) == .purebred {
            modifiers.purityBonus = 0.12
        }
        let avgGen = Double(parentA.generation + parentB.generation) / 2.0
        if avgGen > 1 {
            modifiers.generationBonus = (avgGen - 1) * 0.03
        }
        let comboKey = Self.pityKey(parentA.speciesId, parentB.speciesId, item?.id)
        modifiers.pityBonus = applyPityModifier(comboKey: comboKey)

        // Apply modifiers to outcomes (boost Rare+)
        var adjusted = outcomes.map { outcome -> (speciesId: String, prob: Double, grade: AnimalGrade) in
            let grade = AnimalGrade(rawValue: outcome.grade) ?? .common
            var prob = outcome.probability
            if grade >= .rare {
                prob += modifiers.totalRarePlusBonus * outcome.probability
            }
            return (outcome.speciesId, max(0, prob), grade)
        }

        // Normalize
        let totalProb = adjusted.reduce(0.0) { $0 + $1.prob }
        if totalProb > 0 {
            adjusted = adjusted.map { ($0.speciesId, $0.prob / totalProb, $0.grade) }
        }

        return adjusted.map { (speciesId: $0.speciesId, probability: $0.prob, grade: $0.grade) }
    }
}
