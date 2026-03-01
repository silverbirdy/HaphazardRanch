import SwiftUI

struct AuctionHouseView: View {
    @EnvironmentObject var auctionViewModel: AuctionViewModel
    @EnvironmentObject var economyManager: EconomyManager
    @EnvironmentObject var farmViewModel: FarmViewModel
    @EnvironmentObject var bestiaryViewModel: BestiaryViewModel

    @State private var showInstantSellConfirm: Animal?
    @State private var instantSellPrice = 0
    @State private var showListAnimal = false
    @State private var selectedResultListing: AuctionListing?

    private var activeListings: [AuctionListing] {
        auctionViewModel.myListings.filter { $0.status == .active }
    }

    private var pendingCollectListings: [AuctionListing] {
        auctionViewModel.myListings.filter { $0.status == .sold }
    }

    private func formatGold(_ amount: Int) -> String {
        if amount >= 1_000_000 {
            return String(format: "%.1fMG", Double(amount) / 1_000_000.0)
        } else if amount >= 10_000 {
            return String(format: "%.1fKG", Double(amount) / 1_000.0)
        }
        return "\(amount)G"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                goldBanner
                actionBar
                ScrollView {
                    LazyVStack(spacing: 16) {
                        instantSellSection
                        auctionSection
                        historySection
                    }
                    .padding(16)
                    .padding(.bottom, 16)
                }
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(LocalizationManager.shared.localized("auction_title"))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                auctionViewModel.loadListings()
                economyManager.refresh()
                bestiaryViewModel.loadEntries()
            }
            .sheet(isPresented: $showListAnimal) {
                ListAnimalView()
                    .environmentObject(auctionViewModel)
                    .environmentObject(farmViewModel)
                    .environmentObject(bestiaryViewModel)
            }
            .sheet(item: $selectedResultListing) { listing in
                AuctionResultView(listing: listing)
                    .environmentObject(auctionViewModel)
            }
            .alert(LocalizationManager.shared.localized("auction_instant_sell_title"), isPresented: Binding(
                get: { showInstantSellConfirm != nil },
                set: { if !$0 { showInstantSellConfirm = nil } }
            )) {
                Button(LocalizationManager.shared.localized("btn_cancel"), role: .cancel) {}
                Button(String(format: LocalizationManager.shared.localized("auction_sell_for_price"), instantSellPrice)) {
                    if let animal = showInstantSellConfirm {
                        auctionViewModel.instantSell(animal)
                        farmViewModel.fetchAnimals()
                        auctionViewModel.loadListings()
                        economyManager.refresh()
                    }
                }
            } message: {
                if let animal = showInstantSellConfirm {
                    let name = SpeciesNameResolver.displayName(for: animal)
                    Text(String(format: LocalizationManager.shared.localized("auction_sell_confirm_msg"), name, instantSellPrice))
                }
            }
        }
    }

    private var goldBanner: some View {
        HStack {
            Image(systemName: "dollarsign.circle.fill")
                .font(.title3)
                .foregroundColor(Color(hex: 0xFFD700))

            Text(formatGold(economyManager.goldBalance))
                .font(.title3.bold())
                .foregroundColor(Color(hex: 0x3C2415))
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.white.shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1))
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            Button {
                showListAnimal = true
            } label: {
                Label(LocalizationManager.shared.localized("auction_list_btn"), systemImage: "hammer.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0xFF6B35)))
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var instantSellSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle(LocalizationManager.shared.localized("auction_instant_sell_title"))
            let sellableAnimals = auctionViewModel.fetchSellableAnimals()
            if sellableAnimals.isEmpty {
                emptyState(icon: "cart", text: LocalizationManager.shared.localized("auction_no_animals"))
            } else {
                ForEach(sellableAnimals) { animal in
                    instantSellCell(animal)
                }
            }
        }
    }

    private var auctionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle(LocalizationManager.shared.localized("auction_my_listings"))

            if activeListings.isEmpty && pendingCollectListings.isEmpty {
                emptyState(icon: "tray", text: LocalizationManager.shared.localized("auction_history_empty"))
            } else {
                ForEach(activeListings) { listing in
                    listingCell(listing: listing, showCollect: false)
                }
                ForEach(pendingCollectListings) { listing in
                    listingCell(listing: listing, showCollect: true)
                }
            }
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle(LocalizationManager.shared.localized("auction_history"))
            if auctionViewModel.historyListings.isEmpty {
                emptyState(icon: "clock.arrow.circlepath", text: LocalizationManager.shared.localized("auction_history_empty"))
            } else {
                ForEach(auctionViewModel.historyListings.prefix(20)) { listing in
                    historyCell(listing)
                }
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundColor(Color(hex: 0x3C2415))
    }

    private func listingCell(listing: AuctionListing, showCollect: Bool) -> some View {
        let speciesName = SpeciesNameResolver.displayName(for: listing.speciesId)
        let statusKey = switch listing.status {
        case .active: "auction_status_active"
        case .sold: "auction_status_sold"
        case .cancelled: "auction_status_cancelled"
        case .expired: "auction_status_expired"
        case .collected: "auction_status_sold"
        }

        return HStack(spacing: 10) {
            PixelSpriteView(speciesId: listing.speciesId, frameSize: 34)
            VStack(alignment: .leading, spacing: 4) {
                Text(speciesName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))

                Text(LocalizationManager.shared.localized(statusKey))
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
            }
            Spacer()

            if showCollect {
                HStack(spacing: 6) {
                    Button(LocalizationManager.shared.localized("auction_detail_title")) {
                        selectedResultListing = listing
                    }
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x5C6BC0)))

                    Button(LocalizationManager.shared.localized("auction_collect_btn")) {
                        auctionViewModel.collectResult(listing)
                        farmViewModel.fetchAnimals()
                        auctionViewModel.loadListings()
                        economyManager.refresh()
                    }
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x4CAF50)))
                }
            } else if listing.status == .active {
                Button(LocalizationManager.shared.localized("btn_cancel")) {
                    auctionViewModel.cancelListing(listing)
                    farmViewModel.fetchAnimals()
                }
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0xA0A0A0)))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 3, x: 0, y: 1)
        )
    }

    private func historyCell(_ listing: AuctionListing) -> some View {
        let speciesName = SpeciesNameResolver.displayName(for: listing.speciesId)
        return HStack(spacing: 10) {
            PixelSpriteView(speciesId: listing.speciesId, frameSize: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(speciesName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                if let winner = listing.npcWinnerId {
                    Text(String(format: LocalizationManager.shared.localized("auction_history_winner"), winner))
                        .font(.caption)
                        .foregroundColor(Color(hex: 0x8B7355))
                }
            }
            Spacer()
            Text("\(listing.finalPrice)G")
                .font(.subheadline.weight(.bold))
                .foregroundColor(Color(hex: 0xFFD700))
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            selectedResultListing = listing
        }
    }

    private func instantSellCell(_ animal: Animal) -> some View {
        let speciesName = SpeciesNameResolver.displayName(for: animal)
        let price = auctionViewModel.instantSellPrice(for: animal)

        return HStack(spacing: 12) {
            animalIcon(speciesId: animal.speciesId, grade: animal.grade)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(speciesName)
                        .font(.headline)
                        .foregroundColor(Color(hex: 0x3C2415))
                    gradeBadge(animal.grade)
                }

                Text(String(format: LocalizationManager.shared.localized("auction_instant_sell_label"), price))
                    .font(.subheadline)
                    .foregroundColor(Color(hex: 0xFFD700))
            }

            Spacer()

            Button {
                instantSellPrice = price
                showInstantSellConfirm = animal
            } label: {
                Text(LocalizationManager.shared.localized("auction_sell_btn"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x4ECDC4)))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 3, x: 0, y: 1)
        )
    }

    private func animalIcon(speciesId: String, grade: AnimalGrade) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(colorForGrade(grade).opacity(0.08))
                .frame(width: 48, height: 48)

            PixelSpriteView(speciesId: speciesId, frameSize: 36)
        }
    }

    private func gradeBadge(_ grade: AnimalGrade) -> some View {
        HStack(spacing: 1) {
            ForEach(0..<grade.stars, id: \.self) { _ in
                Image(systemName: "star.fill")
                    .font(.system(size: 7))
                    .foregroundColor(colorForGrade(grade))
            }
        }
    }

    private func emptyState(icon: String, text: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(Color(hex: 0xC4B5A0))
            Text(text)
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.65))
        )
    }

    private func colorForGrade(_ grade: AnimalGrade) -> Color {
        grade.color
    }
}
