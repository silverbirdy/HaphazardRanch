import Foundation

// MARK: - Palette

/// 5 RGBA colors mapping palette indices 1–5.
/// Index 0 is always transparent (alpha = 0).
struct PixelPalette: Decodable {
    /// Array of [R, G, B, A] tuples — 5 entries for indices 1–5.
    let colors: [[UInt8]]
}

// MARK: - Animation

struct SpriteAnimation: Decodable {
    let fps: Double
    /// Each element is a flat array of palette indices (length = width × height).
    /// 0 = transparent, 1–5 = palette color.
    let frames: [[UInt8]]
}

// MARK: - Part Slot

/// 6 functional body-part slots shared by all species.
/// Z-order: body(1) → limbs(2) → tail(3) → head(4) → face(5) → crest(6).
public enum PartSlot: String, CaseIterable, Codable {
    case body, limbs, tail, head, face, crest
}

// MARK: - Part Data

/// Pixel data for a single body-part slot (16×16 = 256 values).
/// 0 = transparent, 1–5 = palette index.
public struct PartData: Codable {
    public let pixels: [Int]
}

// MARK: - Part Animation

/// Per-slot animation frames for a given animation state.
public struct PartAnimation: Codable {
    public let fps: Int
    /// Slot name → array of frames. Each frame is a 256-element pixel array.
    public let partFrames: [String: [[Int]]]
}

// MARK: - Species Sprite Definition

struct SpeciesSpriteDef: Decodable {
    let speciesId: String
    let name: String
    let width: Int
    let height: Int

    /// Keyed by ColorVariant rawValue: "normal", "spotted", "melanistic", "albino", "golden", "shiny"
    let palettes: [String: PixelPalette]

    /// Keyed by AnimationState rawValue: "idle", "sleep", "happy", etc.
    let animations: [String: SpriteAnimation]

    /// Optional per-slot pixel data (static/canonical frame).
    /// Nil for species that haven't been split into parts yet.
    var parts: [String: PartData]?

    /// Optional per-slot animation frames keyed by animation state.
    /// Nil for species that haven't been split into parts yet.
    var partAnimations: [String: PartAnimation]?

    init(
        speciesId: String,
        name: String,
        width: Int,
        height: Int,
        palettes: [String: PixelPalette],
        animations: [String: SpriteAnimation],
        parts: [String: PartData]? = nil,
        partAnimations: [String: PartAnimation]? = nil
    ) {
        self.speciesId = speciesId
        self.name = name
        self.width = width
        self.height = height
        self.palettes = palettes
        self.animations = animations
        self.parts = parts
        self.partAnimations = partAnimations
    }

    private enum CodingKeys: String, CodingKey {
        case speciesId
        case id
        case name
        case width
        case frameWidth
        case height
        case frameHeight
        case palettes
        case animations
        case parts
        case partAnimations
    }

    private struct LegacyPaletteEntry: Decodable {
        let name: String
        let colors: [[UInt8]]
    }

    private struct LegacyAnimationEntry: Decodable {
        let name: String
        let fps: Double
        let frames: [[UInt8]]
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        // Support both schemas:
        // New: speciesId/width/height + dictionary palettes/animations
        // Legacy: id/frameWidth/frameHeight + array palettes/animations with `name` keys
        speciesId = try c.decodeIfPresent(String.self, forKey: .speciesId)
            ?? c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        width = try c.decodeIfPresent(Int.self, forKey: .width)
            ?? c.decode(Int.self, forKey: .frameWidth)
        height = try c.decodeIfPresent(Int.self, forKey: .height)
            ?? c.decode(Int.self, forKey: .frameHeight)

        if let dictPalettes = try? c.decode([String: PixelPalette].self, forKey: .palettes) {
            palettes = dictPalettes
        } else {
            let legacyPalettes = try c.decode([LegacyPaletteEntry].self, forKey: .palettes)
            palettes = Dictionary(uniqueKeysWithValues: legacyPalettes.map {
                ($0.name, PixelPalette(colors: $0.colors))
            })
        }

        if let dictAnimations = try? c.decode([String: SpriteAnimation].self, forKey: .animations) {
            animations = dictAnimations
        } else {
            let legacyAnimations = try c.decode([LegacyAnimationEntry].self, forKey: .animations)
            animations = Dictionary(uniqueKeysWithValues: legacyAnimations.map {
                ($0.name, SpriteAnimation(fps: $0.fps, frames: $0.frames))
            })
        }

        parts = try c.decodeIfPresent([String: PartData].self, forKey: .parts)
        partAnimations = try c.decodeIfPresent([String: PartAnimation].self, forKey: .partAnimations)
    }

    func palette(for variant: ColorVariant) -> PixelPalette? {
        palettes[variant.rawValue] ?? palettes["normal"]
    }

    func animation(for state: AnimationState) -> SpriteAnimation? {
        animations[state.rawValue] ?? animations["idle"]
    }
}
