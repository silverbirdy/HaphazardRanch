import SwiftUI

struct TutorialView: View {
    @StateObject private var viewModel = TutorialViewModel()
    @Environment(\.dismiss) private var dismiss

    private let textSteps: [(icon: String, titleKey: String, bodyKey: String)] = [
        ("house.fill",          "tutorial_welcome_title",  "tutorial_welcome_body"),
        ("leaf.fill",           "tutorial_farm_title",     "tutorial_farm_body"),
        ("heart.fill",          "tutorial_breed_title",    "tutorial_breed_body"),
        ("oval.fill",           "tutorial_hatch_title",    "tutorial_hatch_body"),
        ("book.fill",           "tutorial_bestiary_title", "tutorial_bestiary_body"),
        ("tag.fill",            "tutorial_auction_title",  "tutorial_auction_body"),
        ("cart.fill",           "tutorial_items_title",    "tutorial_items_body"),
    ]

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: 0x81C784), Color(hex: 0xA5D6A7), Color(hex: 0xC8E6C9)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button (top right)
                HStack {
                    Spacer()
                    if viewModel.canSkip && !viewModel.isLastStep {
                        Button {
                            viewModel.skip()
                            dismiss()
                        } label: {
                            Text(LocalizationManager.shared.localized("tutorial_skip"))
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                        }
                    }
                }
                .frame(height: 44)
                .padding(.horizontal, 8)

                Spacer()

                // Step content
                textStepContent
                    .id(viewModel.currentStep)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))

                Spacer()

                // Page control dots
                HStack(spacing: 8) {
                    ForEach(0..<viewModel.totalSteps, id: \.self) { index in
                        Circle()
                            .fill(index == viewModel.currentStep ? Color.white : Color.white.opacity(0.4))
                            .frame(width: index == viewModel.currentStep ? 10 : 8,
                                   height: index == viewModel.currentStep ? 10 : 8)
                            .animation(.easeInOut(duration: 0.2), value: viewModel.currentStep)
                    }
                }
                .padding(.bottom, 24)

                // Next / Start button
                Button {
                    if viewModel.isLastStep {
                        viewModel.complete()
                        dismiss()
                    } else {
                        viewModel.next()
                    }
                } label: {
                    Text(buttonTitle)
                    .font(.headline)
                    .foregroundColor(Color(hex: 0x388E3C))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }

        }
    }

    private var buttonTitle: String {
        viewModel.isLastStep
            ? LocalizationManager.shared.localized("tutorial_start")
            : LocalizationManager.shared.localized("tutorial_next")
    }

    // MARK: - Text Step Content

    @ViewBuilder
    private var textStepContent: some View {
        let step = textSteps[viewModel.currentStep]

        VStack(spacing: 20) {
            Image(systemName: step.icon)
                .font(.system(size: 72))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                .padding(.bottom, 8)

            Text(LocalizationManager.shared.localized(step.titleKey))
                .font(.title.weight(.bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            Text(LocalizationManager.shared.localized(step.bodyKey))
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(4)
        }
    }

}
