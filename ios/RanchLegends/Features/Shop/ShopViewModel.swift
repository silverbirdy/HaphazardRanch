import CoreData
import Foundation
import SwiftUI

// MARK: - Mystery Box

struct MysteryBox: Identifiable {
    enum Tier { case bronze, silver, gold }

    let id: String
    let name: String
    let description: String
    let price: Int
    let tier: Tier

    var tierColor: Color {
        switch tier {
        case .bronze: return Color(hex: 0xCD7F32)
        case .silver: return Color(hex: 0xC0C0C0)
        case .gold:   return Color(hex: 0xFFD700)
        }
    }

    var tierGradient: LinearGradient {
        switch tier {
        case .bronze:
            return LinearGradient(colors: [Color(hex: 0xCD7F32), Color(hex: 0xA0522D)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .silver:
            return LinearGradient(colors: [Color(hex: 0xC0C0C0), Color(hex: 0x808080)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .gold:
            return LinearGradient(colors: [Color(hex: 0xFFD700), Color(hex: 0xFFA500)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

// MARK: - ShopViewModel

@MainActor
final class ShopViewModel: ObservableObject {

    @Published private(set) var shopAnimals: [AnimalSpecies] = []
    @Published private(set) var nextRefreshDate: Date = Date()
    @Published private(set) var purchasedAnimalIds: Set<String> = []

    private let animalsKey   = "com.ranchlegends.shop.animalIds"
    private let refreshKey   = "com.ranchlegends.shop.refreshDate"
    private let purchasedKey = "com.ranchlegends.shop.purchasedIds"

    static let mysteryBoxes: [MysteryBox] = [
        MysteryBox(id: "bronze_box", name: "Bronze Box",
                   description: "Common animal or utility item",
                   price: 800, tier: .bronze),
        MysteryBox(id: "silver_box", name: "Silver Box",
                   description: "Uncommon animal or element stone",
                   price: 3_000, tier: .silver),
        MysteryBox(id: "gold_box", name: "Gold Box",
                   description: "Rare — Uncommon/Rare animal or catalyst",
                   price: 10_000, tier: .gold),
    ]

    init() { loadOrRefresh() }

    // MARK: - Pricing (3× base price for shop balance)

    func shopPrice(for species: AnimalSpecies) -> Int {
        max(species.basePrice * 3, 300)
    }

    // MARK: - Refresh

    func refreshIfNeeded() {
        if Date() >= nextRefreshDate { generateNew() }
    }

    // MARK: - Mark Purchased

    func markPurchased(speciesId: String) {
        // Chicken is always available in shop and never sold out.
        guard speciesId != "B01" else { return }
        purchasedAnimalIds.insert(speciesId)
        saveState()
    }

    func isSoldOut(speciesId: String) -> Bool {
        speciesId != "B01" && purchasedAnimalIds.contains(speciesId)
    }

    // MARK: - Box Opening (caller deducts gold before calling)

    /// Grants a random reward and returns a display message.
    func openBox(_ box: MysteryBox, farmViewModel: FarmViewModel) -> String {
        switch box.tier {
        case .bronze: return openBronze(farmViewModel: farmViewModel)
        case .silver: return openSilver(farmViewModel: farmViewModel)
        case .gold:   return openGold(farmViewModel: farmViewModel)
        }
    }

    // MARK: - Private: Load / Generate

    private func loadOrRefresh() {
        let savedDate = UserDefaults.standard.object(forKey: refreshKey) as? Date ?? .distantPast
        if Date() >= savedDate {
            generateNew()
        } else {
            nextRefreshDate = savedDate
            loadSaved()
        }
    }

    /// Returns the start of the next in-game day (= top of the next real-time hour).
    /// 1 real hour = 1 in-game day; day starts at minute :00.
    private func nextDayStart() -> Date {
        let cal = Calendar.current
        return cal.nextDate(
            after: Date(),
            matching: DateComponents(minute: 0, second: 0),
            matchingPolicy: .nextTime
        ) ?? Date().addingTimeInterval(3600)
    }

    private func generateNew() {
        // Slot 0: Chicken (B01) is always fixed
        var selected: [AnimalSpecies] = []
        if let chicken = SpeciesRegistry.shared.species(byId: "B01") {
            selected.append(chicken)
        }
        // Remaining slots: random Common only (1-star), excluding Chicken
        let pool = SpeciesRegistry.shared.allSpecies()
            .filter { $0.grade == .common && $0.id != "B01" && isPureSpecies($0) }
            .shuffled()
        selected += pool.prefix(3 - selected.count)
        shopAnimals = selected
        nextRefreshDate = nextDayStart()   // aligned to next :00 = next day start
        purchasedAnimalIds = []
        saveState()
    }

    private func loadSaved() {
        let ids = UserDefaults.standard.stringArray(forKey: animalsKey) ?? []
        let loaded = ids
            .compactMap { SpeciesRegistry.shared.species(byId: $0) }
            .filter(isPureSpecies)
        if loaded.isEmpty {
            generateNew()
        } else {
            shopAnimals = loaded
            purchasedAnimalIds = Set(UserDefaults.standard.stringArray(forKey: purchasedKey) ?? [])
        }
    }

    private func saveState() {
        UserDefaults.standard.set(shopAnimals.map { $0.id }, forKey: animalsKey)
        UserDefaults.standard.set(nextRefreshDate, forKey: refreshKey)
        UserDefaults.standard.set(Array(purchasedAnimalIds), forKey: purchasedKey)
    }

    // MARK: - Private: Box Rewards

    private func openBronze(farmViewModel: FarmViewModel) -> String {
        let lm = LocalizationManager.shared
        if Bool.random() {
            let pool = SpeciesRegistry.shared.allSpecies().filter { $0.grade == .common && isPureSpecies($0) }
            if let sp = pool.randomElement() {
                spawnAnimal(sp, farmViewModel: farmViewModel)
                return String(format: lm.localized("shop_box_got_animal_common"), sp.name)
            }
        }
        let pool = ItemRegistry.shared.allItems().filter { $0.itemType == .utility }
        if let item = pool.randomElement() {
            grantItem(item)
            return String(format: lm.localized("shop_box_got_multiple_items"), item.name)
        }
        return lm.localized("shop_box_opened")
    }

    private func openSilver(farmViewModel: FarmViewModel) -> String {
        let lm = LocalizationManager.shared
        let roll = Int.random(in: 0..<100)
        if roll < 40 {
            let pool = SpeciesRegistry.shared.allSpecies().filter {
                ($0.grade == .uncommon || $0.grade == .common) && isPureSpecies($0)
            }
            if let sp = pool.randomElement() {
                spawnAnimal(sp, farmViewModel: farmViewModel)
                return String(format: lm.localized("shop_box_got_animal_grade"), sp.name, sp.grade.displayName)
            }
        } else if roll < 80 {
            let pool = ItemRegistry.shared.allItems().filter { $0.itemType == .elementStone }
            if let item = pool.randomElement() {
                grantItem(item)
                return String(format: lm.localized("shop_box_got_item_sparkle"), item.name)
            }
        } else {
            let pool = ItemRegistry.shared.allItems().filter { $0.itemType == .utility }
            var names: [String] = []
            for _ in 0..<2 {
                if let item = pool.randomElement() { grantItem(item); names.append(item.name) }
            }
            if !names.isEmpty { return String(format: lm.localized("shop_box_got_multiple_items"), names.joined(separator: " + ")) }
        }
        return lm.localized("shop_box_opened")
    }

    private func openGold(farmViewModel: FarmViewModel) -> String {
        let lm = LocalizationManager.shared
        let roll = Int.random(in: 0..<100)
        if roll < 30 {
            let pool = SpeciesRegistry.shared.allSpecies().filter { $0.grade == .rare && isPureSpecies($0) }
            if let sp = pool.randomElement() {
                spawnAnimal(sp, farmViewModel: farmViewModel)
                return String(format: lm.localized("shop_box_got_rare_animal"), sp.name)
            }
        } else if roll < 80 {
            let pool = SpeciesRegistry.shared.allSpecies().filter { $0.grade == .uncommon && isPureSpecies($0) }
            if let sp = pool.randomElement() {
                spawnAnimal(sp, farmViewModel: farmViewModel)
                return String(format: lm.localized("shop_box_got_animal_grade"), sp.name, sp.grade.displayName)
            }
        } else {
            let pool = ItemRegistry.shared.allItems().filter { $0.itemType == .fantasyCatalyst }
            if let item = pool.randomElement() {
                grantItem(item)
                return String(format: lm.localized("shop_box_got_item_type"), item.name, lm.localized("item_type_fantasy_catalyst"))
            }
        }
        return lm.localized("shop_box_opened")
    }

    // MARK: - Private: Helpers

    private func spawnAnimal(_ species: AnimalSpecies, farmViewModel: FarmViewModel) {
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
        farmViewModel.fetchAnimals()
    }

    private func grantItem(_ item: Item) {
        let ctx = CoreDataStack.shared.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.predicate = NSPredicate(format: "id == %@", item.id)
        request.fetchLimit = 1
        if let entity = try? ctx.fetch(request).first {
            entity.quantity += 1
            CoreDataStack.shared.save(context: ctx)
        }
    }

    private func isPureSpecies(_ species: AnimalSpecies) -> Bool {
        !species.id.hasPrefix("H_")
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let openShopAnimalsTab = Notification.Name("com.ranchlegends.openShopAnimalsTab")
}
