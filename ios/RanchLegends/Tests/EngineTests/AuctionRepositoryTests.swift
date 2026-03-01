import CoreData
import XCTest
@testable import RanchLegends

@MainActor
final class AuctionRepositoryTests: XCTestCase {
    private var stack: CoreDataStack!
    private var repository: AuctionRepository!

    override func setUp() {
        super.setUp()
        stack = CoreDataStack(inMemory: true)
        repository = AuctionRepository(stack: stack)
    }

    override func tearDown() {
        repository = nil
        stack = nil
        super.tearDown()
    }

    func testCompleteListingStoresFinalPriceAndCurrentBidConsistently() {
        let animalId = UUID()
        let listing = repository.createListing(
            animalId: animalId,
            ownerId: "player",
            minBid: 120,
            duration: 30,
            speciesId: "B01"
        )
        XCTAssertNotNil(listing)

        let completed = repository.completeListing(
            listingId: listing!.id,
            finalPrice: 480,
            winnerId: "Rosie"
        )
        XCTAssertTrue(completed)

        let fetched = repository.fetchById(id: listing!.id)
        XCTAssertEqual(fetched?.status, .sold)
        XCTAssertEqual(fetched?.finalPrice, 480)
        XCTAssertEqual(fetched?.currentBid, 480)
        XCTAssertEqual(fetched?.npcWinnerId, "Rosie")
    }

    func testMarkCollectedPreservesStoredAuctionResultAndBidHistory() throws {
        let listing = repository.createListing(
            animalId: UUID(),
            ownerId: "player",
            minBid: 200,
            duration: 30,
            speciesId: "B09"
        )
        XCTAssertNotNil(listing)

        XCTAssertTrue(repository.completeListing(
            listingId: listing!.id,
            finalPrice: 777,
            winnerId: "Hank"
        ))

        let events = [
            BidEvent(npcName: "Luna", amount: 400, delayMs: 1200),
            BidEvent(npcName: "Hank", amount: 777, delayMs: 1700),
        ]
        let request = NSFetchRequest<AuctionListingEntity>(entityName: "AuctionListingEntity")
        request.predicate = NSPredicate(format: "id == %@", listing!.id as CVarArg)
        request.fetchLimit = 1
        let entity = try XCTUnwrap(try stack.viewContext.fetch(request).first)
        let data = try JSONEncoder().encode(events)
        entity.bidEventsJSON = String(decoding: data, as: UTF8.self)
        stack.save(context: stack.viewContext)

        XCTAssertTrue(repository.markAsCollected(listingId: listing!.id))

        let history = repository.fetchHistoryListings()
        let stored = try XCTUnwrap(history.first(where: { $0.id == listing!.id }))
        XCTAssertEqual(stored.status, .collected)
        XCTAssertEqual(stored.finalPrice, 777)
        XCTAssertEqual(stored.currentBid, 777)
        XCTAssertEqual(stored.npcWinnerId, "Hank")
        XCTAssertEqual(stored.bidEvents, events)
    }
}
