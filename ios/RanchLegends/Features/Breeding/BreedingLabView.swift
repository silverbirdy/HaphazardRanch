import SwiftUI

struct BreedingLabView: View {
    @EnvironmentObject var farmViewModel: FarmViewModel
    @EnvironmentObject var breedingViewModel: BreedingViewModel

    @StateObject private var adManager = AdMobManager.shared
    @State private var showParentPickerA = false
    @State private var showParentPickerB = false
    @State private var showItemPicker = false
    @State private var showResult = false
    @State private var isWatchingSkipAd = false

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: 0xFFF8E7).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        switch breedingViewModel.phase {
                        case .idle:
                            idleContent
                        case .breeding:
                            progressContent(
                                titleKey: "breed_in_progress",
                                icon: "heart.fill",
                                iconColor: .pink
                            )
                        case .hatching:
                            hatchingContent
                        case .done:
                            Color.clear.onAppear {
                                showResult = true
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle(LocalizationManager.shared.localized("breed_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    GoldBalanceView(size: .compact)
                }
            }
        }
        .navigationViewStyle(.stack)
        .sheet(isPresented: $showParentPickerA) {
            AnimalPickerView(
                selected: $breedingViewModel.selectedParentA,
                exclude: breedingViewModel.selectedParentB
            )
            .environmentObject(farmViewModel)
        }
        .sheet(isPresented: $showParentPickerB) {
            AnimalPickerView(
                selected: $breedingViewModel.selectedParentB,
                exclude: breedingViewModel.selectedParentA
            )
            .environmentObject(farmViewModel)
        }
        .sheet(isPresented: $showItemPicker) {
            ItemPickerView(selected: $breedingViewModel.selectedItem)
        }
        .fullScreenCover(isPresented: $showResult) {
            if let result = breedingViewModel.lastResult {
                HatchResultView(
                    result: result,
                    animal: breedingViewModel.lastResultAnimal,
                    sessionHatchCount: breedingViewModel.sessionHatchCount
                ) {
                    showResult = false
                    breedingViewModel.collectResult()
                    farmViewModel.fetchAnimals()
                }
            }
        }
    }

    // MARK: - Idle Content

    private var idleContent: some View {
        VStack(spacing: 12) {
            // Parent slots
            HStack(spacing: 16) {
                parentSlot(
                    animal: breedingViewModel.selectedParentA,
                    label: "A"
                ) {
                    showParentPickerA = true
                }

                Image(systemName: "heart.fill")
                    .font(.title2)
                    .foregroundColor(.pink)

                parentSlot(
                    animal: breedingViewModel.selectedParentB,
                    label: "B"
                ) {
                    showParentPickerB = true
                }
            }

            // Item slot
            itemSlot

            // Probability preview
            if breedingViewModel.selectedParentA != nil && breedingViewModel.selectedParentB != nil {
                ProbabilityPreviewView(
                    outcomes: breedingViewModel.possibleOutcomes,
                    adjustedOutcomes: breedingViewModel.adjustedOutcomes
                )
            }

            // Ad boost
            if breedingViewModel.selectedParentA != nil && breedingViewModel.selectedParentB != nil {
                adBoostSection
            }

            // Fee & Breed button
            VStack(spacing: 12) {
                if breedingViewModel.totalFee > 0 {
                    Text(String(format: LocalizationManager.shared.localized("breed_fee"), breedingViewModel.totalFee))
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(Color(hex: 0x8B7355))
                }

                Button {
                    breedingViewModel.startBreeding()
                } label: {
                    Text(LocalizationManager.shared.localized("breed_btn"))
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(breedingViewModel.canBreed && breedingViewModel.goldBalance >= breedingViewModel.totalFee
                                      ? Color.pink
                                      : Color.gray.opacity(0.4))
                        )
                }
                .disabled(!breedingViewModel.canBreed || breedingViewModel.goldBalance < breedingViewModel.totalFee)

                // Validation messages
                validationMessages
            }
        }
    }

    // MARK: - Parent Slot

    private func parentSlot(animal: Animal?, label: String, onTap: @escaping () -> Void) -> some View {
        VStack(spacing: 6) {
            if let animal = animal {
                SpriteView(animal: animal, frameSize: 48)
                Text(SpeciesNameResolver.displayName(for: animal))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                    .lineLimit(1)
                gradeStars(for: animal)
                if BreedingCooldownManager.shared.isOnCooldown(for: animal) {
                    Text(BreedingCooldownManager.shared.formattedRemaining(for: animal))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.orange)
                }
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6]))
                    .foregroundColor(Color(hex: 0xC4B39A))
                    .frame(width: 64, height: 64)
                    .overlay(
                        VStack(spacing: 4) {
                            Image(systemName: "plus.circle")
                                .font(.title3)
                                .foregroundColor(Color(hex: 0xC4B39A))
                            Text(LocalizationManager.shared.localized("breed_select"))
                                .font(.system(size: 10))
                                .foregroundColor(Color(hex: 0x8B7355))
                        }
                    )
            }
        }
        .frame(width: 100, height: 116)
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        )
        .onTapGesture { onTap() }
    }

    private func gradeStars(for animal: Animal) -> some View {
        HStack(spacing: 1) {
            ForEach(0..<animal.grade.stars, id: \.self) { _ in
                Image(systemName: "star.fill")
                    .font(.system(size: 8))
                    .foregroundColor(gradeColor(for: animal.grade))
            }
        }
    }

    private func gradeColor(for grade: AnimalGrade) -> Color {
        grade.color
    }

    // MARK: - Item Slot

    private var itemSlot: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.subheadline)
                .foregroundColor(Color(hex: 0x8B7355))

            if let item = breedingViewModel.selectedItem {
                Text(item.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(Color(hex: 0x3C2415))

                Button {
                    breedingViewModel.selectedItem = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            } else {
                Text(LocalizationManager.shared.localized("breed_select_item"))
                    .font(.subheadline)
                    .foregroundColor(Color(hex: 0x8B7355))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
        )
        .onTapGesture {
            showItemPicker = true
        }
    }

    // MARK: - Ad Boost

    private var adBoostSection: some View {
        HStack(spacing: 10) {
            Image(systemName: "bolt.fill")
                .font(.subheadline)
                .foregroundColor(breedingViewModel.adBoostActive ? Color(hex: 0xFFD700) : Color(hex: 0x4CAF50))

            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizationManager.shared.localized("breed_ad_boost"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                Text(LocalizationManager.shared.localized("breed_ad_boost_desc"))
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
            }

            Spacer()

            if breedingViewModel.adBoostActive {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Color(hex: 0x4CAF50))
            } else {
                Button {
                    adManager.presentRewarded { success in
                        if success {
                            breedingViewModel.adBoostActive = true
                        }
                    }
                } label: {
                    Text(LocalizationManager.shared.localized("breed_watch_ad"))
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x4CAF50)))
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(breedingViewModel.adBoostActive
                      ? Color(hex: 0xFFD700).opacity(0.08)
                      : Color(hex: 0x4CAF50).opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(breedingViewModel.adBoostActive
                                ? Color(hex: 0xFFD700).opacity(0.3)
                                : Color(hex: 0x4CAF50).opacity(0.3), lineWidth: 1)
                )
        )
    }

    // MARK: - Validation Messages

    @ViewBuilder
    private var validationMessages: some View {
        if let a = breedingViewModel.selectedParentA, let b = breedingViewModel.selectedParentB {
            if a.id == b.id {
                validationText(LocalizationManager.shared.localized("err_breed_same"))
            } else if !a.growthStage.canBreed || !b.growthStage.canBreed {
                validationText(LocalizationManager.shared.localized("breed_adult_only"))
            } else if BreedingCooldownManager.shared.isOnCooldown(for: a) {
                validationText(String(format: LocalizationManager.shared.localized("breed_on_cooldown"),
                                      BreedingCooldownManager.shared.formattedRemaining(for: a)))
            } else if BreedingCooldownManager.shared.isOnCooldown(for: b) {
                validationText(String(format: LocalizationManager.shared.localized("breed_on_cooldown"),
                                      BreedingCooldownManager.shared.formattedRemaining(for: b)))
            } else if breedingViewModel.goldBalance < breedingViewModel.totalFee {
                validationText(LocalizationManager.shared.localized("err_no_gold"))
            }
        }
    }

    private func validationText(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundColor(.red.opacity(0.8))
    }

    // MARK: - Progress Content (Breeding)

    private func progressContent(titleKey: String, icon: String, iconColor: Color) -> some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 16)

            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundColor(iconColor)
                .modifier(PulseModifier())

            ProgressView(value: breedingViewModel.phaseProgress)
                .progressViewStyle(.linear)
                .tint(iconColor)
                .frame(maxWidth: 200)

            Text(String(format: LocalizationManager.shared.localized(titleKey), breedingViewModel.timeRemainingText))
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))

            skipByAdButton

            Spacer()
        }
    }

    // MARK: - Hatching Content

    private var hatchingContent: some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 16)

            EggBouncingView()

            ProgressView(value: breedingViewModel.phaseProgress)
                .progressViewStyle(.linear)
                .tint(.orange)
                .frame(maxWidth: 200)

            Text(String(format: LocalizationManager.shared.localized("breed_hatching"), breedingViewModel.timeRemainingText))
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))

            skipByAdButton

            Spacer()
        }
    }

    private var skipByAdButton: some View {
        VStack(spacing: 8) {
            Text(LocalizationManager.shared.localized("breed_ad_finish_desc"))
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))

            Button {
                guard !isWatchingSkipAd else { return }
                isWatchingSkipAd = true
                adManager.presentRewarded { success in
                    Task { @MainActor in
                        if success {
                            breedingViewModel.finishAllBreedingPhasesImmediately()
                        }
                        isWatchingSkipAd = false
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: isWatchingSkipAd ? "hourglass" : "play.rectangle.fill")
                    Text(LocalizationManager.shared.localized("breed_ad_finish_now"))
                        .fontWeight(.bold)
                }
                .font(.subheadline)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: 0x4CAF50))
                        .opacity(isWatchingSkipAd ? 0.6 : 1.0)
                )
            }
            .disabled(isWatchingSkipAd)
        }
    }
}

// MARK: - Egg Bouncing Animation

struct EggBouncingView: View {
    @State private var bouncing = false

    var body: some View {
        Image(systemName: "oval.fill")
            .font(.system(size: 72))
            .foregroundStyle(
                LinearGradient(
                    colors: [Color(hex: 0xFFF8E7), Color(hex: 0xE8D5B7)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .shadow(color: .brown.opacity(0.3), radius: 4, x: 0, y: 2)
            .offset(y: bouncing ? -12 : 0)
            .animation(
                .easeInOut(duration: 0.6).repeatForever(autoreverses: true),
                value: bouncing
            )
            .onAppear { bouncing = true }
    }
}

// MARK: - iOS 16 Compatible Pulse Animation

private struct PulseModifier: ViewModifier {
    @State private var pulsing = false

    func body(content: Content) -> some View {
        content
            .opacity(pulsing ? 0.5 : 1.0)
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulsing)
            .onAppear { pulsing = true }
    }
}
