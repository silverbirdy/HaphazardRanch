import Foundation
import os

private let logger = Logger(subsystem: "com.ranchlegends", category: "SpriteData")

// MARK: - Sprite Registry

final class SpriteRegistry {
    static let shared = SpriteRegistry()

    private var defs: [String: SpeciesSpriteDef] = [:]
    private var isLoaded = false

    private init() {}

    // MARK: - Registration

    func register(_ def: SpeciesSpriteDef) {
        defs[def.speciesId] = def
    }

    func sprite(for speciesId: String) -> SpeciesSpriteDef? {
        defs[speciesId]
    }

    var hasAnySprites: Bool { !defs.isEmpty }

    // MARK: - Loading

    /// Load all available sprite JSON files from bundle. Call once on app launch.
    func loadAll() {
        guard !isLoaded else { return }
        isLoaded = true

        let loadedCount = loadAllSpritesFromBundle()
        if loadedCount == 0 {
            logger.warning("No sprite JSON files discovered via bundle scan.")
        }

        logger.debug("SpriteRegistry loaded \(self.defs.count) sprite def(s)")
    }

    // MARK: - Private

    /// Returns number of successfully loaded sprite JSONs.
    @discardableResult
    private func loadAllSpritesFromBundle() -> Int {
        // Only scan sprite directories to avoid decoding unrelated JSONs (animals/items/combinations).
        let spriteSubdirs = ["Data/sprites", "sprites"]
        for subdir in spriteSubdirs {
            let urls = Bundle.main.urls(forResourcesWithExtension: "json", subdirectory: subdir) ?? []
            guard !urls.isEmpty else { continue }

            var loaded = 0
            for url in urls {
                do {
                    let data = try Data(contentsOf: url)
                    let def = try JSONDecoder().decode(SpeciesSpriteDef.self, from: data)
                    register(def)
                    loaded += 1
                } catch {
                    logger.error("Failed to decode sprite file \(url.lastPathComponent): \(error.localizedDescription)")
                }
            }
            return loaded
        }

        return 0
    }
}
