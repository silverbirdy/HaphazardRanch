import SwiftUI

struct AuctionResultView: View {
    let listing: AuctionListing
    @EnvironmentObject var auctionViewModel: AuctionViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var adManager = AdMobManager.shared

    @State private var visibleBids: [BidEvent] = []
    @State private var simulationDone = false
    @State private var collected = false
    @State private var displayedPrice: Int = 0
    @State private var priceCountUpTimer: Timer?

    private var animal: Animal? {
        auctionViewModel.animalForListing(listing)
    }

    private var speciesName: String {
        let speciesId = animal?.speciesId ?? listing.speciesId
        return SpeciesNameResolver.displayName(for: speciesId, nickname: animal?.nickname, individualName: animal?.name)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Animal info header
                    animalHeader

                    // Bid feed
                    bidFeed

                    // Final result (shown after simulation)
                    if simulationDone {
                        finalResult
                    }
                }
                .padding(16)
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(LocalizationManager.shared.localized("auction_detail_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizationManager.shared.localized("btn_close")) { dismiss() }
                }
            }
            .onAppear {
                startSimulationIfNeeded()
            }
            .onDisappear {
                priceCountUpTimer?.invalidate()
                priceCountUpTimer = nil
            }
        }
    }

    // MARK: - Animal Header

    private var animalHeader: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorForGrade(animal?.grade ?? .common).opacity(0.1))
                    .frame(width: 64, height: 64)

                if let a = animal {
                    PixelSpriteView(animal: a, frameSize: 48)
                } else {
                    PixelSpriteView(speciesId: listing.speciesId, frameSize: 48)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(speciesName)
                    .font(.title3.weight(.bold))
                    .foregroundColor(Color(hex: 0x3C2415))

                if let animal = animal {
                    HStack(spacing: 1) {
                        ForEach(0..<animal.grade.stars, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.system(size: 8))
                                .foregroundColor(colorForGrade(animal.grade))
                        }
                    }
                }

                Text(String(format: LocalizationManager.shared.localized("auction_starting_bid"), listing.minBid))
                    .font(.subheadline)
                    .foregroundColor(Color(hex: 0x8B7355))
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        )
    }

    // MARK: - Bid Feed

    private var bidFeed: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "list.bullet")
                    .foregroundColor(Color(hex: 0x5C6BC0))
                Text(LocalizationManager.shared.localized("auction_bid_history"))
                    .font(.headline)
                    .foregroundColor(Color(hex: 0x3C2415))
                Spacer()
            }
            .padding(.bottom, 8)

            if visibleBids.isEmpty && !simulationDone {
                HStack {
                    ProgressView()
                        .tint(Color(hex: 0xFF6B35))
                    Text(LocalizationManager.shared.localized("auction_waiting_bids"))
                        .font(.subheadline)
                        .foregroundColor(Color(hex: 0x8B7355))
                }
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity)
            } else {
                ForEach(Array(visibleBids.enumerated()), id: \.element.id) { index, event in
                    bidRow(event, index: index)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .opacity
                        ))
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        )
    }

    private func bidRow(_ event: BidEvent, index: Int) -> some View {
        let isLast = index == visibleBids.count - 1 && simulationDone

        return HStack(spacing: 10) {
            Circle()
                .fill(isLast ? Color(hex: 0xFFD700) : Color(hex: 0xFF6B35).opacity(0.7))
                .frame(width: 8, height: 8)

            Text(event.npcName)
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color(hex: 0x3C2415))

            Spacer()

            Text("\(event.amount)G")
                .font(.subheadline.weight(.bold))
                .foregroundColor(isLast ? Color(hex: 0xFFD700) : Color(hex: 0xFF6B35))
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
        .background(isLast ? Color(hex: 0xFFD700).opacity(0.06) : Color.clear)
        .cornerRadius(6)
    }

    // MARK: - Final Result

    private var finalResult: some View {
        VStack(spacing: 16) {
            // Winner announcement
            Text(listing.npcWinnerId ?? "NPC")
                .font(.title2.weight(.bold))
                .foregroundColor(Color(hex: 0x3C2415))

            Text(LocalizationManager.shared.localized("auction_winner_announced"))
                .font(.subheadline)
                .foregroundColor(Color(hex: 0x8B7355))

            // Final price with count-up animation
            let price = listing.finalPrice
            HStack(spacing: 4) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.title)
                    .foregroundColor(Color(hex: 0xFFD700))

                Text("\(displayedPrice)G")
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(Color(hex: 0xFFD700))
                    .contentTransition(.numericText())
            }
            .onAppear {
                startPriceCountUp(target: price)
            }

            // Collect button
            if listing.status == .sold && !collected {
                let commission = auctionViewModel.commissionForSalePrice(price)
                let net = price - commission

                VStack(spacing: 4) {
                    Button {
                        auctionViewModel.collectResult(listing)
                        collected = true
                        HapticManager.shared.notification(.success)
                        adManager.presentInterstitialIfReady()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            dismiss()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "dollarsign.circle.fill")
                            Text(String(format: LocalizationManager.shared.localized("auction_collect_gold"), net))
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x4CAF50)))
                    }

                    if commission > 0 {
                        Text(String(format: LocalizationManager.shared.localized("auction_fee_label"), commission))
                            .font(.caption)
                            .foregroundColor(Color(hex: 0x8B7355))
                    }
                }
            } else if listing.status != .sold || collected {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color(hex: 0x4CAF50))
                    Text(LocalizationManager.shared.localized("auction_collected"))
                        .font(.headline)
                        .foregroundColor(Color(hex: 0x4CAF50))
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color(hex: 0xFFD700).opacity(0.2), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(hex: 0xFFD700).opacity(0.4), lineWidth: 2)
        )
    }

    // MARK: - Reveal

    private func startSimulationIfNeeded() {
        guard visibleBids.isEmpty else { return }

        let bids = listing.bidEvents
        if bids.isEmpty {
            simulationDone = true
            return
        }

        // Staggered reveal of stored bid events
        for (i, bid) in bids.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.08) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    visibleBids.append(bid)
                }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(bids.count) * 0.08 + 0.2) {
            withAnimation(.easeInOut(duration: 0.4)) {
                simulationDone = true
            }
        }
    }

    private func startPriceCountUp(target: Int) {
        let steps = 20
        let increment = max(target / steps, 1)
        var current = 0
        priceCountUpTimer?.invalidate()
        priceCountUpTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            current += increment
            if current >= target {
                current = target
                timer.invalidate()
                Task { @MainActor in
                    HapticManager.shared.notification(.success)
                    SoundManager.shared.play(.goldCoin)
                }
            }
            Task { @MainActor in
                withAnimation(.easeOut(duration: 0.05)) {
                    displayedPrice = current
                }
            }
        }
    }

    private func colorForGrade(_ grade: AnimalGrade) -> Color {
        switch grade {
        case .common: return Color(hex: 0xA0A0A0)
        case .uncommon: return Color(hex: 0x4CAF50)
        case .rare: return Color(hex: 0x2196F3)
        case .epic: return Color(hex: 0x9C27B0)
        case .legendary: return Color(hex: 0xFFD700)
        }
    }
}
