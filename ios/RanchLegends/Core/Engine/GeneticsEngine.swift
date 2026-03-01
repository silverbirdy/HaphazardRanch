import Foundation

@MainActor
final class GeneticsEngine {
    static let shared = GeneticsEngine()

    private let maxLineageDepth = 6

    private init() {}

    // MARK: - Inheritance Calculation

    /// Build the genetic record for a newly bred animal
    func calculateInheritance(
        parentA: Animal,
        parentB: Animal,
        result: Animal
    ) -> GeneticRecord {
        // Build ancestor tree (limited to maxLineageDepth)
        let parentANode = buildAncestorNode(from: parentA, depth: 0)
        let parentBNode = buildAncestorNode(from: parentB, depth: 0)

        let rootNode = AncestorNode(
            animalId: result.id,
            speciesId: result.speciesId,
            generation: result.generation,
            colorVariant: result.colorVariant,
            grade: result.grade,
            parentANode: parentANode,
            parentBNode: parentBNode
        )

        // Collect unique ancestors
        var uniqueAncestorIds = Set<UUID>()
        collectUniqueAncestors(node: rootNode, into: &uniqueAncestorIds)
        uniqueAncestorIds.remove(result.id) // Don't count self

        // Determine inherited traits
        var traits: [String] = []
        if result.colorVariant != .normal {
            traits.append("Color: \(result.colorVariant.rawValue)")
        }
        if parentA.colorVariant == result.colorVariant && result.colorVariant != .normal {
            traits.append("Inherited color from Parent A")
        }
        if parentB.colorVariant == result.colorVariant && result.colorVariant != .normal {
            traits.append("Inherited color from Parent B")
        }
        if result.generation >= 3 {
            traits.append("Generation \(result.generation) lineage")
        }
        if result.geneticPurity == .purebred {
            traits.append("Purebred lineage")
        } else if result.geneticPurity == .deepHybrid {
            traits.append("Deep hybrid genes")
        }

        // Determine dominant family
        let dominantFamily = determineDominantFamily(node: rootNode)

        return GeneticRecord(
            animalId: result.id,
            ancestorTree: rootNode,
            inheritedTraits: traits,
            totalUniqueAncestors: uniqueAncestorIds.count,
            dominantFamily: dominantFamily
        )
    }

    // MARK: - Purity Score

    func calculatePurityScore(animal: Animal) -> GeneticPurity {
        GeneticPurity.from(score: animal.purityScore)
    }

    /// Calculate purity score for a new offspring
    func calculateOffspringPurity(
        parentA: Animal,
        parentB: Animal,
        isMutation: Bool = false
    ) -> Double {
        if isMutation {
            return 0.9
        }

        let speciesA = SpeciesRegistry.shared.species(byId: parentA.speciesId)
        let speciesB = SpeciesRegistry.shared.species(byId: parentB.speciesId)

        let avgPurity = (parentA.purityScore + parentB.purityScore) / 2.0

        if speciesA?.family == speciesB?.family {
            return avgPurity // Same family: maintain
        } else {
            return avgPurity * 0.7 // Cross family: reduce
        }
    }

    // MARK: - Lineage Depth

    func getLineageDepth(animal: Animal) -> Int {
        min(animal.generation, maxLineageDepth)
    }

    // MARK: - Variant Inheritance Probability

    /// Calculate the probability that offspring inherit a color variant from parents
    func calculateVariantInheritanceProbability(
        parentA: Animal,
        parentB: Animal
    ) -> [ColorVariant: Double] {
        var probs: [ColorVariant: Double] = [:]
        for variant in ColorVariant.allCases {
            probs[variant] = variant.baseProbability
        }

        let variantA = parentA.colorVariant
        let variantB = parentB.colorVariant

        if variantA != .normal && variantB != .normal {
            if variantA == variantB {
                // Both same non-normal: +30%
                probs[variantA] = (probs[variantA] ?? 0) + 0.30
            } else {
                // Different non-normal: +10% each
                probs[variantA] = (probs[variantA] ?? 0) + 0.10
                probs[variantB] = (probs[variantB] ?? 0) + 0.10
            }
        } else if variantA != .normal {
            probs[variantA] = (probs[variantA] ?? 0) + 0.15
        } else if variantB != .normal {
            probs[variantB] = (probs[variantB] ?? 0) + 0.15
        }

        // Normalize
        let total = probs.values.reduce(0, +)
        if total > 0 {
            for key in probs.keys {
                probs[key] = (probs[key] ?? 0) / total
            }
        }

        return probs
    }

    // MARK: - Lineage Bonus

    /// Calculate lineage value bonus based on unique ancestor count
    func calculateLineageBonus(animal: Animal) -> Double {
        let ancestors = min(animal.lineageDepth, 20)
        return 1.0 + (Double(ancestors) * 0.02) // max +40%
    }

    // MARK: - Alternate Legendary Path

    /// Check if parents qualify for no-Starstone legendary breeding
    func qualifiesForAlternateLegendary(parentA: Animal, parentB: Animal) -> Bool {
        parentA.grade >= .epic && parentB.grade >= .epic &&
        parentA.generation >= 3 && parentB.generation >= 3
    }

    /// Calculate legendary probability without Starstone
    func alternateLegendaryProbability(parentA: Animal, parentB: Animal) -> Double {
        guard qualifiesForAlternateLegendary(parentA: parentA, parentB: parentB) else {
            return 0
        }
        let avgGen = Double(parentA.generation + parentB.generation) / 2.0
        return 0.03 + (avgGen - 3) * 0.02 // 3% base + 2% per gen above 3
    }

    /// Calculate Starstone + generation stacking bonus
    func starstoneGenerationBonus(parentA: Animal, parentB: Animal, baseLegendaryChance: Double) -> Double {
        let avgGen = Double(parentA.generation + parentB.generation) / 2.0
        return baseLegendaryChance + (avgGen - 1) * 0.01
    }

    // MARK: - Private Helpers

    private func buildAncestorNode(from animal: Animal, depth: Int) -> AncestorNode? {
        guard depth < maxLineageDepth else { return nil }

        return AncestorNode(
            animalId: animal.id,
            speciesId: animal.speciesId,
            generation: animal.generation,
            colorVariant: animal.colorVariant,
            grade: animal.grade
            // We don't recursively load parents here to avoid DB lookups;
            // in a full implementation this would query the repository
        )
    }

    private func collectUniqueAncestors(node: AncestorNode?, into set: inout Set<UUID>) {
        guard let node = node else { return }
        set.insert(node.animalId)
        collectUniqueAncestors(node: node.parentANode, into: &set)
        collectUniqueAncestors(node: node.parentBNode, into: &set)
    }

    private func determineDominantFamily(node: AncestorNode?) -> AnimalFamily? {
        guard let node = node else { return nil }
        let species = SpeciesRegistry.shared.species(byId: node.speciesId)
        return species?.family
    }
}
