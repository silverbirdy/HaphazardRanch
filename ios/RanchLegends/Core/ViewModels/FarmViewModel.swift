import Combine
import Foundation
import SwiftUI
import UIKit

// MARK: - View Mode & Sort

enum ViewMode: String, CaseIterable {
    case grid
    case list
}

enum SortOption: String, CaseIterable {
    case newest
    case grade
    case name

    var label: String {
        switch self {
        case .newest: return "Newest"
        case .grade: return "Grade"
        case .name: return "Name"
        }
    }
}

// MARK: - Time of Day

enum TimeOfDay: String {
    case dawn
    case day
    case dusk
    case night

    var skyGradient: [Color] {
        switch self {
        case .dawn:  return [Color(hex: 0xD9534F), Color(hex: 0xF0A04B), Color(hex: 0x6CB4E4)]
        case .day:   return [Color(hex: 0x1B6CA8), Color(hex: 0x3A9FD8)]
        case .dusk:  return [Color(hex: 0x7B2D8B), Color(hex: 0xD94F3D), Color(hex: 0xF0A04B)]
        case .night: return [Color(hex: 0x060D1F), Color(hex: 0x0F2A50)]
        }
    }

    // Grass strip colors matching time of day
    var grassColors: [Color] {
        switch self {
        case .dawn:  return [Color(hex: 0x4A9E57), Color(hex: 0x2E7D3C)]
        case .day:   return [Color(hex: 0x3DBE5A), Color(hex: 0x288040)]
        case .dusk:  return [Color(hex: 0x3A7A45), Color(hex: 0x245930)]
        case .night: return [Color(hex: 0x1A3D24), Color(hex: 0x0F2416)]
        }
    }

    /// Maps real device time to in-game time of day (GDD Section 2.3).
    /// Night breeding bonuses (Owl, Moonlight Cat, etc.) align with 22:00–04:59.
    static func current() -> TimeOfDay {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<7:  return .dawn   // 05:00–06:59
        case 7..<20: return .day    // 07:00–19:59
        case 20..<22: return .dusk  // 20:00–21:59
        default:     return .night  // 22:00–04:59
        }
    }
}

// MARK: - Farm ViewModel

@MainActor
class FarmViewModel: ObservableObject {
    @Published var animals: [Animal] = []
    @Published var viewMode: ViewMode = .grid
    @Published var sortOption: SortOption = .newest

    /// Forwards EconomyManager's single source of truth.
    var goldBalance: Int { EconomyManager.shared.goldBalance }

    private let repository = AnimalRepository()
    private let instantSellEngine = InstantSellEngine.shared
    private let economyManager = EconomyManager.shared
    private var cancellables = Set<AnyCancellable>()

    @Published var timeOfDay: TimeOfDay = TimeOfDay.current()

    var animalCount: Int {
        animals.count
    }

    var isEmpty: Bool {
        animals.isEmpty
    }

    init() {
        // Forward EconomyManager gold changes so FarmView re-renders (e.g. ad banner).
        EconomyManager.shared.$goldBalance
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        // Keep day/night state synchronized while interacting/scrolling in UI.
        Timer.publish(every: 30, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateTimeOfDay()
            }
            .store(in: &cancellables)

        // Refresh immediately when returning to foreground.
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.updateTimeOfDay()
            }
            .store(in: &cancellables)
    }

    func fetchAnimals() {
        var fetched = repository.fetchAll()
        switch sortOption {
        case .newest:
            fetched.sort { $0.discoveredAt > $1.discoveredAt }
        case .grade:
            fetched.sort { $0.grade > $1.grade }
        case .name:
            fetched.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
        animals = fetched
    }

    func updateTimeOfDay() {
        let current = TimeOfDay.current()
        if current != timeOfDay {
            timeOfDay = current
        }
    }

    func deleteAnimal(_ animal: Animal) {
        repository.delete(animalId: animal.id)
        fetchAnimals()
    }

    @discardableResult
    func updateNickname(animalId: UUID, nickname: String?) -> Bool {
        let normalized = nickname?.trimmingCharacters(in: .whitespacesAndNewlines)
        let savedNickname = normalized?.isEmpty == true ? nil : normalized
        guard let index = animals.firstIndex(where: { $0.id == animalId }) else { return false }

        animals[index].nickname = savedNickname
        let saved = repository.save(animal: animals[index])
        if saved {
            fetchAnimals()
        }
        return saved
    }

    /// Sell an animal instantly and credit net gold (after commission).
    @discardableResult
    func instantSellAnimal(_ animal: Animal) -> Int {
        let gross = instantSellEngine.calculateInstantSellPrice(animal: animal)
        let commission = economyManager.calculateCommission(salePrice: gross)
        let net = max(0, gross - commission)

        _ = economyManager.performSellTransaction(
            animalId: animal.id,
            goldAmount: net,
            reason: .instantSell,
            repository: repository
        )
        fetchAnimals()
        return net
    }

    // MARK: - Ad Reward

    /// Called after a rewarded ad completes. Credits 1,000G.
    func grantAdReward() {
        EconomyManager.shared.creditGold(1000, reason: .reward)
        HapticManager.shared.impact(.medium)
    }
}
