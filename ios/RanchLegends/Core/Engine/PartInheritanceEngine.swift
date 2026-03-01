import Foundation

/// Determines which parent's body-part slots are inherited by a hybrid offspring.
/// All decisions are deterministic — seeded by (animalId + slotName) hash.
@MainActor
final class PartInheritanceEngine {
    static let shared = PartInheritanceEngine()

    private init() {}

    // MARK: - Public API

    /// Generate a HybridSpriteDef for a cross-species breeding result.
    func generateHybridDef(
        parentA: Animal,
        parentB: Animal,
        animalId: UUID
    ) -> HybridSpriteDef {
        let familyA = SpeciesRegistry.shared.species(byId: parentA.speciesId)?.family
        let familyB = SpeciesRegistry.shared.species(byId: parentB.speciesId)?.family
        let sameFamily = familyA == familyB

        var partAssignment: [String: ParentSource] = [:]
        var paletteAssignment: [String: PaletteSpec] = [:]

        for slot in PartSlot.allCases {
            let slotName = slot.rawValue

            // Step 1: Calculate base dominance weight for parentA.
            var domWeightA = baseDominanceWeight(
                slot: slot,
                gradeA: parentA.grade,
                gradeB: parentB.grade,
                sameFamily: sameFamily
            )

            // Step 2: Grade bonus for body/head.
            if (slot == .body || slot == .head) && parentA.grade > parentB.grade {
                domWeightA += 0.20
            }

            // Step 3: Crest bonus.
            if slot == .crest && parentA.grade >= .epic {
                domWeightA += 0.15
            }

            // Step 4: Normalize to probability.
            let pA = max(0, min(1, domWeightA))

            // Step 5: Deterministic random based on seed.
            let seed = deterministicSeed(animalId: animalId, slotName: slotName)
            let source: ParentSource = seed < pA ? .parentA : .parentB

            partAssignment[slotName] = source

            // Step 6: Determine palette for this slot.
            paletteAssignment[slotName] = resolvePaletteSpec(
                source: source,
                parentA: parentA,
                parentB: parentB
            )
        }

        // Determine the hybrid's color variant (use the dominant parent's variant).
        let colorVariant = resolveColorVariant(parentA: parentA, parentB: parentB)

        let hybridId = "H_\(parentA.speciesId)_\(parentB.speciesId)_\(animalId.uuidString.prefix(8))"

        return HybridSpriteDef(
            hybridId: hybridId,
            parentASpeciesId: parentA.speciesId,
            parentBSpeciesId: parentB.speciesId,
            partAssignment: partAssignment,
            paletteAssignment: paletteAssignment,
            colorVariant: colorVariant.rawValue
        )
    }

    // MARK: - Slot Dominance Weights

    /// Base dominance weight for parentA per slot.
    private func baseDominanceWeight(
        slot: PartSlot,
        gradeA: AnimalGrade,
        gradeB: AnimalGrade,
        sameFamily: Bool
    ) -> Double {
        switch slot {
        case .body, .head:
            // Higher grade parent dominates.
            if gradeA > gradeB { return 0.65 }
            if gradeA < gradeB { return 0.35 }
            return 0.5

        case .limbs:
            // Same family → grade-based; different family → 50/50.
            if sameFamily {
                if gradeA > gradeB { return 0.6 }
                if gradeA < gradeB { return 0.4 }
            }
            return 0.5

        case .tail, .face:
            // Always 50/50.
            return 0.5

        case .crest:
            // Rarer (higher grade) parent dominates.
            if gradeA > gradeB { return 0.6 }
            if gradeA < gradeB { return 0.4 }
            return 0.5
        }
    }

    // MARK: - Deterministic Seed

    /// Returns a deterministic value in [0, 1) based on animalId + slotName.
    private func deterministicSeed(animalId: UUID, slotName: String) -> Double {
        let combined = "\(animalId.uuidString)|\(slotName)"
        let hash = stableHash64(combined)
        return Double(hash % 10_000) / 10_000.0
    }

    private func stableHash64(_ text: String) -> UInt64 {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return hash
    }

    // MARK: - Palette Resolution

    /// Determine palette spec for a slot based on purity and variant.
    private func resolvePaletteSpec(
        source: ParentSource,
        parentA: Animal,
        parentB: Animal
    ) -> PaletteSpec {
        let sourceParent = (source == .parentA) ? parentA : parentB
        let otherParent = (source == .parentA) ? parentB : parentA
        let avgPurity = (parentA.purityScore + parentB.purityScore) / 2.0

        // Dominant mode: high purity or same variant.
        if avgPurity >= 0.8 || sourceParent.colorVariant == otherParent.colorVariant {
            return PaletteSpec(source: source)
        }

        // Split mode: different variants, source parent has special variant.
        if sourceParent.colorVariant != .normal {
            return PaletteSpec(source: source)
        }

        // Blend mode: source is normal, other has special variant.
        if otherParent.colorVariant != .normal {
            let ratio = Float(0.35 * (1.0 - avgPurity))
            return PaletteSpec(source: source, blendRatio: ratio)
        }

        // Both normal.
        return PaletteSpec(source: source)
    }

    // MARK: - Color Variant

    /// Resolve the hybrid's display color variant.
    private func resolveColorVariant(parentA: Animal, parentB: Animal) -> ColorVariant {
        // If both have the same variant, use that.
        if parentA.colorVariant == parentB.colorVariant {
            return parentA.colorVariant
        }
        // Prefer the rarer (non-normal) variant.
        if parentA.colorVariant != .normal && parentB.colorVariant == .normal {
            return parentA.colorVariant
        }
        if parentB.colorVariant != .normal && parentA.colorVariant == .normal {
            return parentB.colorVariant
        }
        // Both non-normal but different — use the higher-grade parent's variant.
        if parentA.grade >= parentB.grade {
            return parentA.colorVariant
        }
        return parentB.colorVariant
    }
}
