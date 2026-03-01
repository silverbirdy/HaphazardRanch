import Foundation

final class AncestorNode: Codable {
    let animalId: UUID
    let speciesId: String
    let generation: Int
    let colorVariant: ColorVariant
    let grade: AnimalGrade
    let parentANode: AncestorNode?
    let parentBNode: AncestorNode?

    init(
        animalId: UUID,
        speciesId: String,
        generation: Int,
        colorVariant: ColorVariant,
        grade: AnimalGrade,
        parentANode: AncestorNode? = nil,
        parentBNode: AncestorNode? = nil
    ) {
        self.animalId = animalId
        self.speciesId = speciesId
        self.generation = generation
        self.colorVariant = colorVariant
        self.grade = grade
        self.parentANode = parentANode
        self.parentBNode = parentBNode
    }

    /// Depth of this node in the tree (0 = leaf)
    var depth: Int {
        if parentANode == nil && parentBNode == nil { return 0 }
        let aDepth = parentANode?.depth ?? 0
        let bDepth = parentBNode?.depth ?? 0
        return max(aDepth, bDepth) + 1
    }
}

struct GeneticRecord: Codable {
    let animalId: UUID
    let ancestorTree: AncestorNode?
    let inheritedTraits: [String]
    let totalUniqueAncestors: Int
    let dominantFamily: AnimalFamily?

    /// Lineage bonus = 1.0 + (unique_ancestor_count * 0.02), max +40%
    var lineageBonus: Double {
        let bonus = Double(min(totalUniqueAncestors, 20)) * 0.02
        return 1.0 + bonus
    }

    /// Whether this animal qualifies as "Champion Lineage"
    var isChampionLineage: Bool {
        totalUniqueAncestors >= 10
    }
}
