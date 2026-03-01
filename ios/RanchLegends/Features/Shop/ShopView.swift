import CoreData
import SwiftUI

struct ShopView: View {
    @EnvironmentObject var economyManager: EconomyManager
    @EnvironmentObject var farmViewModel: FarmViewModel

    @StateObject private var viewModel = ShopViewModel()
    @StateObject private var adManager = AdMobManager.shared

    // Animals tab is primary and shown first on entry.
    @State private var selectedTab = 0
    @State private var showPurchaseConfirm = false
    @State private var purchaseMessage = ""
    @State private var now = Date()

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                goldBanner

                Picker("", selection: $selectedTab) {
                    Text(LocalizationManager.shared.localized("shop_animals_tab")).tag(0)
                    Text(LocalizationManager.shared.localized("shop_tab_items")).tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                if selectedTab == 0 {
                    animalsTab
                } else {
                    itemsTab
                }
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(LocalizationManager.shared.localized("shop_title"))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                economyManager.refresh()
                viewModel.refreshIfNeeded()
            }
            .onReceive(NotificationCenter.default.publisher(for: .openShopAnimalsTab)) { _ in
                selectedTab = 0
            }
            .onChange(of: selectedTab) { tab in
                if tab == 0 {
                    now = Date()
                    viewModel.refreshIfNeeded()
                }
            }
            .onReceive(timer) { date in
                // Run per-second countdown/refresh only while Animals tab is visible.
                if selectedTab == 0 {
                    now = date
                    viewModel.refreshIfNeeded()
                }
            }
            .alert(purchaseMessage, isPresented: $showPurchaseConfirm) {
                Button(LocalizationManager.shared.localized("btn_ok")) { purchaseMessage = "" }
            }
        }
    }

    // MARK: - Gold Banner

    private var goldBanner: some View {
        HStack {
            Image(systemName: "dollarsign.circle.fill")
                .font(.title3)
                .foregroundColor(Color(hex: 0xFFD700))

            Text("\(economyManager.goldBalance)G")
                .font(.title3.bold())
                .foregroundColor(Color(hex: 0x3C2415))
                .contentTransition(.numericText())

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.white.shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1))
    }

    // MARK: - Items Tab

    private var itemsTab: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                adRewardSection

                // Mystery Boxes
                sectionHeader(LocalizationManager.shared.localized("shop_section_mystery_boxes"))
                ForEach(ShopViewModel.mysteryBoxes) { box in
                    mysteryBoxCell(box)
                }

                // Breeding items
                let shopItems = ItemRegistry.shared.allItems().filter { $0.shopPriceGold > 0 }

                if !shopItems.isEmpty {
                    let grouped = Dictionary(grouping: shopItems) { $0.itemType }
                    ForEach(Array(grouped.keys.sorted(by: { $0.rawValue < $1.rawValue })), id: \.self) { type in
                        if let items = grouped[type] {
                            sectionHeader(type.displayName)
                            ForEach(items) { item in
                                itemCell(item)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    // MARK: - Mystery Box Cell

    private func mysteryBoxCell(_ box: MysteryBox) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(box.tierGradient)
                    .frame(width: 48, height: 48)
                Image(systemName: "shippingbox.fill")
                    .font(.title3)
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(box.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(Color(hex: 0x3C2415))
                Text(box.description)
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
            }

            Spacer()

            Button {
                openMysteryBox(box)
            } label: {
                HStack(spacing: 2) {
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.caption)
                        .foregroundColor(Color(hex: 0xFFD700))
                    Text(box.price.formatted())
                        .font(.subheadline.weight(.bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(economyManager.canAfford(box.price)
                              ? box.tierColor
                              : Color.gray.opacity(0.4))
                )
            }
            .disabled(!economyManager.canAfford(box.price))
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(box.tierColor.opacity(0.4), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }

    // MARK: - Item Cell

    private func itemCell(_ item: Item) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(iconColor(for: item.itemType).opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: iconName(for: item.itemType))
                    .font(.title3)
                    .foregroundColor(iconColor(for: item.itemType))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                Text(item.effect)
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
                    .lineLimit(2)
            }

            Spacer()

            Button {
                buyItem(item)
            } label: {
                HStack(spacing: 2) {
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.caption)
                        .foregroundColor(Color(hex: 0xFFD700))
                    Text("\(item.shopPriceGold)")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(economyManager.canAfford(item.shopPriceGold)
                              ? Color(hex: 0xFF6B35)
                              : Color.gray.opacity(0.4))
                )
            }
            .disabled(!economyManager.canAfford(item.shopPriceGold))
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }

    // MARK: - Animals Tab

    private var animalsTab: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                // Refresh countdown header
                refreshCountdownBanner

                if viewModel.shopAnimals.isEmpty {
                    Text(LocalizationManager.shared.localized("shop_empty_state"))
                        .font(.subheadline)
                        .foregroundColor(Color(hex: 0x8B7355))
                        .padding(.vertical, 40)
                } else {
                    sectionHeader(LocalizationManager.shared.localized("shop_section_todays_animals"))
                    ForEach(viewModel.shopAnimals) { species in
                        animalShopCell(species)
                    }
                }
            }
            .padding(16)
        }
    }

    private var refreshCountdownBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.subheadline)
                .foregroundColor(Color(hex: 0xFF6B35))
            Text(String(format: LocalizationManager.shared.localized("shop_refresh_countdown"), countdownText(to: viewModel.nextRefreshDate, from: now)))
                .font(.caption.weight(.semibold))
                .foregroundColor(Color(hex: 0x8B7355))
            Spacer()
            Text(String(format: LocalizationManager.shared.localized("shop_slots_count"), 3))
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(hex: 0xFF6B35).opacity(0.07))
        )
    }

    private func animalShopCell(_ species: AnimalSpecies) -> some View {
        let price = viewModel.shopPrice(for: species)
        let sold  = viewModel.isSoldOut(speciesId: species.id)

        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(colorForGrade(species.grade).opacity(sold ? 0.04 : 0.08))
                    .frame(width: 48, height: 48)
                PixelSpriteView(speciesId: species.id, frameSize: 36)
                    .opacity(sold ? 0.35 : 1.0)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(species.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(sold ? Color(hex: 0xBBBBBB) : Color(hex: 0x3C2415))
                    HStack(spacing: 1) {
                        ForEach(0..<species.grade.stars, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.system(size: 6))
                                .foregroundColor(colorForGrade(species.grade).opacity(sold ? 0.3 : 1.0))
                        }
                    }
                }
                Text(species.family.rawValue.capitalized)
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
            }

            Spacer()

            if sold {
                Text(LocalizationManager.shared.localized("shop_sold"))
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(Color(hex: 0xBBBBBB))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.1)))
            } else {
                Button {
                    buyAnimal(species)
                } label: {
                    HStack(spacing: 2) {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.caption)
                            .foregroundColor(Color(hex: 0xFFD700))
                        Text(price.formatted())
                            .font(.subheadline.weight(.bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(economyManager.canAfford(price)
                                  ? Color(hex: 0x4ECDC4)
                                  : Color.gray.opacity(0.4))
                    )
                }
                .disabled(!economyManager.canAfford(price))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(sold ? 0.6 : 1.0))
                .shadow(color: .black.opacity(sold ? 0.02 : 0.05), radius: 2, x: 0, y: 1)
        )
    }

    // MARK: - Ad Reward Section

    private var adRewardSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "play.rectangle.fill")
                .font(.title2)
                .foregroundColor(Color(hex: 0x4CAF50))

            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizationManager.shared.localized("shop_watch_ad"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                Text(LocalizationManager.shared.localized("shop_watch_ad_desc"))
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
            }

            Spacer()

            Button {
                adManager.presentRewarded { success in
                    if success { grantRandomUtilityItem() }
                }
            } label: {
                Text(LocalizationManager.shared.localized("shop_watch_btn"))
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x4CAF50)))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: 0x4CAF50).opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0x4CAF50).opacity(0.3), lineWidth: 1))
        )
    }

    private func grantRandomUtilityItem() {
        let utilityItems = ItemRegistry.shared.allItems().filter { $0.itemType == .utility }
        guard let randomItem = utilityItems.randomElement() else { return }
        let ctx = CoreDataStack.shared.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.predicate = NSPredicate(format: "id == %@", randomItem.id)
        request.fetchLimit = 1
        if let entity = try? ctx.fetch(request).first {
            entity.quantity += 1
            CoreDataStack.shared.save(context: ctx)
        }
        purchaseMessage = String(format: LocalizationManager.shared.localized("shop_ad_reward_result"), randomItem.name)
        showPurchaseConfirm = true
    }

    // MARK: - Actions

    private func buyItem(_ item: Item) {
        guard economyManager.deductGold(item.shopPriceGold, reason: .shopPurchase) else {
            purchaseMessage = LocalizationManager.shared.localized("err_no_gold")
            showPurchaseConfirm = true
            return
        }
        let ctx = CoreDataStack.shared.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.predicate = NSPredicate(format: "id == %@", item.id)
        request.fetchLimit = 1
        if let entity = try? ctx.fetch(request).first {
            entity.quantity += 1
            CoreDataStack.shared.save(context: ctx)
        }
        HapticManager.shared.impact(.medium)
        purchaseMessage = LocalizationManager.shared.localized("purchase_success")
        showPurchaseConfirm = true
    }

    private func buyAnimal(_ species: AnimalSpecies) {
        let price = viewModel.shopPrice(for: species)
        guard economyManager.deductGold(price, reason: .shopPurchase) else {
            purchaseMessage = LocalizationManager.shared.localized("err_no_gold")
            showPurchaseConfirm = true
            return
        }
        let animal = Animal(
            id: UUID(),
            speciesId: species.id,
            name: species.name,
            grade: species.grade,
            size: .normal,
            colorVariant: .normal,
            level: 1,
            happiness: 50,
            stamina: 100,
            bond: 0,
            growthStage: .adult,
            parentAId: nil,
            parentBId: nil,
            itemUsedId: nil,
            generation: 0,
            lineageDepth: 0,
            variantGene: nil,
            purityScore: 1.0,
            discoveredAt: Date(),
            isOnMarketplace: false
        )
        AnimalRepository().save(animal: animal)
        viewModel.markPurchased(speciesId: species.id)
        farmViewModel.fetchAnimals()
        HapticManager.shared.impact(.medium)
        purchaseMessage = String(format: LocalizationManager.shared.localized("shop_animal_joined"), species.name)
        showPurchaseConfirm = true
    }

    private func openMysteryBox(_ box: MysteryBox) {
        guard economyManager.deductGold(box.price, reason: .shopPurchase) else {
            purchaseMessage = LocalizationManager.shared.localized("err_no_gold")
            showPurchaseConfirm = true
            return
        }
        let result = viewModel.openBox(box, farmViewModel: farmViewModel)
        HapticManager.shared.impact(.heavy)
        purchaseMessage = result
        showPurchaseConfirm = true
    }

    // MARK: - Helpers

    private func countdownText(to target: Date, from current: Date) -> String {
        let secs = max(0, Int(target.timeIntervalSince(current)))
        let h = secs / 3600
        let m = (secs % 3600) / 60
        let s = secs % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))
            Spacer()
        }
        .padding(.top, 8)
    }

    private func colorForGrade(_ grade: AnimalGrade) -> Color { grade.color }

    private func iconName(for type: ItemType) -> String {
        switch type {
        case .elementStone: return "flame.fill"
        case .fantasyCatalyst: return "wand.and.stars"
        case .prehistoricCatalyst: return "leaf.fill"
        case .colorVariant: return "paintpalette.fill"
        case .size: return "arrow.up.and.down.circle.fill"
        case .utility: return "wrench.and.screwdriver.fill"
        case .premium: return "star.circle.fill"
        }
    }

    private func iconColor(for type: ItemType) -> Color {
        switch type {
        case .elementStone: return Color(hex: 0xFF6B35)
        case .fantasyCatalyst: return Color(hex: 0x9C27B0)
        case .prehistoricCatalyst: return Color(hex: 0x8D6E63)
        case .colorVariant: return Color(hex: 0xE91E63)
        case .size: return Color(hex: 0x2196F3)
        case .utility: return Color(hex: 0x4CAF50)
        case .premium: return Color(hex: 0xFFD700)
        }
    }
}

// MARK: - ItemType Display Extension

private extension ItemType {
    var displayName: String {
        let lm = LocalizationManager.shared
        switch self {
        case .elementStone: return lm.localized("item_type_element_stone")
        case .fantasyCatalyst: return lm.localized("item_type_fantasy_catalyst")
        case .prehistoricCatalyst: return lm.localized("item_type_prehistoric_catalyst")
        case .colorVariant: return lm.localized("item_type_color_variant")
        case .size: return lm.localized("item_type_size")
        case .utility: return lm.localized("item_type_utility")
        case .premium: return lm.localized("item_type_premium")
        }
    }
}
