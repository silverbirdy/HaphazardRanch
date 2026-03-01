import CoreData
import Foundation
import SwiftUI

@MainActor
class SettingsViewModel: ObservableObject {
    @AppStorage("com.ranchlegends.soundEnabled") var soundEnabled = true
    @AppStorage("com.ranchlegends.notificationsEnabled") var notificationsEnabled = false

    @Published var notificationPermissionGranted = false
    @Published var showResetConfirm = false

    private let notificationManager = NotificationManager.shared

    init() {
        notificationPermissionGranted = notificationManager.isPermissionGranted
    }

    func toggleNotifications(_ enabled: Bool) {
        if enabled {
            Task {
                let granted = await notificationManager.requestPermission()
                notificationsEnabled = granted
                notificationPermissionGranted = granted
                if granted {
                    notificationManager.scheduleDailyReward()
                }
            }
        } else {
            notificationsEnabled = false
            notificationManager.cancelNotification(id: "daily_reward")
        }
    }

    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (Build \(build))"
    }

    // MARK: - Reset

    func resetAllData() {
        let ctx = CoreDataStack.shared.viewContext

        // Delete all CoreData entities
        for entityName in ["AnimalEntity", "ItemEntity", "BreedingRecordEntity", "BestiaryEntryEntity", "AuctionListingEntity"] {
            let req = NSFetchRequest<NSManagedObject>(entityName: entityName)
            if let objects = try? ctx.fetch(req) {
                objects.forEach { ctx.delete($0) }
            }
        }
        CoreDataStack.shared.save(context: ctx)

        // Clear game-state UserDefaults (keep language + sound preferences)
        let ud = UserDefaults.standard
        let keysToRemove = [
            "com.ranchlegends.goldBalance",
            "com.ranchlegends.transactionHistory",
            "com.ranchlegends.tutorialCompleted",
            "com.ranchlegends.adFirstSessionDone",
            "com.ranchlegends.lastBackgroundDate",
            "com.ranchlegends.shop.animalIds",
            "com.ranchlegends.shop.refreshDate",
            "com.ranchlegends.shop.purchasedIds",
        ]
        keysToRemove.forEach { ud.removeObject(forKey: $0) }

        // Remove breeding cooldown keys
        for key in ud.dictionaryRepresentation().keys where key.hasPrefix("cooldown_") {
            ud.removeObject(forKey: key)
        }

        // Reset economy in memory
        EconomyManager.shared.reset()

        // Re-seed items + bestiary
        let seedLoader = SeedDataLoader(stack: CoreDataStack.shared)
        seedLoader.forceReseed()

        // Show tutorial again
        ud.set(false, forKey: "com.ranchlegends.tutorialCompleted")
    }
}
