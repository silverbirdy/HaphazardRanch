import Combine
import CoreData
import Foundation
import os
import SwiftUI

private let logger = Logger(subsystem: "com.ranchlegends", category: "Breeding")

enum BreedingPhase: Equatable {
    case idle
    case breeding
    case hatching
    case done
}

@MainActor
class BreedingViewModel: ObservableObject {
    @Published var selectedParentA: Animal?
    @Published var selectedParentB: Animal?
    @Published var selectedItem: Item?
    @Published var phase: BreedingPhase = .idle
    @Published var phaseProgress: Double = 0
    @Published var timeRemainingText: String = ""
    @Published var lastResult: BreedingResult?
    @Published var lastResultAnimal: Animal?
    @Published var adBoostActive: Bool = false
    var sessionHatchCount: Int = 0

    private var timer: Timer?
    private var phaseEndDate: Date?
    private var phaseDuration: TimeInterval = 0

    private let repository = AnimalRepository()
    private let itemRepository = ItemRepository()
    private let bestiaryRepository = BestiaryRepository()
    private let cooldownManager = BreedingCooldownManager.shared
    private var cancellables = Set<AnyCancellable>()

    var possibleOutcomes: [(speciesId: String, probability: Double, grade: AnimalGrade)] {
        guard let a = selectedParentA, let b = selectedParentB else { return [] }
        return BreedingEngine.shared.getPossibleOutcomes(
            parentAId: a.speciesId,
            parentBId: b.speciesId,
            item: selectedItem
        )
    }

    /// Modifier-adjusted outcomes for accurate probability preview (M-10)
    var adjustedOutcomes: [(speciesId: String, probability: Double, grade: AnimalGrade)] {
        guard let a = selectedParentA, let b = selectedParentB else { return [] }
        return BreedingEngine.shared.getAdjustedOutcomes(
            parentA: a,
            parentB: b,
            item: selectedItem
        )
    }

    var totalFee: Int {
        (selectedParentA?.grade.breedFee ?? 0) + (selectedParentB?.grade.breedFee ?? 0)
    }

    var canBreed: Bool {
        guard let a = selectedParentA, let b = selectedParentB else { return false }
        guard a.id != b.id else { return false }
        guard a.growthStage.canBreed && b.growthStage.canBreed else { return false }
        guard !cooldownManager.isOnCooldown(for: a) && !cooldownManager.isOnCooldown(for: b) else { return false }
        return true
    }

    private var isPureSpeciesBreeding: Bool {
        guard let a = selectedParentA, let b = selectedParentB else { return false }
        return a.speciesId == b.speciesId && !a.speciesId.hasPrefix("H_")
    }

    var goldBalance: Int { EconomyManager.shared.goldBalance }

    init() {
        EconomyManager.shared.$goldBalance
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    func startBreeding() {
        guard canBreed else { return }
        guard EconomyManager.shared.canAfford(totalFee) else { return }
        guard let parentA = selectedParentA, let parentB = selectedParentB else { return }

        // Deduct fee via EconomyManager (single source of truth)
        EconomyManager.shared.deductGold(totalFee, reason: .breedingFee)

        // Pure same-species breeding is accelerated: 10s breed + 10s hatch.
        let higherGrade = max(parentA.grade, parentB.grade)
        let breedingDuration = isPureSpeciesBreeding ? 10 : higherGrade.breedingTime

        // Run the breeding engine
        let result = BreedingEngine.shared.breed(
            parentA: parentA,
            parentB: parentB,
            item: selectedItem,
            bonusRareChance: adBoostActive ? 0.05 : 0
        )
        lastResult = result
        lastResultAnimal = makePendingResultAnimal(result: result, parentA: parentA, parentB: parentB)
        adBoostActive = false

        // Haptic feedback for breed start
        HapticManager.shared.impact(.medium)

        // Start breeding phase
        phase = .breeding
        phaseDuration = breedingDuration
        phaseEndDate = Date().addingTimeInterval(breedingDuration)
        phaseProgress = 0
        startTimer()
    }

    private func startHatching() {
        guard let result = lastResult else { return }
        let hatchDuration = isPureSpeciesBreeding ? 10 : result.grade.hatchTime

        phase = .hatching
        phaseDuration = hatchDuration
        phaseEndDate = Date().addingTimeInterval(hatchDuration)
        phaseProgress = 0
        startTimer()
    }

    func finishAllBreedingPhasesImmediately() {
        switch phase {
        case .breeding:
            stopTimer()
            phaseProgress = 1.0
            timeRemainingText = ""
            phase = .done
        case .hatching:
            stopTimer()
            phaseProgress = 1.0
            timeRemainingText = ""
            phase = .done
        default:
            break
        }
    }

    func collectResult() {
        guard let result = lastResult, let parentA = selectedParentA, let parentB = selectedParentB else { return }

        // Persist the exact same individual that was shown in hatch result UI.
        var animalToSave = lastResultAnimal ?? makePendingResultAnimal(
            result: result,
            parentA: parentA,
            parentB: parentB
        )
        // Hard-sync to the latest result payload to prevent UI/result mismatch regressions.
        animalToSave = Animal(
            id: animalToSave.id,
            speciesId: result.speciesId,
            name: animalToSave.name,
            nickname: animalToSave.nickname,
            grade: result.grade,
            size: result.size,
            colorVariant: result.colorVariant,
            level: animalToSave.level,
            happiness: animalToSave.happiness,
            stamina: animalToSave.stamina,
            bond: animalToSave.bond,
            growthStage: animalToSave.growthStage,
            parentAId: animalToSave.parentAId,
            parentBId: animalToSave.parentBId,
            itemUsedId: animalToSave.itemUsedId,
            generation: result.generation,
            lineageDepth: animalToSave.lineageDepth,
            variantGene: result.variantGene,
            purityScore: result.purityScore,
            discoveredAt: animalToSave.discoveredAt,
            isOnMarketplace: false,
            hybridSpriteDef: nil
        )

        // Save to repository
        _ = repository.save(animal: animalToSave)
        lastResultAnimal = animalToSave
        sessionHatchCount += 1

        // Mark discovery
        if result.isNewDiscovery, SpeciesRegistry.shared.species(byId: result.speciesId) != nil {
            BreedingEngine.shared.markDiscovered(result.speciesId)
        }

        // Unlock bestiary entry for this species
        if SpeciesRegistry.shared.species(byId: result.speciesId) != nil {
            bestiaryRepository.unlock(speciesId: result.speciesId)
        }

        // Deduct item quantity if an item was used (M4 deferred)
        if let item = selectedItem {
            deductItemQuantity(itemId: item.id)
        }

        // Set cooldowns
        cooldownManager.setCooldown(for: parentA)
        cooldownManager.setCooldown(for: parentB)

        // Schedule breeding complete notification for next breed availability
        let cooldownEnd = Date().addingTimeInterval(parentA.grade.cooldownTime)
        NotificationManager.shared.scheduleBreedingComplete(
            animalName: animalToSave.name,
            at: cooldownEnd
        )

        // Reset state
        phase = .idle
        phaseProgress = 0
        timeRemainingText = ""
        selectedParentA = nil
        selectedParentB = nil
        selectedItem = nil
        lastResult = nil
    }

    /// Deduct 1 quantity from the consumed item, clamping at 0.
    private func deductItemQuantity(itemId: String) {
        let ctx = CoreDataStack.shared.viewContext
        let request = NSFetchRequest<ItemEntity>(entityName: "ItemEntity")
        request.predicate = NSPredicate(format: "id == %@", itemId)
        request.fetchLimit = 1
        do {
            if let entity = try ctx.fetch(request).first {
                entity.quantity = max(0, entity.quantity - 1)
                CoreDataStack.shared.save(context: ctx)
            }
        } catch {
            logger.error("BreedingViewModel deductItemQuantity error: \(error.localizedDescription)")
        }
    }

    private func resolvedSpeciesName(speciesId: String, parentA: Animal, parentB: Animal) -> String {
        let parentFallback = parentA.name + parentB.name
        return SpeciesNameResolver.displayName(for: speciesId, individualName: parentFallback)
    }

    private func makePendingResultAnimal(result: BreedingResult, parentA: Animal, parentB: Animal) -> Animal {
        let speciesName = resolvedSpeciesName(
            speciesId: result.speciesId,
            parentA: parentA,
            parentB: parentB
        )
        return Animal(
            id: UUID(),
            speciesId: result.speciesId,
            name: speciesName,
            grade: result.grade,
            size: result.size,
            colorVariant: result.colorVariant,
            level: 1,
            happiness: 80,
            stamina: 100,
            bond: 0,
            growthStage: .adult,
            parentAId: parentA.id,
            parentBId: parentB.id,
            itemUsedId: selectedItem?.id,
            generation: result.generation,
            lineageDepth: max(parentA.lineageDepth, parentB.lineageDepth) + 1,
            variantGene: result.variantGene,
            purityScore: result.purityScore,
            discoveredAt: Date(),
            isOnMarketplace: false
        )
    }

    func reset() {
        stopTimer()
        phase = .idle
        phaseProgress = 0
        timeRemainingText = ""
        selectedParentA = nil
        selectedParentB = nil
        selectedItem = nil
        lastResult = nil
        lastResultAnimal = nil
    }

    // MARK: - Timer

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updateProgress()
            }
        }
        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func updateProgress() {
        guard let endDate = phaseEndDate else { return }
        let remaining = endDate.timeIntervalSinceNow

        if remaining <= 0 {
            stopTimer()
            phaseProgress = 1.0
            timeRemainingText = ""

            switch phase {
            case .breeding:
                startHatching()
            case .hatching:
                phase = .done
            default:
                break
            }
        } else {
            let elapsed = phaseDuration - remaining
            if phaseDuration > 0 {
                phaseProgress = elapsed / phaseDuration
            } else {
                phaseProgress = 0
            }
            timeRemainingText = formatPhaseTime(remaining)
        }
    }

    private func formatPhaseTime(_ seconds: TimeInterval) -> String {
        let clamped = max(0, Int(ceil(seconds)))
        if clamped < 60 {
            return "\(clamped)s"
        }
        let minutes = clamped / 60
        let secs = clamped % 60
        return String(format: "%d:%02d", minutes, secs)
    }

    deinit {
        timer?.invalidate()
    }
}
