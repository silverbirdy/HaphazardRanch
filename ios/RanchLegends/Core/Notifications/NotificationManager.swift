import Foundation
import os
import UserNotifications

private let logger = Logger(subsystem: "com.ranchlegends", category: "Notifications")

@MainActor
final class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var isPermissionGranted = false

    private let center = UNUserNotificationCenter.current()

    private init() {
        Task {
            await checkPermission()
        }
    }

    // MARK: - Permission

    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            isPermissionGranted = granted
            return granted
        } catch {
            logger.error("NotificationManager permission error: \(error.localizedDescription)")
            isPermissionGranted = false
            return false
        }
    }

    private func checkPermission() async {
        let settings = await center.notificationSettings()
        isPermissionGranted = settings.authorizationStatus == .authorized
    }

    // MARK: - Schedule

    func scheduleBreedingComplete(animalName: String, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = LocalizationManager.shared.localized("notif_breeding_title")
        content.body = String(format: LocalizationManager.shared.localized("notif_breeding_body"), animalName)
        content.sound = .default

        let interval = max(1, date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let id = "breeding_\(animalName)_\(Int(date.timeIntervalSince1970))"
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                logger.error("NotificationManager schedule breeding error: \(error.localizedDescription)")
            }
        }
    }

    func scheduleAuctionResult(listingId: String, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = LocalizationManager.shared.localized("notif_auction_title")
        content.body = LocalizationManager.shared.localized("notif_auction_body")
        content.sound = .default

        let interval = max(1, date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let id = "auction_\(listingId)"
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                logger.error("NotificationManager schedule auction error: \(error.localizedDescription)")
            }
        }
    }

    func scheduleDailyReward(hour: Int = 10) {
        let content = UNMutableNotificationContent()
        content.title = LocalizationManager.shared.localized("notif_daily_title")
        content.body = LocalizationManager.shared.localized("notif_daily_body")
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_reward", content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                logger.error("NotificationManager schedule daily error: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Cancel

    func cancelNotification(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }

    func cancelAllBreedingNotifications() {
        center.getPendingNotificationRequests { requests in
            let breedingIds = requests.filter { $0.identifier.hasPrefix("breeding_") }.map(\.identifier)
            self.center.removePendingNotificationRequests(withIdentifiers: breedingIds)
        }
    }
}
