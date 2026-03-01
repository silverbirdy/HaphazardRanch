import SwiftUI

struct ListAnimalView: View {
    @EnvironmentObject var auctionViewModel: AuctionViewModel
    @EnvironmentObject var farmViewModel: FarmViewModel
    @EnvironmentObject var bestiaryViewModel: BestiaryViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedAnimal: Animal?
    @State private var startingPrice = ""
    @State private var showLiveAuction = false
    @State private var pendingListing: AuctionListing?
    @State private var pendingResult: AuctionSimulationResult?
    @State private var showStartFailureAlert = false
    @State private var startFailureMessage = ""

    private var sellableAnimals: [Animal] {
        auctionViewModel.fetchSellableAnimals()
    }

    private var defaultPrice: Int {
        guard let animal = selectedAnimal else { return 0 }
        return InstantSellEngine.shared.suggestedMinBid(animal: animal)
    }

    private var bidAmount: Int {
        Int(startingPrice) ?? defaultPrice
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Animal selector
                    animalSelector

                    if selectedAnimal != nil {
                        // Starting price
                        priceSection

                        // Commission info
                        commissionInfo

                        // Warning
                        warningBanner

                        // Start button
                        startButton
                    }
                }
                .padding(16)
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(LocalizationManager.shared.localized("auction_list_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizationManager.shared.localized("btn_cancel")) { dismiss() }
                }
            }
        }
        .alert(
            LocalizationManager.shared.localized("auction_start_failed_title"),
            isPresented: $showStartFailureAlert
        ) {
            Button(LocalizationManager.shared.localized("btn_ok"), role: .cancel) {}
        } message: {
            Text(startFailureMessage)
        }
    }

    // MARK: - Animal Selector

    private var animalSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LocalizationManager.shared.localized("auction_select_animal"))
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color(hex: 0x8B7355))

            if sellableAnimals.isEmpty {
                Text(LocalizationManager.shared.localized("picker_no_adults"))
                    .font(.subheadline)
                    .foregroundColor(Color(hex: 0xA0A0A0))
                    .padding(.vertical, 20)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(sellableAnimals) { animal in
                            animalChip(animal)
                        }
                    }
                }
            }
        }
    }

    private func animalChip(_ animal: Animal) -> some View {
        let speciesName = SpeciesNameResolver.displayName(for: animal)
        let isSelected = selectedAnimal?.id == animal.id

        return Button {
            selectedAnimal = animal
            startingPrice = "\(InstantSellEngine.shared.suggestedMinBid(animal: animal))"
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(colorForGrade(animal.grade).opacity(0.08))
                        .frame(width: 48, height: 48)

                    PixelSpriteView(animal: animal, frameSize: 36)
                }

                Text(speciesName)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                    .lineLimit(1)

                HStack(spacing: 1) {
                    ForEach(0..<animal.grade.stars, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 6))
                            .foregroundColor(colorForGrade(animal.grade))
                    }
                }
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color(hex: 0xFF6B35) : Color.clear, lineWidth: 2)
            )
        }
    }

    // MARK: - Price Section

    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LocalizationManager.shared.localized("auction_starting_price"))
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color(hex: 0x8B7355))

            HStack {
                Image(systemName: "dollarsign.circle.fill")
                    .foregroundColor(Color(hex: 0xFFD700))

                TextField("Price", text: $startingPrice)
                    .keyboardType(.numberPad)
                    .font(.title3.bold())
                    .foregroundColor(Color(hex: 0x3C2415))

                Text("G")
                    .font(.title3.bold())
                    .foregroundColor(Color(hex: 0x8B7355))
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
            )

            if let animal = selectedAnimal {
                let recommended = InstantSellEngine.shared.suggestedMinBid(animal: animal)
                Text(LocalizationManager.shared.localized("auction_recommended")
                    .replacingOccurrences(of: "{price}", with: "\(recommended)"))
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
            }
        }
    }

    // MARK: - Commission Info

    private var commissionInfo: some View {
        let bestiaryCompletion = bestiaryViewModel.totalCount > 0 ? Double(bestiaryViewModel.discoveredCount) / Double(bestiaryViewModel.totalCount) : 0.0
        let rate = EconomyManager.shared.commissionRate(bestiaryCompletion: bestiaryCompletion)
        let ratePercent = Int(rate * 100)

        return HStack(spacing: 8) {
            Image(systemName: "percent")
                .foregroundColor(Color(hex: 0x5C6BC0))
            Text(LocalizationManager.shared.localized("auction_commission"))
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))
            Spacer()
            if bestiaryCompletion >= 0.5 {
                Text(String(format: LocalizationManager.shared.localized("auction_vip_rate"), ratePercent))
                    .font(.caption.weight(.bold))
                    .foregroundColor(Color(hex: 0x4CAF50))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color(hex: 0x4CAF50).opacity(0.12)))
            } else {
                Text("\(ratePercent)%")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(Color(hex: 0x8B7355))
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(hex: 0x5C6BC0).opacity(0.06))
        )
    }

    // MARK: - Warning

    private var warningBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Color(hex: 0xFF9800))
            Text(LocalizationManager.shared.localized("auction_unavailable_warning"))
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(hex: 0xFF9800).opacity(0.08))
        )
    }

    // MARK: - Start Button

    private var startButton: some View {
        Button {
            guard let animal = selectedAnimal, bidAmount > 0 else { return }
            if let (listing, result) = auctionViewModel.listAnimal(animal, minBid: bidAmount) {
                pendingListing = listing
                pendingResult = result
                farmViewModel.fetchAnimals()
                HapticManager.shared.impact(.medium)
                showLiveAuction = true
            } else {
                // Real failure case (e.g. persistence failure), not a no-bid scenario.
                startFailureMessage = LocalizationManager.shared.localized("auction_start_failed_generic")
                showStartFailureAlert = true
                farmViewModel.fetchAnimals()
                auctionViewModel.loadListings()
            }
        } label: {
            Text(LocalizationManager.shared.localized("auction_start_btn"))
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(selectedAnimal != nil ? Color(hex: 0xFF6B35) : Color.gray.opacity(0.4))
                )
        }
        .disabled(selectedAnimal == nil || bidAmount <= 0)
        .fullScreenCover(isPresented: $showLiveAuction) {
            if let animal = selectedAnimal,
               let listing = pendingListing,
               let result = pendingResult {
                LiveAuctionView(
                    animal: animal,
                    listing: listing,
                    result: result
                ) { completedListing in
                    auctionViewModel.collectResult(completedListing)
                    farmViewModel.fetchAnimals()
                    auctionViewModel.loadListings()
                    showLiveAuction = false
                    dismiss()
                }
            }
        }
    }

    private func colorForGrade(_ grade: AnimalGrade) -> Color {
        grade.color
    }
}
