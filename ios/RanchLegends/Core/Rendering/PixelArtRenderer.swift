import CoreGraphics
import Foundation
import os
import UIKit

private let logger = Logger(subsystem: "com.ranchlegends", category: "PixelArtRenderer")

// MARK: - Cache Wrapper

private final class CachedCGImage {
    let cgImage: CGImage
    init(_ cgImage: CGImage) { self.cgImage = cgImage }
}

// MARK: - Renderer

final class PixelArtRenderer {
    static let shared = PixelArtRenderer()

    /// NSCache<"speciesId|variant|state|frame", CachedCGImage>
    private let cache = NSCache<NSString, CachedCGImage>()

    private init() {
        cache.countLimit = 512
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(clearCache),
            name: UIApplication.didReceiveMemoryWarningNotification,
            object: nil
        )
    }

    @objc private func clearCache() {
        cache.removeAllObjects()
        logger.debug("Sprite cache cleared (memory warning)")
    }

    // MARK: - Public API

    func cgImage(
        def: SpeciesSpriteDef,
        variant: ColorVariant,
        animationState: AnimationState,
        frameIndex: Int,
        spotPatternIndex: Int = 0
    ) -> CGImage? {
        let key = cacheKey(
            speciesId: def.speciesId,
            variant: variant,
            state: animationState,
            frame: frameIndex,
            spotPatternIndex: spotPatternIndex
        ) as NSString

        if let hit = cache.object(forKey: key) {
            return hit.cgImage
        }

        guard let image = render(
            def: def,
            variant: variant,
            animationState: animationState,
            frameIndex: frameIndex,
            spotPatternIndex: spotPatternIndex
        ) else { return nil }

        cache.setObject(CachedCGImage(image), forKey: key)
        return image
    }

    func frameCount(def: SpeciesSpriteDef, animationState: AnimationState) -> Int {
        def.animation(for: animationState)?.frames.count ?? 1
    }

    // MARK: - Rendering

    private func render(
        def: SpeciesSpriteDef,
        variant: ColorVariant,
        animationState: AnimationState,
        frameIndex: Int,
        spotPatternIndex: Int
    ) -> CGImage? {
        guard let anim = def.animation(for: animationState) else { return nil }

        // Spotted variant renders the normal palette as its base, then overlays spot pixels.
        let basePaletteVariant: ColorVariant = (variant == .spotted) ? .normal : variant
        guard let palette = def.palette(for: basePaletteVariant) else { return nil }

        let frameCount = max(1, anim.frames.count)
        let safeFrame = frameIndex % frameCount
        let pixels = anim.frames[safeFrame]

        let width = def.width
        let height = def.height
        let pixelCount = width * height

        guard pixels.count >= pixelCount else {
            logger.error("Frame data too short for \(def.speciesId): got \(pixels.count), need \(pixelCount)")
            return nil
        }

        // Build RGBA buffer: 4 bytes per pixel (R, G, B, A)
        var rgba = [UInt8](repeating: 0, count: pixelCount * 4)

        for i in 0..<pixelCount {
            let paletteIndex = Int(pixels[i])
            if paletteIndex == 0 { continue }  // transparent — leave as 0

            let colorIdx = paletteIndex - 1  // palette is 0-indexed (pixel 1 → colors[0])
            guard colorIdx >= 0, colorIdx < palette.colors.count else { continue }
            let c = palette.colors[colorIdx]
            guard c.count >= 4 else { continue }

            let base = i * 4
            rgba[base + 0] = c[0]  // R
            rgba[base + 1] = c[1]  // G
            rgba[base + 2] = c[2]  // B
            rgba[base + 3] = c[3]  // A
        }

        // Spotted overlay: paint spot pixels using the spotted palette's secondary color.
        // Spots are only drawn on non-transparent base pixels so they conform to the silhouette.
        if variant == .spotted, let spottedPalette = def.palette(for: .spotted) {
            let spotColor = spottedPalette.colors.count > 1
                ? spottedPalette.colors[1]   // secondary/outline color
                : spottedPalette.colors[0]
            guard spotColor.count >= 4 else { return makeCGImage(rgba: &rgba, width: width, height: height) }
            let spotMask = SpotPattern.from(index: spotPatternIndex).mask
            for i in 0..<min(pixelCount, spotMask.count) {
                let base = i * 4
                guard spotMask[i] == 1, rgba[base + 3] > 0 else { continue }
                rgba[base + 0] = spotColor[0]
                rgba[base + 1] = spotColor[1]
                rgba[base + 2] = spotColor[2]
                rgba[base + 3] = spotColor[3]
            }
        }

        return makeCGImage(rgba: &rgba, width: width, height: height)
    }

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
            logger.error("Failed to create CGContext (\(width)×\(height))")
            return nil
        }

        return ctx.makeImage()
    }

    // MARK: - Helpers

    private func cacheKey(
        speciesId: String,
        variant: ColorVariant,
        state: AnimationState,
        frame: Int,
        spotPatternIndex: Int
    ) -> String {
        // Include spot pattern only for spotted variant to avoid unnecessary cache fragmentation
        if variant == .spotted {
            return "\(speciesId)|\(variant.rawValue)|\(state.rawValue)|\(frame)|s\(spotPatternIndex)"
        }
        return "\(speciesId)|\(variant.rawValue)|\(state.rawValue)|\(frame)"
    }
}
