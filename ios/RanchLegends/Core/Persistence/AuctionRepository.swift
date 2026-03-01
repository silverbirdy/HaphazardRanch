import CoreData
import Foundation
import os

private let logger = Logger(subsystem: "com.ranchlegends", category: "Auction")

final class AuctionRepository {
    private let stack: CoreDataStack

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    // MARK: - Create

    @discardableResult
    func createListing(
        animalId: UUID,
        ownerId: String = "player",
        minBid: Int,
        duration: TimeInterval,
        speciesId: String = ""
    ) -> AuctionListing? {
        let ctx = stack.viewContext
        guard let entity = NSEntityDescription.insertNewObject(
            forEntityName: "AuctionListingEntity", into: ctx
        ) as? AuctionListingEntity else {
            logger.error("AuctionRepository createListing: failed to create entity")
            return nil
        }

        let now = Date()
        let listing = AuctionListing(
            id: UUID(),
            animalId: animalId,
            ownerId: ownerId,
            minBid: minBid,
            currentBid: 0,
            listedAt: now,
            expiresAt: now.addingTimeInterval(duration),
            status: .active,
            npcWinnerId: nil,
            finalPrice: 0,
            speciesId: speciesId
        )
        entity.update(from: listing)
        stack.save(context: ctx)
        return listing
    }

    // MARK: - Fetch

    func fetchActiveListings(ownerId: String) -> [AuctionListing] {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(
            format: "ownerId == %@ AND status == %@",
            ownerId, AuctionStatus.active.rawValue
        )
        request.sortDescriptors = [NSSortDescriptor(key: "listedAt", ascending: false)]
        do {
            return try ctx.fetch(request).map { $0.toAuctionListing() }
        } catch {
            logger.error("AuctionRepository fetchActiveListings error: \(error.localizedDescription)")
            return []
        }
    }

    func fetchMyListings() -> [AuctionListing] {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "ownerId == %@", "player")
        request.sortDescriptors = [NSSortDescriptor(key: "listedAt", ascending: false)]
        do {
            return try ctx.fetch(request).map { $0.toAuctionListing() }
        } catch {
            logger.error("AuctionRepository fetchMyListings error: \(error.localizedDescription)")
            return []
        }
    }

    func fetchBrowseListings() -> [AuctionListing] {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "status == %@", AuctionStatus.active.rawValue)
        request.sortDescriptors = [NSSortDescriptor(key: "listedAt", ascending: false)]
        do {
            return try ctx.fetch(request).map { $0.toAuctionListing() }
        } catch {
            logger.error("AuctionRepository fetchBrowseListings error: \(error.localizedDescription)")
            return []
        }
    }

    func fetchById(id: UUID) -> AuctionListing? {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        do {
            return try ctx.fetch(request).first?.toAuctionListing()
        } catch {
            logger.error("AuctionRepository fetchById error: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Update

    @discardableResult
    func updateBid(listingId: UUID, newBid: Int, bidderId: String) -> Bool {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", listingId as CVarArg)
        request.fetchLimit = 1

        do {
            guard let entity = try ctx.fetch(request).first else { return false }
            entity.currentBid = Int32(newBid)
            entity.npcWinnerId = bidderId
            stack.save(context: ctx)
            return true
        } catch {
            logger.error("AuctionRepository updateBid error: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func completeListing(listingId: UUID, finalPrice: Int, winnerId: String) -> Bool {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", listingId as CVarArg)
        request.fetchLimit = 1

        do {
            guard let entity = try ctx.fetch(request).first else { return false }
            entity.status = AuctionStatus.sold.rawValue
            entity.currentBid = Int32(finalPrice)
            entity.finalPrice = Int32(finalPrice)
            entity.npcWinnerId = winnerId
            stack.save(context: ctx)
            return true
        } catch {
            logger.error("AuctionRepository completeListing error: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func cancelListing(listingId: UUID) -> Bool {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", listingId as CVarArg)
        request.fetchLimit = 1

        do {
            guard let entity = try ctx.fetch(request).first else { return false }
            entity.status = AuctionStatus.cancelled.rawValue
            stack.save(context: ctx)
            return true
        } catch {
            logger.error("AuctionRepository cancelListing error: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func expireListing(listingId: UUID) -> Bool {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", listingId as CVarArg)
        request.fetchLimit = 1

        do {
            guard let entity = try ctx.fetch(request).first else { return false }
            entity.status = AuctionStatus.expired.rawValue
            stack.save(context: ctx)
            return true
        } catch {
            logger.error("AuctionRepository expireListing error: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Collect (mark as collected instead of delete, preserving history)

    @discardableResult
    func markAsCollected(listingId: UUID) -> Bool {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", listingId as CVarArg)
        request.fetchLimit = 1

        do {
            guard let entity = try ctx.fetch(request).first else { return false }
            entity.status = AuctionStatus.collected.rawValue
            stack.save(context: ctx)
            return true
        } catch {
            logger.error("AuctionRepository markAsCollected error: \(error.localizedDescription)")
            return false
        }
    }

    func fetchHistoryListings() -> [AuctionListing] {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "ownerId == %@ AND status == %@", "player", AuctionStatus.collected.rawValue)
        request.sortDescriptors = [NSSortDescriptor(key: "finalPrice", ascending: false)]
        do {
            return try ctx.fetch(request).map { $0.toAuctionListing() }
        } catch {
            logger.error("AuctionRepository fetchHistoryListings error: \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Delete

    @discardableResult
    func delete(listingId: UUID) -> Bool {
        let ctx = stack.viewContext
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", listingId as CVarArg)
        request.fetchLimit = 1

        do {
            guard let entity = try ctx.fetch(request).first else { return false }
            ctx.delete(entity)
            stack.save(context: ctx)
            return true
        } catch {
            logger.error("AuctionRepository delete error: \(error.localizedDescription)")
            return false
        }
    }
}
