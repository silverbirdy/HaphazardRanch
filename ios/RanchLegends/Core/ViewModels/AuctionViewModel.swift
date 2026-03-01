import CoreData
import Foundation
import SwiftUI

// MARK: - Auction Duration

enum AuctionDuration: CaseIterable, Hashable {
    case instant
    case oneHour
    case twentyFourHours

    var seconds: TimeInterval {
        switch self {
        case .instant: return 0
        case .oneHour: return 3600
        case .twentyFourHours: return 86400
        }
    }

    var displayName: String {
        switch self {
        case .instant: return "Instant"
        case .oneHour: return "1 Hour"
        case .twentyFourHours: return "24 Hours"
        }
    }
}

// MARK: - Auction ViewModel

@MainActor
class AuctionViewModel: ObservableObject {
    @Published var myListings: [AuctionListing] = []
    @Published var browseListings: [AuctionListing] = []
    @Published var historyListings: [AuctionListing] = []

    private let auctionRepository = AuctionRepository()
    private let animalRepository = AnimalRepository()
    private let bestiaryRepository = BestiaryRepository()
    private let simulationEngine = AuctionSimulationEngine.shared
    private let instantSellEngine = InstantSellEngine.shared
    private let economyManager = EconomyManager.shared

    // MARK: - Load

    func loadListings() {
        myListings = auctionRepository.fetchMyListings()
        browseListings = auctionRepository.fetchBrowseListings()
        historyListings = auctionRepository.fetchHistoryListings()
    }

    // MARK: - List Animal

    /// Creates a listing, immediately simulates the auction, and returns a completed listing + result
    /// for the live animation view.
    /// - With bids: listing becomes `.sold`.
    /// - Without bids: listing becomes `.expired` and the animal returns to farm (unsold).
    func listAnimal(_ animal: Animal, minBid: Int) -> (AuctionListing, AuctionSimulationResult)? {
        var updatedAnimal = animal
        updatedAnimal.isOnMarketplace = true
        animalRepository.save(animal: updatedAnimal)

        guard let listing = auctionRepository.createListing(
            animalId: animal.id,
            ownerId: "player",
            minBid: minBid,
            duration: 30,
            speciesId: animal.speciesId
        ) else {
            // Roll back marketplace lock if listing creation fails.
            updatedAnimal.isOnMarketplace = false
            animalRepository.save(animal: updatedAnimal)
            return nil
        }

        let result = simulationEngine.simulateAuction(for: animal, minBid: minBid)
        // If nobody bids, expire listing and restore animal without any sale.
        // Return the expired listing so UI can still show a completed "unsold" auction.
        if !result.hasBids {
            auctionRepository.expireListing(listingId: listing.id)
            updatedAnimal.isOnMarketplace = false
            animalRepository.save(animal: updatedAnimal)
            loadListings()
            if let expiredListing = myListings.first(where: { $0.id == listing.id }) {
                return (expiredListing, result)
            }
            var fallback = listing
            fallback.status = .expired
            return (fallback, result)
        }

        completeListing(listing, result: result)
        loadListings()

        let soldListing = myListings.first(where: { $0.id == listing.id }) ?? listing
        return (soldListing, result)
    }

    // MARK: - Instant Sell

    @discardableResult
    func instantSell(_ animal: Animal) -> Int {
        let price = instantSellEngine.calculateInstantSellPrice(animal: animal)

        // Atomic: delete animal first, then credit gold
        _ = economyManager.performSellTransaction(
            animalId: animal.id,
            goldAmount: price,
            reason: .instantSell,
            repository: animalRepository
        )

        return price
    }

    // MARK: - Cancel Listing

    func cancelListing(_ listing: AuctionListing) {
        auctionRepository.cancelListing(listingId: listing.id)

        // Restore animal to farm
        if var animal = animalRepository.fetchById(id: listing.animalId) {
            animal.isOnMarketplace = false
            animalRepository.save(animal: animal)
        }

        loadListings()
    }

    // MARK: - Collect Result

    func collectResult(_ listing: AuctionListing) {
        guard listing.status == .sold, listing.finalPrice > 0 else { return }

        let commission = commissionForSalePrice(listing.finalPrice)
        let netProceeds = listing.finalPrice - commission

        // Atomic: delete animal first, then credit gold
        let isTransactionCompleted = economyManager.performSellTransaction(
            animalId: listing.animalId,
            goldAmount: netProceeds,
            reason: .auctionSale,
            repository: animalRepository
        )
        guard isTransactionCompleted else { return }

        // Mark as collected (preserves history) instead of deleting
        auctionRepository.markAsCollected(listingId: listing.id)

        loadListings()
    }

    // MARK: - Complete Listing (called from ResultView after simulation)

    func completeListing(_ listing: AuctionListing, result: AuctionSimulationResult) {
        auctionRepository.completeListing(
            listingId: listing.id,
            finalPrice: result.finalPrice,
            winnerId: result.winnerName
        )

        // Also persist bid events
        let ctx = CoreDataStack.shared.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", listing.id as CVarArg)
        request.fetchLimit = 1
        if let entity = try? ctx.fetch(request).first {
            if let data = try? JSONEncoder().encode(result.bidEvents),
               let json = String(data: data, encoding: .utf8) {
                entity.bidEventsJSON = json
            }
            CoreDataStack.shared.save(context: ctx)
        }

        loadListings()
    }

    // MARK: - Helpers

    func animalForListing(_ listing: AuctionListing) -> Animal? {
        animalRepository.fetchById(id: listing.animalId)
    }

    func instantSellPrice(for animal: Animal) -> Int {
        instantSellEngine.calculateInstantSellPrice(animal: animal)
    }

    func marketPrice(for animal: Animal) -> Int {
        instantSellEngine.calculateMarketPrice(animal: animal)
    }

    func suggestedMinBid(for animal: Animal) -> Int {
        instantSellEngine.suggestedMinBid(animal: animal)
    }

    func commissionForSalePrice(_ salePrice: Int) -> Int {
        economyManager.calculateCommission(
            salePrice: salePrice,
            bestiaryCompletion: bestiaryCompletionRate()
        )
    }

    /// Fetch sellable animals (adult, not on marketplace)
    func fetchSellableAnimals() -> [Animal] {
        animalRepository.fetchAdults().filter { !$0.isOnMarketplace }
    }

    private func bestiaryCompletionRate() -> Double {
        let total = SpeciesRegistry.shared.allSpecies().count
        guard total > 0 else { return 0.0 }
        let discovered = Set(bestiaryRepository.fetchAll().filter { $0.isUnlocked }.map(\.speciesId)).count
        return min(1.0, Double(discovered) / Double(total))
    }
}
