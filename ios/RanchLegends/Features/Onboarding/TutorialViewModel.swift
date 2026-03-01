import SwiftUI

@MainActor
final class TutorialViewModel: ObservableObject {
    @AppStorage("com.ranchlegends.tutorialCompleted") var isCompleted = false
    @Published var currentStep: Int = 0

    let totalSteps = 7

    var canSkip: Bool { true }
    var isLastStep: Bool { currentStep == totalSteps - 1 }

    func next() {
        if currentStep < totalSteps - 1 {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentStep += 1
            }
        }
    }

    func skip() { complete() }

    func complete() { isCompleted = true }
}
