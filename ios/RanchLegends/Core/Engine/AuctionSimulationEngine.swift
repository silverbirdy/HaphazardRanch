import Foundation

// MARK: - Bid Event

struct BidEvent: Identifiable, Codable, Equatable {
    let id: UUID
    let npcName: String
    let amount: Int
    let delayMs: Int

    init(npcName: String, amount: Int, delayMs: Int) {
        self.id = UUID()
        self.npcName = npcName
        self.amount = amount
        self.delayMs = delayMs
    }
}

// MARK: - Auction Simulation Result

struct AuctionSimulationResult: Codable, Equatable {
    let bidEvents: [BidEvent]
    let finalPrice: Int
    let winnerName: String

    var hasBids: Bool {
        !bidEvents.isEmpty
    }
}

// MARK: - Auction Simulation Engine

final class AuctionSimulationEngine {
    static let shared = AuctionSimulationEngine()

    // NPC bidder name pool (copy sheet v2)
    static let npcNames = [
        "Hank", "Rosie", "Pixel Pete", "Luna",
        "Old Hank", "Zara", "Baron"
    ]

    private init() {}

    // MARK: - Bidder Count

    /// Calculate number of NPC bidders based on animal traits.
    /// Formula from GDD Section 4.3:
    /// bidderCount = Base(grade) + colorBonus + sizeBonus + genBonus + random(0,1)
    func bidderCount(grade: AnimalGrade, size: SizeTier, colorVariant: ColorVariant, generation: Int) -> Int {
        let gradeBase: Int = {
            switch grade {
            case .common: return 1
            case .uncommon: return 2
            case .rare: return 3
            case .epic: return 4
            case .legendary: return 5
            }
        }()

        let colorBonus: Int = {
            switch colorVariant {
            case .normal, .spotted: return 0
            case .melanistic, .albino: return 1
            case .golden, .shiny: return 2
            }
        }()

        let sizeBonus: Int = {
            switch size {
            case .tiny, .small, .normal: return 0
            case .large, .giant: return 1
            }
        }()

        let genBonus: Int = {
            switch generation {
            case 0...2: return 0
            case 3...4: return 1
            default: return 2
            }
        }()

        let randomBonus = Int.random(in: 0...1)

        return max(1, gradeBase + colorBonus + sizeBonus + genBonus + randomBonus)
    }

    // MARK: - Bid Sequence Generation

    /// Generate a sequence of NPC bid events from minBid upward, capped at maxPrice.
    /// Each bid increments by 5-15% of current price.
    /// Delay between bids: 800-2500ms for animation pacing.
    func generateBidSequence(minBid: Int, bidderCount: Int, maxPrice: Int) -> [BidEvent] {
        guard bidderCount > 0, minBid > 0 else { return [] }

        let shuffledNames = Self.npcNames.shuffled()
        let activeNpcs = Array(shuffledNames.prefix(min(bidderCount, shuffledNames.count)))

        var events: [BidEvent] = []
        var currentPrice = minBid

        let totalBids = bidderCount * Int.random(in: 2...4)
        var lastBidderIndex: Int? = nil

        for _ in 0..<totalBids {
            // Pick a different NPC than the last bidder (if multiple available)
            let candidateIndices = activeNpcs.indices.filter { $0 != lastBidderIndex }
            let pickedIndex = (candidateIndices.isEmpty ? activeNpcs.indices.randomElement() : candidateIndices.randomElement()) ?? 0
            let npcName = activeNpcs[pickedIndex]
            lastBidderIndex = pickedIndex

            let incrementPercent = Double.random(in: 0.05...0.15)
            let increment = max(1, Int(Double(currentPrice) * incrementPercent))
            let nextPrice = currentPrice + increment

            // Stop bidding if next bid would exceed the grade-based cap
            if nextPrice > maxPrice {
                break
            }

            currentPrice = nextPrice
            let delay = Int.random(in: 800...2500)
            events.append(BidEvent(npcName: npcName, amount: currentPrice, delayMs: delay))
        }

        return events
    }

    // MARK: - Auction Price Cap

    /// Calculate the maximum auction price for an animal based on grade, traits, and market value.
    /// Rules:
    ///   - Common (F): cannot exceed market price
    ///   - Higher grades: can far exceed market price
    ///   - Rare traits (albino, golden, shiny) and large size raise the cap
    func maxAuctionPrice(for animal: Animal, marketPrice: Int) -> Int {
        let gradeMultiplier: Double = {
            switch animal.grade {
            case .common:    return 0.95   // Cannot exceed market price
            case .uncommon:  return 1.4
            case .rare:      return 2.2
            case .epic:      return 4.0
            case .legendary: return 7.0
            }
        }()

        let colorMultiplier: Double = {
            switch animal.colorVariant {
            case .normal, .spotted:          return 1.0
            case .melanistic, .albino:       return 1.25
            case .golden, .shiny:            return 1.5
            }
        }()

        let sizeMultiplier: Double = {
            switch animal.size {
            case .tiny, .small, .normal: return 1.0
            case .large:                 return 1.15
            case .giant:                 return 1.3
            }
        }()

        let genMultiplier: Double = animal.generation > 2
            ? 1.0 + Double(animal.generation - 2) * 0.06
            : 1.0

        return max(marketPrice, Int(Double(marketPrice) * gradeMultiplier * colorMultiplier * sizeMultiplier * genMultiplier))
    }

    // MARK: - Full Simulation

    /// Run a complete auction simulation for an animal.
    /// Returns bid events, final price, and winner name.
    func simulateAuction(for animal: Animal, minBid: Int) -> AuctionSimulationResult {
        let count = bidderCount(
            grade: animal.grade,
            size: animal.size,
            colorVariant: animal.colorVariant,
            generation: animal.generation
        )

        let marketPrice = InstantSellEngine.shared.calculateMarketPrice(animal: animal)
        let cap = maxAuctionPrice(for: animal, marketPrice: marketPrice)
        let events = generateBidSequence(minBid: minBid, bidderCount: count, maxPrice: cap)

        if let lastEvent = events.last {
            return AuctionSimulationResult(
                bidEvents: events,
                finalPrice: lastEvent.amount,
                winnerName: lastEvent.npcName
            )
        }

        return AuctionSimulationResult(
            bidEvents: [],
            finalPrice: 0,
            winnerName: ""
        )
    }

    // MARK: - Async Simulation (for bid feed animation)

    /// Stream bid events with real delays for UI animation.
    func simulateAuctionAsync(
        for animal: Animal,
        minBid: Int,
        onBid: @escaping (BidEvent) -> Void
    ) async -> AuctionSimulationResult {
        let result = simulateAuction(for: animal, minBid: minBid)

        for event in result.bidEvents {
            let delayNanos = UInt64(event.delayMs) * 1_000_000
            try? await Task.sleep(nanoseconds: delayNanos)
            onBid(event)
        }

        return result
    }
}
