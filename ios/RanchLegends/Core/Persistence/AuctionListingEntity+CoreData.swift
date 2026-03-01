import CoreData
import Foundation

// MARK: - AuctionListingEntity

@objc(AuctionListingEntity)
public class AuctionListingEntity: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var animalId: UUID
    @NSManaged public var ownerId: String
    @NSManaged public var minBid: Int32
    @NSManaged public var currentBid: Int32
    @NSManaged public var listedAt: Date
    @NSManaged public var expiresAt: Date
    @NSManaged public var status: String
    @NSManaged public var npcWinnerId: String?
    @NSManaged public var finalPrice: Int32
    @NSManaged public var bidEventsJSON: String?
    @NSManaged public var auctionMode: String
    @NSManaged public var speciesId: String?
}

extension AuctionListingEntity {
    func toAuctionListing() -> AuctionListing {
        var events: [BidEvent] = []
        if let json = bidEventsJSON, let data = json.data(using: .utf8) {
            events = (try? JSONDecoder().decode([BidEvent].self, from: data)) ?? []
        }
        return AuctionListing(
            id: id,
            animalId: animalId,
            ownerId: ownerId,
            minBid: Int(minBid),
            currentBid: Int(currentBid),
            listedAt: listedAt,
            expiresAt: expiresAt,
            status: AuctionStatus(rawValue: status) ?? .active,
            npcWinnerId: npcWinnerId,
            finalPrice: Int(finalPrice),
            bidEvents: events,
            auctionMode: auctionMode,
            speciesId: speciesId ?? ""
        )
    }

    func update(from listing: AuctionListing) {
        id = listing.id
        animalId = listing.animalId
        ownerId = listing.ownerId
        minBid = Int32(listing.minBid)
        currentBid = Int32(listing.currentBid)
        listedAt = listing.listedAt
        expiresAt = listing.expiresAt
        status = listing.status.rawValue
        npcWinnerId = listing.npcWinnerId
        finalPrice = Int32(listing.finalPrice)
        auctionMode = listing.auctionMode
        speciesId = listing.speciesId.isEmpty ? nil : listing.speciesId
        if let data = try? JSONEncoder().encode(listing.bidEvents),
           let json = String(data: data, encoding: .utf8) {
            bidEventsJSON = json
        }
    }
}

// MARK: - AuctionListing Value Type

enum AuctionStatus: String, Codable {
    case active
    case sold
    case cancelled
    case expired
    case collected
}

struct AuctionListing: Identifiable, Codable, Equatable {
    let id: UUID
    let animalId: UUID
    let ownerId: String
    let minBid: Int
    var currentBid: Int
    let listedAt: Date
    let expiresAt: Date
    var status: AuctionStatus
    var npcWinnerId: String?
    var finalPrice: Int
    var bidEvents: [BidEvent]
    var auctionMode: String
    var speciesId: String

    init(
        id: UUID = UUID(),
        animalId: UUID,
        ownerId: String = "player",
        minBid: Int,
        currentBid: Int = 0,
        listedAt: Date = Date(),
        expiresAt: Date = Date(),
        status: AuctionStatus = .active,
        npcWinnerId: String? = nil,
        finalPrice: Int = 0,
        bidEvents: [BidEvent] = [],
        auctionMode: String = "quick",
        speciesId: String = ""
    ) {
        self.id = id
        self.animalId = animalId
        self.ownerId = ownerId
        self.minBid = minBid
        self.currentBid = currentBid
        self.listedAt = listedAt
        self.expiresAt = expiresAt
        self.status = status
        self.npcWinnerId = npcWinnerId
        self.finalPrice = finalPrice
        self.bidEvents = bidEvents
        self.auctionMode = auctionMode
        self.speciesId = speciesId
    }

    var isExpired: Bool {
        Date() >= expiresAt && status == .active
    }

    var timeRemaining: TimeInterval {
        max(0, expiresAt.timeIntervalSince(Date()))
    }

    var isPlayerListing: Bool {
        ownerId == "player"
    }
}
