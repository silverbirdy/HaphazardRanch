import Foundation
import SwiftUI

// MARK: - Transaction Types

enum TransactionType: String, Codable {
    case auctionSale
    case instantSell
    case shopPurchase
    case breedingFee
    case reward
}

struct TransactionRecord: Identifiable, Codable {
    let id: UUID
    let type: TransactionType
    let amount: Int
    let animalId: UUID?
    let timestamp: Date

    init(type: TransactionType, amount: Int, animalId: UUID? = nil) {
        self.id = UUID()
        self.type = type
        self.amount = amount
        self.animalId = animalId
        self.timestamp = Date()
    }
}

// MARK: - Economy Manager

@MainActor
class EconomyManager: ObservableObject {
    static let shared = EconomyManager()

    private let goldBalanceKey = "com.ranchlegends.goldBalance"
    private let transactionHistoryKey = "com.ranchlegends.transactionHistory"

    @Published var goldBalance: Int {
        didSet {
            UserDefaults.standard.set(goldBalance, forKey: goldBalanceKey)
        }
    }

    @Published private(set) var transactionHistory: [TransactionRecord] = []

    private static let defaultGoldBalance = 1000

    private init() {
        let saved = UserDefaults.standard.integer(forKey: goldBalanceKey)
        let hasSavedValue = UserDefaults.standard.object(forKey: goldBalanceKey) != nil
        self.goldBalance = hasSavedValue ? saved : Self.defaultGoldBalance
        loadTransactionHistory()
    }

    // MARK: - Gold Operations

    func creditGold(_ amount: Int, reason: TransactionType, animalId: UUID? = nil) {
        guard amount > 0 else { return }
        goldBalance += amount
        addTransaction(type: reason, amount: amount, animalId: animalId)
    }

    @discardableResult
    func deductGold(_ amount: Int, reason: TransactionType, animalId: UUID? = nil) -> Bool {
        guard amount > 0 else { return false }
        guard canAfford(amount) else { return false }
        goldBalance -= amount
        addTransaction(type: reason, amount: -amount, animalId: animalId)
        return true
    }

    func canAfford(_ amount: Int) -> Bool {
        goldBalance >= amount
    }

    // MARK: - Transaction History

    private func addTransaction(type: TransactionType, amount: Int, animalId: UUID?) {
        let record = TransactionRecord(type: type, amount: amount, animalId: animalId)
        transactionHistory.insert(record, at: 0)

        // Keep last 100 transactions
        if transactionHistory.count > 100 {
            transactionHistory = Array(transactionHistory.prefix(100))
        }

        saveTransactionHistory()
    }

    private func saveTransactionHistory() {
        if let data = try? JSONEncoder().encode(transactionHistory) {
            UserDefaults.standard.set(data, forKey: transactionHistoryKey)
        }
    }

    private func loadTransactionHistory() {
        guard let data = UserDefaults.standard.data(forKey: transactionHistoryKey),
              let history = try? JSONDecoder().decode([TransactionRecord].self, from: data) else {
            return
        }
        transactionHistory = history
    }

    // MARK: - Reset

    /// Reset gold and transaction history to initial state.
    func reset() {
        transactionHistory = []
        UserDefaults.standard.removeObject(forKey: transactionHistoryKey)
        goldBalance = Self.defaultGoldBalance
    }

    // MARK: - Sync

    /// Re-read gold balance from UserDefaults (call after FarmViewModel changes gold externally).
    func refresh() {
        let saved = UserDefaults.standard.integer(forKey: goldBalanceKey)
        let hasSavedValue = UserDefaults.standard.object(forKey: goldBalanceKey) != nil
        let targetBalance = hasSavedValue ? saved : Self.defaultGoldBalance
        if targetBalance != goldBalance {
            goldBalance = targetBalance
        }
    }

    // MARK: - Commission

    /// Auction commission rate. GDD: 5% default, 3% at bestiary 50%+.
    static let defaultCommissionRate: Double = 0.05
    static let reducedCommissionRate: Double = 0.03

    func calculateCommission(salePrice: Int, bestiaryCompletion: Double = 0.0) -> Int {
        let rate = bestiaryCompletion >= 0.5 ? Self.reducedCommissionRate : Self.defaultCommissionRate
        return Int(Double(salePrice) * rate)
    }

    func commissionRate(bestiaryCompletion: Double) -> Double {
        bestiaryCompletion >= 0.5 ? Self.reducedCommissionRate : Self.defaultCommissionRate
    }

    // MARK: - Safe Transaction (M-09)

    /// Execute a sell transaction atomically: delete animal + credit gold.
    /// If CoreData save fails, rollback the gold change.
    func performSellTransaction(
        animalId: UUID,
        goldAmount: Int,
        reason: TransactionType,
        repository: AnimalRepository
    ) -> Bool {
        // Delete animal first — if this fails, we never credit gold
        let deleted = repository.delete(animalId: animalId)
        guard deleted else { return false }

        // Credit gold only after confirmed deletion
        creditGold(goldAmount, reason: reason, animalId: animalId)
        return true
    }
}
