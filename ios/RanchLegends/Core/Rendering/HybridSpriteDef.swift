import Foundation

// MARK: - Parent Source

public enum ParentSource: String, Codable {
    case parentA, parentB
}

// MARK: - Palette Spec

public struct PaletteSpec: Codable {
    public let source: ParentSource
    public let blendRatio: Float?

    public init(source: ParentSource, blendRatio: Float? = nil) {
        self.source = source
        self.blendRatio = blendRatio
    }
}

// MARK: - Hybrid Sprite Definition

/// Runtime-generated definition describing how to composite a hybrid animal's sprite
/// from two parent species' part slots. Serialized to CoreData — never stored as JSON file.
public struct HybridSpriteDef: Codable, Hashable {
    public let hybridId: String
    public let parentASpeciesId: String
    public let parentBSpeciesId: String
    /// Slot name → which parent provides the pixels for that slot.
    public let partAssignment: [String: ParentSource]
    /// Slot name → palette selection/blend spec.
    public let paletteAssignment: [String: PaletteSpec]
    /// ColorVariant rawValue for the hybrid.
    public let colorVariant: String

    public init(
        hybridId: String,
        parentASpeciesId: String,
        parentBSpeciesId: String,
        partAssignment: [String: ParentSource],
        paletteAssignment: [String: PaletteSpec],
        colorVariant: String
    ) {
        self.hybridId = hybridId
        self.parentASpeciesId = parentASpeciesId
        self.parentBSpeciesId = parentBSpeciesId
        self.partAssignment = partAssignment
        self.paletteAssignment = paletteAssignment
        self.colorVariant = colorVariant
    }

    // MARK: - Hashable

    public func hash(into hasher: inout Hasher) {
        hasher.combine(hybridId)
    }

    public static func == (lhs: HybridSpriteDef, rhs: HybridSpriteDef) -> Bool {
        lhs.hybridId == rhs.hybridId
    }
}
