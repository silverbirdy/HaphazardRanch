import Foundation

final class BreedingCooldownManager {
    static let shared = BreedingCooldownManager()

    private let defaults = UserDefaults.standard

    private init() {}

    private func key(for animal: Animal) -> String {
        "cooldown_\(animal.id.uuidString)"
    }

    /// GDD Section 2.2: Early-Game Acceleration multiplier based on player level
    static func cooldownMultiplier(playerLevel: Int) -> Double {
        switch playerLevel {
        case 1...5: return 0.5   // halved cooldown
        case 6...10: return 0.75
        default: return 1.0      // standard cooldown (Lv11+)
        }
    }

    func setCooldown(for animal: Animal, playerLevel: Int = 11) {
        let multiplier = Self.cooldownMultiplier(playerLevel: playerLevel)
        let adjustedTime = animal.grade.cooldownTime * multiplier
        let endDate = Date().addingTimeInterval(adjustedTime)
        defaults.set(endDate.timeIntervalSince1970, forKey: key(for: animal))
    }

    func cooldownRemaining(for animal: Animal) -> TimeInterval {
        let endTimestamp = defaults.double(forKey: key(for: animal))
        guard endTimestamp > 0 else { return 0 }
        let remaining = endTimestamp - Date().timeIntervalSince1970
        return max(0, remaining)
    }

    func isOnCooldown(for animal: Animal) -> Bool {
        cooldownRemaining(for: animal) > 0
    }

    func formattedRemaining(for animal: Animal) -> String {
        let remaining = cooldownRemaining(for: animal)
        return Self.formatTime(remaining)
    }

    static func formatTime(_ seconds: TimeInterval) -> String {
        guard seconds > 0 else { return "0m" }
        let totalMinutes = Int(seconds) / 60
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(max(1, minutes))m"
    }
}
