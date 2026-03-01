import Foundation

final class InstantSellEngine {
    static let shared = InstantSellEngine()

    /// Instant sell discount factor applied to market price.
    /// GDD: instant sell prices are ~60% of market base.
    private let instantSellDiscount: Double = 0.6

    private init() {}

    // MARK: - Market Price

    /// Full market price: Base(grade) x Size x Color x Condition x Generation x Hybrid
    /// Delegates to Animal.marketPrice which implements the GDD formula.
    func calculateMarketPrice(animal: Animal) -> Int {
        animal.marketPrice
    }

    // MARK: - Instant Sell Price

    /// Instant sell = marketPrice x 0.6 (instant sell discount).
    /// This applies the discount on top of the full market price calculation.
    func calculateInstantSellPrice(animal: Animal) -> Int {
        Int(Double(calculateMarketPrice(animal: animal)) * instantSellDiscount)
    }

    // MARK: - Suggested Auction Min Bid

    /// Suggest a minimum bid for auction listings.
    /// Default: 50% of market price (GDD: "min 50% base price").
    func suggestedMinBid(animal: Animal) -> Int {
        max(1, calculateMarketPrice(animal: animal) / 2)
    }

    /// Recommended starting price for auction (= full market price).
    func recommendedStartingPrice(animal: Animal) -> Int {
        calculateMarketPrice(animal: animal)
    }
}
