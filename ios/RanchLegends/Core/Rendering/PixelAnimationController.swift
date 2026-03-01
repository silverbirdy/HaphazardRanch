import Foundation

// MARK: - SpotPattern

/// Static bitmask patterns used to overlay spots on the Spotted color variant.
/// Each pattern is a flat 256-element array (16×16) where 1 = spot pixel, 0 = clear.
/// The renderer paints spots only on non-transparent base pixels, so spots naturally
/// conform to the animal's silhouette.
enum SpotPattern {
    case small   // 10 scattered single-pixel spots
    case medium  // 7 two-by-two clusters
    case large   // 4 three-by-three blobs

    static func from(index: Int) -> SpotPattern {
        switch abs(index) % 3 {
        case 0:  return .small
        case 1:  return .medium
        default: return .large
        }
    }

    // Pre-computed at launch — avoids 256-element array allocation every rendered frame.
    static let smallMask:  [UInt8] = buildMask(spots: smallSpots)
    static let mediumMask: [UInt8] = buildMask(spots: mediumSpots)
    static let largeMask:  [UInt8] = buildMask(spots: largeSpots)

    var mask: [UInt8] {
        switch self {
        case .small:  return SpotPattern.smallMask
        case .medium: return SpotPattern.mediumMask
        case .large:  return SpotPattern.largeMask
        }
    }

    // MARK: - Spot Coordinates (row, col, size)

    // 10 single-pixel spots spread across the 16×16 canvas
    private static let smallSpots: [(Int, Int, Int)] = [
        (1, 4, 1), (1, 11, 1),
        (4, 2, 1), (4, 8, 1), (4, 14, 1),
        (7, 5, 1), (7, 11, 1),
        (10, 3, 1), (10, 9, 1),
        (13, 6, 1)
    ]

    // 7 two-by-two pixel clusters
    private static let mediumSpots: [(Int, Int, Int)] = [
        (1, 3, 2), (2, 10, 2),
        (5, 6, 2), (6, 12, 2),
        (9, 2, 2), (10, 8, 2),
        (12, 4, 2)
    ]

    // 4 three-by-three blobs
    private static let largeSpots: [(Int, Int, Int)] = [
        (2, 2, 3), (2, 10, 3),
        (8, 5, 3), (9, 11, 3)
    ]

    // MARK: - Builder

    /// Converts (row, col, size) tuples into a flat 256-element bitmask.
    private static func buildMask(spots: [(Int, Int, Int)]) -> [UInt8] {
        var mask = [UInt8](repeating: 0, count: 256)
        for (row, col, size) in spots {
            for dr in 0..<size {
                for dc in 0..<size {
                    let r = row + dr
                    let c = col + dc
                    guard r >= 0, r < 16, c >= 0, c < 16 else { continue }
                    mask[r * 16 + c] = 1
                }
            }
        }
        return mask
    }
}
