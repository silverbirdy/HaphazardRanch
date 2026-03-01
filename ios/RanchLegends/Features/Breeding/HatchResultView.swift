import SwiftUI

struct HatchResultView: View {
    let result: BreedingResult
    var animal: Animal?
    let sessionHatchCount: Int
    let onDismiss: () -> Void

    @StateObject private var adManager = AdMobManager.shared
    @State private var eggScale: CGFloat = 0.3
    @State private var showAnimal = false
    @State private var showText = false
    @State private var showNewDiscovery = false
    @State private var discoveryScale: CGFloat = 0.5
    @State private var showConfetti = false
    @State private var viewScale: CGFloat = 0.8
    @State private var viewOpacity: Double = 0

    private var gradeResultKey: String {
        switch result.grade {
        case .common: return "result_common"
        case .uncommon: return "result_uncommon"
        case .rare: return "result_rare"
        case .epic: return "result_epic"
        case .legendary: return "result_legendary"
        }
    }

    var body: some View {
        ZStack {
            backgroundView
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                // New Discovery banner
                if result.isNewDiscovery && showNewDiscovery {
                    Text(LocalizationManager.shared.localized("breed_new_discovery"))
                        .font(.title2.weight(.black))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                        .scaleEffect(discoveryScale)
                        .onAppear {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.5)) {
                                discoveryScale = 1.2
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    discoveryScale = 1.0
                                }
                            }
                        }
                }

                // Egg -> Animal reveal
                ZStack {
                    if !showAnimal {
                        Text("🥚")
                            .font(.system(size: 88))
                            .shadow(color: .brown.opacity(0.25), radius: 6, x: 0, y: 3)
                            .scaleEffect(eggScale)
                    }

                    if showAnimal {
                        if let animal {
                            SpriteView(animal: animal, animationState: .happy, frameSize: 120)
                                .transition(.opacity.combined(with: .scale(scale: 0.5)))
                        } else {
                            PixelSpriteView(
                                speciesId: result.speciesId,
                                variant: result.colorVariant,
                                animationState: .happy,
                                frameSize: 120
                            )
                            .transition(.opacity.combined(with: .scale(scale: 0.5)))
                        }
                    }
                }
                .frame(height: 140)

                if showText {
                    // Grade result
                    Text(LocalizationManager.shared.localized("breed_result_title"))
                        .font(.title.weight(.bold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 2)

                    Text(LocalizationManager.shared.localized(gradeResultKey))
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.white.opacity(0.9))

                    // Species name
                    let speciesName = SpeciesNameResolver.displayName(
                        for: result.speciesId,
                        individualName: animal?.name
                    )
                    Text(speciesName)
                        .font(.headline)
                        .foregroundColor(.white)

                    // Color variant
                    if result.colorVariant != .normal {
                        Text(String(format: LocalizationManager.shared.localized("variant_discovered"),
                                    result.colorVariant.rawValue.capitalized, speciesName))
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                }

                Spacer()

                if showText {
                    Button {
                        if sessionHatchCount >= 3 {
                            adManager.presentInterstitialIfReady()
                        }
                        onDismiss()
                    } label: {
                        Text(LocalizationManager.shared.localized("result_confirm"))
                            .font(.headline)
                            .foregroundColor(gradeTextColor)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white)
                            )
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)
                }
            }

            // Confetti overlay for Legendary
            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
            }
        }
        .scaleEffect(viewScale)
        .opacity(viewOpacity)
        .onAppear {
            // Entrance animation: scale + opacity
            withAnimation(.easeOut(duration: 0.4)) {
                viewScale = 1.0
                viewOpacity = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                runRevealAnimation()
            }
        }
    }

    // MARK: - Background

    @ViewBuilder
    private var backgroundView: some View {
        switch result.grade {
        case .common:
            Color.gray.opacity(0.8)
        case .uncommon:
            Color.green.opacity(0.8)
        case .rare:
            Color.blue.opacity(0.8)
        case .epic:
            Color.purple.opacity(0.8)
        case .legendary:
            LinearGradient(
                colors: [Color(hex: 0xFFD700), Color(hex: 0xFFA500), Color(hex: 0xFFD700)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var gradeTextColor: Color {
        switch result.grade {
        case .common: return .gray
        case .uncommon: return .green
        case .rare: return .blue
        case .epic: return .purple
        case .legendary: return Color(hex: 0xFFD700)
        }
    }

    // MARK: - Animation

    private func runRevealAnimation() {
        // 1. Egg grows
        withAnimation(.easeOut(duration: 0.5)) {
            eggScale = 1.0
        }

        // 2. Bounce
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                eggScale = 1.3
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                eggScale = 1.0
            }
        }

        // 3. Reveal animal + haptic
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeInOut(duration: 0.4)) {
                showAnimal = true
            }
            // Haptic + sound feedback based on grade
            switch result.grade {
            case .legendary:
                HapticManager.shared.notification(.success)
                SoundManager.shared.play(.rare)
            case .epic, .rare:
                HapticManager.shared.impact(.heavy)
                SoundManager.shared.play(.rare)
            default:
                HapticManager.shared.impact(.medium)
                SoundManager.shared.play(.hatch)
            }
        }

        // 4. Show text
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.easeIn(duration: 0.3)) {
                showText = true
            }
        }

        // 5. New discovery
        if result.isNewDiscovery {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    showNewDiscovery = true
                }
            }
        }

        // 6. Confetti for Legendary
        if result.grade == .legendary {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                showConfetti = true
            }
        }
    }
}
