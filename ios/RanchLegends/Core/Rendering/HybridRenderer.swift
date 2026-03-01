import CoreGraphics
import Foundation
import os
import UIKit

private let logger = Logger(subsystem: "com.ranchlegends", category: "HybridRenderer")

// MARK: - Cache Wrapper (reused pattern from PixelArtRenderer)

private final class CachedHybridImage {
    let cgImage: CGImage
    init(_ cgImage: CGImage) { self.cgImage = cgImage }
}

// MARK: - Hybrid Renderer

/// Composites a hybrid sprite by combining body-part slots from two parent species.
/// Uses the same 16×16 indexed-color pipeline as PixelArtRenderer.
final class HybridRenderer {
    static let shared = HybridRenderer()

    private let cache = NSCache<NSString, CachedHybridImage>()

    private init() {
        cache.countLimit = 256
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(clearCache),
            name: UIApplication.didReceiveMemoryWarningNotification,
            object: nil
        )
    }

    @objc private func clearCache() {
        cache.removeAllObjects()
        logger.debug("Hybrid sprite cache cleared (memory warning)")
    }

    // MARK: - Z-order

    /// Render order: body(bottom) → limbs → tail → head → face → crest(top).
    private static let slotZOrder: [PartSlot] = [.body, .limbs, .tail, .head, .face, .crest]

    // MARK: - Public API

    func cgImage(
        hybridDef: HybridSpriteDef,
        animationState: AnimationState,
        frameIndex: Int,
        spotPatternIndex: Int = 0
    ) -> CGImage? {
        let key = cacheKey(
            hybridId: hybridDef.hybridId,
            state: animationState,
            frame: frameIndex,
            spotPatternIndex: spotPatternIndex
        ) as NSString

        if let hit = cache.object(forKey: key) {
            return hit.cgImage
        }

        guard let image = render(
            hybridDef: hybridDef,
            animationState: animationState,
            frameIndex: frameIndex,
            spotPatternIndex: spotPatternIndex
        ) else { return nil }

        cache.setObject(CachedHybridImage(image), forKey: key)
        return image
    }

    func frameCount(
        hybridDef: HybridSpriteDef,
        animationState: AnimationState
    ) -> Int {
        let registry = SpriteRegistry.shared
        guard let parentA = registry.sprite(for: hybridDef.parentASpeciesId),
              let parentB = registry.sprite(for: hybridDef.parentBSpeciesId) else {
            return 1
        }
        let countA = parentA.animation(for: animationState)?.frames.count ?? 1
        let countB = parentB.animation(for: animationState)?.frames.count ?? 1
        return min(countA, countB)
    }

    // MARK: - Rendering Pipeline

    private func render(
        hybridDef: HybridSpriteDef,
        animationState: AnimationState,
        frameIndex: Int,
        spotPatternIndex: Int
    ) -> CGImage? {
        let registry = SpriteRegistry.shared
        guard let parentA = registry.sprite(for: hybridDef.parentASpeciesId),
              let parentB = registry.sprite(for: hybridDef.parentBSpeciesId) else {
            logger.error("Parent sprite not found: A=\(hybridDef.parentASpeciesId), B=\(hybridDef.parentBSpeciesId)")
            return nil
        }

        let width = 16
        let height = 16
        let pixelCount = width * height

        // Step 1: Collect pixels per slot from the assigned parent.
        var compositeBuffer = [Int](repeating: 0, count: pixelCount)
        var slotOwner = [PartSlot?](repeating: nil, count: pixelCount)

        for slot in Self.slotZOrder {
            let slotName = slot.rawValue
            let source = hybridDef.partAssignment[slotName] ?? .parentA
            let parentDef = (source == .parentA) ? parentA : parentB

            let slotPixels = resolvePartFrame(
                parentDef: parentDef,
                slot: slotName,
                animationState: animationState,
                frameIndex: frameIndex
            )

            guard let pixels = slotPixels else { continue }

            // Step 2: Z-order composite — higher slots overwrite lower.
            for i in 0..<min(pixelCount, pixels.count) {
                if pixels[i] != 0 {
                    compositeBuffer[i] = pixels[i]
                    slotOwner[i] = slot
                }
            }
        }

        // Step 3: Convert palette indices to RGBA using slot-based palette assignment.
        let variant = ColorVariant(rawValue: hybridDef.colorVariant) ?? .normal
        var rgba = [UInt8](repeating: 0, count: pixelCount * 4)

        for i in 0..<pixelCount {
            let paletteIndex = compositeBuffer[i]
            if paletteIndex == 0 { continue }

            guard let ownerSlot = slotOwner[i] else { continue }
            let slotName = ownerSlot.rawValue

            let palette = resolveSlotPalette(
                hybridDef: hybridDef,
                slotName: slotName,
                variant: variant,
                parentA: parentA,
                parentB: parentB
            )
            guard let pal = palette else { continue }

            let colorIdx = paletteIndex - 1
            guard colorIdx >= 0, colorIdx < pal.count else { continue }
            let c = pal[colorIdx]
            guard c.count >= 4 else { continue }

            let base = i * 4
            rgba[base + 0] = c[0]
            rgba[base + 1] = c[1]
            rgba[base + 2] = c[2]
            rgba[base + 3] = c[3]
        }

        // If no non-transparent pixels were composed, treat as render failure so caller can fallback.
        if !compositeBuffer.contains(where: { $0 != 0 }) {
            logger.error("Hybrid composite is empty for \(hybridDef.hybridId); falling back to leaf sprite")
            return nil
        }

        // Step 4: Spotted overlay (reuse SpotPattern logic from PixelArtRenderer).
        if variant == .spotted {
            let spotMask = SpotPattern.from(index: spotPatternIndex).mask
            // Use parentA's spotted palette secondary color for spots.
            let spotPalette = parentA.palette(for: .spotted) ?? parentA.palette(for: .normal)
            if let sPal = spotPalette, sPal.colors.count > 1 {
                let spotColor = sPal.colors[1]
                if spotColor.count >= 4 {
                    for i in 0..<min(pixelCount, spotMask.count) {
                        let base = i * 4
                        guard spotMask[i] == 1, rgba[base + 3] > 0 else { continue }
                        rgba[base + 0] = spotColor[0]
                        rgba[base + 1] = spotColor[1]
                        rgba[base + 2] = spotColor[2]
                        rgba[base + 3] = spotColor[3]
                    }
                }
            }
        }

        // Step 5: Generate CGImage.
        return makeCGImage(rgba: &rgba, width: width, height: height)
    }

    // MARK: - Part Frame Resolution

    /// Priority: partAnimations[state][slot] → parts[slot] → animations[state].frames (full frame fallback)
    private func resolvePartFrame(
        parentDef: SpeciesSpriteDef,
        slot: String,
        animationState: AnimationState,
        frameIndex: Int
    ) -> [Int]? {
        let stateName = animationState.rawValue

        // 1. Try partAnimations for this state and slot.
        if let partAnim = parentDef.partAnimations?[stateName],
           let slotFrames = partAnim.partFrames[slot],
           !slotFrames.isEmpty {
            let safeFrame = frameIndex % slotFrames.count
            return slotFrames[safeFrame]
        }

        // 2. Fall back to static parts for this slot.
        if let partData = parentDef.parts?[slot] {
            return partData.pixels
        }

        // 3. Full-frame fallback when slot parts are missing.
        if let anim = parentDef.animation(for: animationState), !anim.frames.isEmpty {
            let safeFrame = frameIndex % anim.frames.count
            return anim.frames[safeFrame].map(Int.init)
        }

        // 4. Final fallback to idle full-frame.
        if let idle = parentDef.animation(for: .idle), !idle.frames.isEmpty {
            let safeFrame = frameIndex % idle.frames.count
            return idle.frames[safeFrame].map(Int.init)
        }

        return nil
    }

    // MARK: - Palette Resolution

    /// Resolves RGBA colors for a given slot based on the hybrid's palette assignment.
    private func resolveSlotPalette(
        hybridDef: HybridSpriteDef,
        slotName: String,
        variant: ColorVariant,
        parentA: SpeciesSpriteDef,
        parentB: SpeciesSpriteDef
    ) -> [[UInt8]]? {
        let basePaletteVariant: ColorVariant = (variant == .spotted) ? .normal : variant
        let spec = hybridDef.paletteAssignment[slotName]
        let source = spec?.source ?? .parentA
        let blendRatio = spec?.blendRatio

        let sourceDef = (source == .parentA) ? parentA : parentB
        let otherDef = (source == .parentA) ? parentB : parentA

        guard let sourcePalette = sourceDef.palette(for: basePaletteVariant)
                ?? sourceDef.palette(for: .normal) else {
            return nil
        }

        // No blend — return source palette directly.
        guard let ratio = blendRatio, ratio > 0 else {
            return sourcePalette.colors
        }

        // Blend mode: interpolate each channel between source and other palette.
        guard let otherPalette = otherDef.palette(for: basePaletteVariant)
                ?? otherDef.palette(for: .normal) else {
            return sourcePalette.colors
        }

        let colorCount = min(sourcePalette.colors.count, otherPalette.colors.count)
        var blended = [[UInt8]]()
        for ci in 0..<colorCount {
            let sc = sourcePalette.colors[ci]
            let oc = otherPalette.colors[ci]
            guard sc.count >= 4, oc.count >= 4 else {
                blended.append(sc)
                continue
            }
            let r = Float(ratio)
            blended.append([
                UInt8(clamping: Int(Float(sc[0]) * (1 - r) + Float(oc[0]) * r)),
                UInt8(clamping: Int(Float(sc[1]) * (1 - r) + Float(oc[1]) * r)),
                UInt8(clamping: Int(Float(sc[2]) * (1 - r) + Float(oc[2]) * r)),
                UInt8(clamping: Int(Float(sc[3]) * (1 - r) + Float(oc[3]) * r))
            ])
        }
        return blended
    }

    // MARK: - CGImage Generation

    private func makeCGImage(rgba: inout [UInt8], width: Int, height: Int) -> CGImage? {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)

        guard let ctx = CGContext(
            data: &rgba,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo.rawValue
        ) else {
            logger.error("Failed to create CGContext for hybrid (\(width)x\(height))")
            return nil
        }

        return ctx.makeImage()
    }

    // MARK: - Cache Key

    private func cacheKey(
        hybridId: String,
        state: AnimationState,
        frame: Int,
        spotPatternIndex: Int
    ) -> String {
        "hybrid|\(hybridId)|\(state.rawValue)|\(frame)|\(spotPatternIndex)"
    }
}
