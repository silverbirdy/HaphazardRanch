import SwiftUI

// MARK: - PixelSpriteView

/// Renders a species as a pixel-art sprite using indexed-color CGImage frames.
/// Falls back to an empty clear view if sprite data isn't loaded yet.
///
/// Variant effects:
/// - `.spotted` — normal-palette base with a static spot bitmask overlay (pattern varies per animal ID)
/// - `.shiny`   — shiny palette with a 60°/2s hue rotation cycle producing a rainbow shimmer
struct PixelSpriteView: View {

    // MARK: - Properties

    private let speciesId: String
    private let variant: ColorVariant
    private let animationState: AnimationState
    private let frameSize: CGFloat
    private let discovered: Bool

    /// 0, 1, or 2 — selects which of the three spot bitmask patterns to overlay on Spotted animals.
    /// Derived from animal.id (unique per animal) or speciesId (bestiary/shop cells).
    private let spotPatternIndex: Int

    /// If set, renders using HybridRenderer (parts-based composite) instead of PixelArtRenderer.
    private let hybridSpriteDef: HybridSpriteDef?

    @State private var frameIndex: Int = 0
    @State private var shinyHue: Double = 0

    // MARK: - Initializers

    /// Animal-based initializer — use when you have a full Animal instance.
    init(animal: Animal, animationState: AnimationState = .idle, frameSize: CGFloat = 64) {
        self.speciesId = animal.speciesId
        self.variant = animal.colorVariant
        self.animationState = animationState
        self.frameSize = frameSize
        self.discovered = true
        self.spotPatternIndex = Self.stableIndex(seed: animal.id.uuidString, modulo: 3)
        self.hybridSpriteDef = animal.hybridSpriteDef
    }

    /// Species-only initializer — use for bestiary / shop cells where no Animal is needed.
    init(
        speciesId: String,
        variant: ColorVariant = .normal,
        animationState: AnimationState = .idle,
        frameSize: CGFloat = 64,
        discovered: Bool = true
    ) {
        self.speciesId = speciesId
        self.variant = variant
        self.animationState = animationState
        self.frameSize = frameSize
        self.discovered = discovered
        self.spotPatternIndex = Self.stableIndex(seed: speciesId, modulo: 3)
        self.hybridSpriteDef = nil
    }

    // MARK: - Body

    var body: some View {
        Group {
            if let cgImage = resolveImage() {
                Image(decorative: cgImage, scale: 1.0)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: frameSize, height: frameSize)
                    .hueRotation(variant == .shiny ? .degrees(shinyHue) : .zero)
                    .colorMultiply(silhouetteTint)
            } else {
                Color.clear.frame(width: frameSize, height: frameSize)
            }
        }
        .task(id: "\(speciesId)-\(animationState.rawValue)") {
            await runAnimation()
        }
        .task(id: "shiny-\(speciesId)-\(variant.rawValue)") {
            guard variant == .shiny else { return }
            await runShinyAnimation()
        }
        .accessibilityLabel(accessibilityDescription)
        .accessibilityHidden(!discovered)
    }

    // MARK: - Image Resolution

    /// Returns a CGImage from either HybridRenderer (parts-based) or PixelArtRenderer (standard).
    private func resolveImage() -> CGImage? {
        // Hybrid path: use explicit hybrid def first, then H_* speciesId fallback.
        if let hybridDef = resolvedHybridSpriteDef {
            if let image = HybridRenderer.shared.cgImage(
                hybridDef: hybridDef,
                animationState: animationState,
                frameIndex: frameIndex,
                spotPatternIndex: spotPatternIndex
            ) {
                return image
            }
        }

        // Standard path: use PixelArtRenderer.
        if let def = SpriteRegistry.shared.sprite(for: speciesId) {
            return PixelArtRenderer.shared.cgImage(
                def: def,
                variant: effectiveVariant,
                animationState: animationState,
                frameIndex: frameIndex,
                spotPatternIndex: spotPatternIndex
            )
        }

        // Final fallback: if hybrid composition fails, render first available leaf species sprite.
        if let fallbackId = fallbackLeafSpeciesId(for: speciesId),
           let def = SpriteRegistry.shared.sprite(for: fallbackId) {
            return PixelArtRenderer.shared.cgImage(
                def: def,
                variant: effectiveVariant,
                animationState: animationState,
                frameIndex: frameIndex,
                spotPatternIndex: spotPatternIndex
            )
        }

        return nil
    }

    private func fallbackLeafSpeciesId(for id: String) -> String? {
        let leaves = flattenedLeafSpecies(from: id, depth: 0)
        return leaves.first { SpriteRegistry.shared.sprite(for: $0) != nil }
    }

    private func flattenedLeafSpecies(from id: String, depth: Int) -> [String] {
        guard depth < 6 else { return [] }
        guard let components = parseHybridComponents(id) else { return [id] }
        if components.isEmpty { return [id] }
        return components.flatMap { flattenedLeafSpecies(from: $0, depth: depth + 1) }
    }

    private func parseHybridComponents(_ id: String) -> [String]? {
        guard id.hasPrefix("H_") else { return nil }
        let parts = String(id.dropFirst(2)).split(separator: "_").map(String.init)
        guard parts.count >= 2 else { return nil }

        // Prefer canonical species-like tokens first (e.g., B01) for backward compatibility.
        let canonical = parts.filter { $0.range(of: #"^[A-Z]\d+$"#, options: .regularExpression) != nil }
        if canonical.count >= 2 {
            return Array(canonical.prefix(2))
        }
        return parts
    }

    private var resolvedHybridSpriteDef: HybridSpriteDef? {
        guard let components = parseHybridComponents(speciesId), components.count >= 2 else { return nil }

        let parentA = components[0]
        let parentB = components[1]

        if let hybridSpriteDef,
           hybridSpriteDef.hybridId == speciesId,
           Set([hybridSpriteDef.parentASpeciesId, hybridSpriteDef.parentBSpeciesId]) == Set([parentA, parentB]) {
            return hybridSpriteDef
        }

        let partAssignment = Dictionary(
            uniqueKeysWithValues: PartSlot.allCases.map { slot in
                let useParentA = Self.stableIndex(seed: "\(speciesId)|\(slot.rawValue)", modulo: 2) == 0
                return (slot.rawValue, useParentA ? ParentSource.parentA : ParentSource.parentB)
            }
        )
        let paletteAssignment = Dictionary(
            uniqueKeysWithValues: PartSlot.allCases.map { slot in
                let source = partAssignment[slot.rawValue] ?? .parentA
                return (slot.rawValue, PaletteSpec(source: source))
            }
        )

        return HybridSpriteDef(
            hybridId: speciesId,
            parentASpeciesId: parentA,
            parentBSpeciesId: parentB,
            partAssignment: partAssignment,
            paletteAssignment: paletteAssignment,
            colorVariant: effectiveVariant.rawValue
        )
    }

    private var silhouetteTint: Color {
        discovered ? .white : Color(red: 0.22, green: 0.22, blue: 0.28)
    }

    private var accessibilityDescription: String {
        guard discovered else { return "Undiscovered species" }
        let name = SpriteRegistry.shared.sprite(for: speciesId)?.name ?? speciesId
        return variant == .normal ? name : "\(name) (\(variant.rawValue))"
    }

    // MARK: - Computed

    private var effectiveVariant: ColorVariant {
        discovered ? variant : .normal
    }

    private static func stableIndex(seed: String, modulo: Int) -> Int {
        guard modulo > 0 else { return 0 }
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in seed.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return Int(hash % UInt64(modulo))
    }

    // MARK: - Animation

    private func runAnimation() async {
        let frameCount: Int
        if let hybridDef = resolvedHybridSpriteDef {
            frameCount = HybridRenderer.shared.frameCount(
                hybridDef: hybridDef,
                animationState: animationState
            )
        } else if let def = SpriteRegistry.shared.sprite(for: speciesId),
                  let anim = def.animation(for: animationState) {
            frameCount = anim.frames.count
        } else {
            frameCount = 1
        }
        guard frameCount > 1 else { return }

        let fps: Double
        if let hybridDef = resolvedHybridSpriteDef,
           let parentA = SpriteRegistry.shared.sprite(for: hybridDef.parentASpeciesId),
           let anim = parentA.animation(for: animationState) {
            fps = anim.fps
        } else if let def = SpriteRegistry.shared.sprite(for: speciesId),
                  let anim = def.animation(for: animationState) {
            fps = anim.fps
        } else {
            fps = 4
        }

        let interval: UInt64 = UInt64(max(0.05, 1.0 / fps) * 1_000_000_000)

        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: interval)
            guard !Task.isCancelled else { break }
            frameIndex = (frameIndex + 1) % frameCount
        }
    }

    /// Cycles hue 60° every 2 seconds — full 360° rainbow every 12 seconds.
    private func runShinyAnimation() async {
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { break }
            shinyHue = (shinyHue + 60).truncatingRemainder(dividingBy: 360)
        }
    }
}
