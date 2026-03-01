import SwiftUI

struct LiveAuctionView: View {
    let animal: Animal
    let listing: AuctionListing
    let result: AuctionSimulationResult
    var onComplete: (AuctionListing) -> Void

    @State private var timeRemaining: Int = 30
    @State private var currentHighBid: Int = 0
    @State private var highBidder: String = ""
    @State private var bidEvents: [BidEvent] = []
    @State private var isComplete = false
    @State private var timer: Timer?
    @State private var bidAnimationId: UUID?

    var body: some View {
        ZStack {
            Color(hex: 0xFFF8E7).ignoresSafeArea()

            VStack(spacing: 16) {
                // Animal info card
                animalInfoCard

                // Countdown timer
                countdownSection

                // Current highest bid
                highBidSection

                // Bid feed
                bidFeedSection

                Spacer()

                // Complete button (shown when auction ends)
                if isComplete {
                    Button {
                        onComplete(listing)
                    } label: {
                        Text(
                            result.hasBids
                            ? LocalizationManager.shared.localized("auction_collect")
                            : LocalizationManager.shared.localized("btn_close")
                        )
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(hex: 0x4CAF50))
                            )
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .onAppear {
            startLiveAuction()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }

    // MARK: - Animal Info Card

    private var animalInfoCard: some View {
        let speciesName = SpeciesNameResolver.displayName(for: animal)

        return HStack(spacing: 12) {
            SpriteView(animal: animal, frameSize: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text(speciesName)
                    .font(.headline)
                    .foregroundColor(Color(hex: 0x3C2415))
                HStack(spacing: 2) {
                    ForEach(0..<animal.grade.stars, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 8))
                            .foregroundColor(animal.grade.color)
                    }
                }
            }

            Spacer()

            Text(LocalizationManager.shared.localized("auction_live"))
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color.red))
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 3, x: 0, y: 1)
        )
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    // MARK: - Countdown

    private var countdownSection: some View {
        VStack(spacing: 4) {
            Text("\(timeRemaining)")
                .font(.system(size: 64, weight: .black, design: .rounded))
                .foregroundColor(timeRemaining <= 5 ? .red : Color(hex: 0x3C2415))
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3), value: timeRemaining)

            Text(LocalizationManager.shared.localized("auction_seconds_left"))
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))
        }
        .padding(.vertical, 8)
    }

    // MARK: - High Bid

    private var highBidSection: some View {
        VStack(spacing: 4) {
            Text("\(currentHighBid)G")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(Color(hex: 0xFFD700))
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3), value: currentHighBid)

            if !highBidder.isEmpty {
                Text(highBidder)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(Color(hex: 0x8B7355))
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: 0xFFD700).opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: 0xFFD700).opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal, 16)
    }

    // MARK: - Bid Feed

    private var bidFeedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LocalizationManager.shared.localized("auction_bid_history"))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color(hex: 0x3C2415))
                .padding(.horizontal, 16)

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(bidEvents.reversed()) { event in
                            bidEventRow(event)
                                .id(event.id)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .top).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .frame(maxHeight: 200)
                .onChange(of: bidAnimationId) { newId in
                    if let id = newId {
                        withAnimation {
                            proxy.scrollTo(id, anchor: .top)
                        }
                    }
                }
            }
        }
    }

    private func bidEventRow(_ event: BidEvent) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color(hex: 0xFF6B35).opacity(0.12))
                .frame(width: 32, height: 32)
                .overlay(
                    Text(String(event.npcName.prefix(1)))
                        .font(.caption.weight(.bold))
                        .foregroundColor(Color(hex: 0xFF6B35))
                )

            Text(event.npcName)
                .font(.caption.weight(.medium))
                .foregroundColor(Color(hex: 0x3C2415))

            Spacer()

            Text("\(event.amount)G")
                .font(.caption.weight(.bold))
                .foregroundColor(Color(hex: 0xFFD700))
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
        )
    }

    // MARK: - Live Auction Logic

    private func startLiveAuction() {
        timer?.invalidate()
        bidEvents = []
        isComplete = false
        highBidder = ""
        bidAnimationId = nil
        currentHighBid = listing.minBid

        let events = result.bidEvents
        let totalDuration = 30

        // If auction window already elapsed (re-opened after close), show completed immediately
        let secondsRemaining = Int(listing.expiresAt.timeIntervalSinceNow)
        if secondsRemaining <= 0 {
            bidEvents = events
            if let last = events.last {
                currentHighBid = last.amount
                highBidder = last.npcName
            }
            completeAuction()
            return
        }

        timeRemaining = min(secondsRemaining, totalDuration)
        let elapsed = totalDuration - timeRemaining
        let intervalPerBid = events.isEmpty ? 1.0 : Double(totalDuration) / Double(events.count + 1)

        // Show events that should have already occurred (catch-up on re-open)
        var eventIndex = 0
        for (i, event) in events.enumerated() {
            let expectedTime = Int(intervalPerBid * Double(i + 1))
            if elapsed >= expectedTime {
                bidEvents.append(event)
                currentHighBid = event.amount
                highBidder = event.npcName
                eventIndex = i + 1
            }
        }

        let liveTimer = Timer(timeInterval: 1.0, repeats: true) { t in
            timeRemaining -= 1
            let currentElapsed = totalDuration - timeRemaining
            let expectedBidTime = Int(intervalPerBid * Double(eventIndex + 1))
            if eventIndex < events.count && currentElapsed >= expectedBidTime {
                let event = events[eventIndex]
                withAnimation(.spring(response: 0.3)) {
                    bidEvents.append(event)
                    currentHighBid = event.amount
                    highBidder = event.npcName
                    bidAnimationId = event.id
                }
                HapticManager.shared.impact(.light)
                eventIndex += 1
            }

            if timeRemaining <= 0 {
                t.invalidate()
                while eventIndex < events.count {
                    let event = events[eventIndex]
                    withAnimation(.spring(response: 0.3)) {
                        bidEvents.append(event)
                        currentHighBid = event.amount
                        highBidder = event.npcName
                    }
                    eventIndex += 1
                }
                completeAuction()
            }
        }
        RunLoop.main.add(liveTimer, forMode: .common)
        timer = liveTimer
    }

    private func completeAuction() {
        withAnimation(.spring(response: 0.4)) {
            isComplete = true
        }
        HapticManager.shared.notification(.success)
    }
}
