import SwiftUI

@main
struct RanchLegendsApp: App {
    let coreDataStack = CoreDataStack.shared
    @AppStorage("com.ranchlegends.tutorialCompleted") private var tutorialCompleted = false
    @State private var showTutorial = false

    init() {
        // Load seed data on first launch
        let loader = SeedDataLoader(stack: coreDataStack)
        loader.loadSeedDataIfNeeded()

        // Load pixel art sprite data
        SpriteRegistry.shared.loadAll()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, coreDataStack.viewContext)
                .environmentObject(LocalizationManager.shared)
                .onAppear {
                    if !tutorialCompleted {
                        showTutorial = true
                    }
                }
                .fullScreenCover(isPresented: $showTutorial) {
                    TutorialView()
                }
        }
    }
}
