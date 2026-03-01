import XCTest
@testable import RanchLegends

/// Unit tests for PixelArtRenderer, SpotPattern, and SpriteRegistry.
/// Run with: Xcode → Product → Test (Cmd+U)
final class PixelArtRendererTests: XCTestCase {

    private let renderer = PixelArtRenderer.shared

    // MARK: - Shared Fixtures

    /// 16×16 test frame: pixel[0] is transparent (0), the rest use palette index 1.
    private static let solidFrame: [UInt8] = {
        var frame = [UInt8](repeating: 1, count: 256)
        frame[0] = 0   // transparent sentinel for testTransparentPixelHasZeroAlpha
        return frame
    }()

    private static let normalPalette = PixelPalette(colors: [
        [240, 192,  64, 255],  // 1: body (golden yellow)
        [ 44,  24,  16, 255],  // 2: outline (dark brown)
        [224,  48,  48, 255],  // 3: accent (red)
        [255, 128,   0, 255],  // 4: beak (orange)
        [204, 136,   0, 255]   // 5: legs (amber)
    ])

    private static let melanisticPalette = PixelPalette(colors: [
        [ 60,  40,  20, 255],
        [ 26,  14,   7, 255],
        [139,  32,  32, 255],
        [139,  69,   0, 255],
        [107,  68,   0, 255]
    ])

    /// Builds a minimal SpeciesSpriteDef for testing — no bundle loading needed.
    private func makeDef(
        speciesId: String,
        palettes: [String: PixelPalette]? = nil,
        idleFrameCount: Int = 4,
        sleepFrameCount: Int = 2
    ) -> SpeciesSpriteDef {
        let p = palettes ?? [
            "normal":     Self.normalPalette,
            "spotted":    Self.melanisticPalette,  // distinct spot color for overlay test
            "melanistic": Self.melanisticPalette,
            "albino":     PixelPalette(colors: [[255,248,225,255],[232,200,200,255],[255,153,153,255],[255,208,160,255],[255,224,192,255]]),
            "golden":     PixelPalette(colors: [[255,215,0,255],[139,105,20,255],[255,140,0,255],[255,100,0,255],[200,80,0,255]]),
            "shiny":      PixelPalette(colors: [[184,184,255,255],[60,40,128,255],[255,100,200,255],[180,60,180,255],[100,30,120,255]])
        ]
        let idle  = SpriteAnimation(fps: 4, frames: Array(repeating: Self.solidFrame, count: idleFrameCount))
        let sleep = SpriteAnimation(fps: 2, frames: Array(repeating: Self.solidFrame, count: sleepFrameCount))
        return SpeciesSpriteDef(
            speciesId: speciesId,
            name: "TestSpecies",
            width: 16,
            height: 16,
            palettes: p,
            animations: ["idle": idle, "sleep": sleep]
        )
    }

    // MARK: - Test 1: Basic render produces a 16×16 CGImage

    func testChickenNormalRenders16x16CGImage() {
        let def = makeDef(speciesId: "T_01")
        let image = renderer.cgImage(def: def, variant: .normal, animationState: .idle, frameIndex: 0)
        XCTAssertNotNil(image, "Renderer should return a CGImage for a valid sprite def")
        XCTAssertEqual(image?.width,  16, "CGImage width must be 16")
        XCTAssertEqual(image?.height, 16, "CGImage height must be 16")
    }

    // MARK: - Test 2: Different palettes produce different pixels

    func testPaletteSwapProducesDifferentPixels() {
        let def = makeDef(speciesId: "T_02")
        let normalImg    = renderer.cgImage(def: def, variant: .normal,     animationState: .idle, frameIndex: 0)
        let melanisticImg = renderer.cgImage(def: def, variant: .melanistic, animationState: .idle, frameIndex: 0)

        XCTAssertNotNil(normalImg)
        XCTAssertNotNil(melanisticImg)

        let normalPx = rawPixels(from: normalImg!)
        let melanPx  = rawPixels(from: melanisticImg!)

        // Pixel at byte offset 4 = second pixel's R channel.
        // Normal body R = 240, melanistic body R = 60 — must differ.
        XCTAssertFalse(normalPx.isEmpty, "Pixel data should not be empty")
        XCTAssertFalse(melanPx.isEmpty)
        if normalPx.count > 4 && melanPx.count > 4 {
            XCTAssertNotEqual(normalPx[4], melanPx[4],
                              "Normal (R=240) vs melanistic (R=60) body pixels must differ")
        }
    }

    // MARK: - Test 3: Transparent pixels have zero alpha

    func testTransparentPixelHasZeroAlpha() {
        let def = makeDef(speciesId: "T_03")
        guard let image = renderer.cgImage(def: def, variant: .normal, animationState: .idle, frameIndex: 0) else {
            XCTFail("Expected non-nil CGImage")
            return
        }
        let pixels = rawPixels(from: image)
        // Pixel 0 has frame index 0 → palette index 0 → transparent.
        // RGBA bytes 0-3 correspond to pixel[0]; byte[3] is alpha.
        guard pixels.count >= 4 else { XCTFail("Pixel buffer too small"); return }
        XCTAssertEqual(pixels[3], 0, "Pixel[0] should be transparent (alpha = 0)")
    }

    // MARK: - Test 4: Cache returns the same CGImage instance

    func testCacheReturnsSameInstance() {
        let def = makeDef(speciesId: "T_04")
        let first  = renderer.cgImage(def: def, variant: .normal, animationState: .idle, frameIndex: 0)
        let second = renderer.cgImage(def: def, variant: .normal, animationState: .idle, frameIndex: 0)
        XCTAssertNotNil(first)
        XCTAssertNotNil(second)
        if let f = first, let s = second {
            XCTAssertTrue(f === s, "Repeated calls with identical parameters must return the same cached CGImage")
        }
    }

    // MARK: - Test 5: Every registered species has a valid sprite definition

    func testAllRegisteredSpeciesHaveValidSpriteData() {
        let appBundle = Bundle(for: PixelArtRenderer.self)

        guard let animalsURL = appBundle.url(forResource: "animals", withExtension: "json", subdirectory: "Data"),
              let animalsData = try? Data(contentsOf: animalsURL),
              let species = try? JSONDecoder().decode([AnimalSpecies].self, from: animalsData)
        else {
            XCTFail("Failed to load animals.json from bundle")
            return
        }

        let registeredIds = Set(species.map(\.id))
        let speciesById = Dictionary(uniqueKeysWithValues: species.map { ($0.id, $0) })
        guard let spriteURLs = appBundle.urls(forResourcesWithExtension: "json", subdirectory: "Data/sprites")
        else {
            XCTFail("Failed to enumerate Data/sprites JSON files")
            return
        }

        var decodedById: [String: SpeciesSpriteDef] = [:]
        for url in spriteURLs {
            guard let data = try? Data(contentsOf: url),
                  let def = try? JSONDecoder().decode(SpeciesSpriteDef.self, from: data)
            else {
                XCTFail("Failed to decode sprite JSON: \(url.lastPathComponent)")
                continue
            }
            decodedById[def.speciesId] = def
        }

        XCTAssertEqual(decodedById.count, registeredIds.count, "Sprite/registered species count mismatch")

        for id in registeredIds {
            let def = decodedById[id]
            XCTAssertNotNil(def, "\(id) is registered but missing sprite JSON")
            XCTAssertEqual(def?.speciesId, id, "\(id) speciesId mismatch in sprite JSON")
            XCTAssertEqual(def?.width, 16, "\(id) width must be 16")
            XCTAssertEqual(def?.height, 16, "\(id) height must be 16")
            XCTAssertNotNil(def?.palettes["normal"], "\(id) missing 'normal' palette")
            XCTAssertNotNil(def?.animations["idle"], "\(id) missing 'idle' animation")
            if let expected = speciesById[id]?.name, let actual = def?.name {
                let normalizedExpected = expected
                    .lowercased()
                    .replacingOccurrences(of: "[^a-z0-9]", with: "", options: .regularExpression)
                let normalizedActual = actual
                    .lowercased()
                    .replacingOccurrences(of: "[^a-z0-9]", with: "", options: .regularExpression)
                XCTAssertEqual(
                    normalizedActual,
                    normalizedExpected,
                    "\(id) sprite name does not match animals.json name"
                )
            }
            XCTAssertFalse(
                def?.animations["idle"]?.frames.isEmpty ?? true,
                "\(id) idle animation must have at least one frame"
            )
        }
    }

    // MARK: - Test 6: All 6 variants produce non-nil images; distinct palettes produce distinct pixels

    func testAllVariantsProduceDistinctImages() {
        let def = makeDef(speciesId: "T_06")

        // All 6 variants must produce a CGImage
        for variant in ColorVariant.allCases {
            let img = renderer.cgImage(def: def, variant: variant, animationState: .idle, frameIndex: 0)
            XCTAssertNotNil(img, "\(variant.rawValue) variant should produce a CGImage")
        }

        // Normal (R=240) vs melanistic (R=60) must differ
        let normalImg = renderer.cgImage(def: def, variant: .normal,     animationState: .idle, frameIndex: 0)!
        let melanImg  = renderer.cgImage(def: def, variant: .melanistic, animationState: .idle, frameIndex: 0)!
        let normalPx  = rawPixels(from: normalImg)
        let melanPx   = rawPixels(from: melanImg)
        if normalPx.count > 4 && melanPx.count > 4 {
            XCTAssertNotEqual(normalPx[4], melanPx[4],
                              "Normal and melanistic palettes must produce different pixel values")
        }

        // Spotted should differ from normal — spot overlay paints some pixels black
        let spottedImg = renderer.cgImage(def: def, variant: .spotted, animationState: .idle, frameIndex: 0)!
        let spottedPx  = rawPixels(from: spottedImg)
        // At least one pixel in the solid frame must be different (spot painted black over body)
        XCTAssertFalse(
            spottedPx.elementsEqual(normalPx),
            "Spotted overlay must change at least one pixel vs normal"
        )
    }

    // MARK: - Test 7: Frame counts match animation state, unknown state falls back to idle

    func testFrameCountsMatchAnimationState() {
        let def = makeDef(speciesId: "T_07", idleFrameCount: 4, sleepFrameCount: 2)

        XCTAssertEqual(renderer.frameCount(def: def, animationState: .idle),  4,
                       "Idle animation must have 4 frames")
        XCTAssertEqual(renderer.frameCount(def: def, animationState: .sleep), 2,
                       "Sleep animation must have 2 frames")

        // .happy is not in the test def — should fall back to idle (4 frames)
        XCTAssertEqual(renderer.frameCount(def: def, animationState: .happy), 4,
                       "Missing animation state must fall back to idle frame count")
    }

    // MARK: - Private Helper

    /// Reads raw RGBA bytes directly from a CGImage's data provider.
    private func rawPixels(from image: CGImage) -> [UInt8] {
        guard let provider = image.dataProvider,
              let cfData = provider.data else { return [] }
        let length = CFDataGetLength(cfData)
        guard let ptr = CFDataGetBytePtr(cfData), length > 0 else { return [] }
        return Array(UnsafeBufferPointer(start: ptr, count: length))
    }
}
