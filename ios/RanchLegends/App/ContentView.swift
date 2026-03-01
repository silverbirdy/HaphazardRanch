import SwiftUI
import UIKit

struct ContentView: View {
    @State private var selectedTab = 0
    @StateObject private var farmViewModel = FarmViewModel()
    @StateObject private var breedingViewModel = BreedingViewModel()
    @StateObject private var bestiaryViewModel = BestiaryViewModel()
    @StateObject private var auctionViewModel = AuctionViewModel()
    @StateObject private var economyManager = EconomyManager.shared
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("com.ranchlegends.lastBackgroundDate") private var lastBackgroundDate = Date.distantPast.timeIntervalSince1970

    var body: some View {
        TabView(selection: $selectedTab.animation(.easeInOut(duration: 0.2))) {
            FarmView(selectedTab: $selectedTab)
                .environmentObject(farmViewModel)
                .tabItem {
                    Label {
                        Text(LocalizationManager.shared.localized("tab_farm"))
                    } icon: {
                        Image(systemName: "leaf.fill")
                    }
                }
                .tag(0)

            BreedingLabView()
                .environmentObject(farmViewModel)
                .environmentObject(breedingViewModel)
                .environmentObject(bestiaryViewModel)
                .tabItem {
                    Label {
                        Text(LocalizationManager.shared.localized("tab_breed"))
                    } icon: {
                        Image(systemName: "sparkles")
                    }
                }
                .tag(1)

            ShopView()
                .environmentObject(economyManager)
                .environmentObject(farmViewModel)
                .tabItem {
                    Label {
                        Text(LocalizationManager.shared.localized("tab_shop"))
                    } icon: {
                        Image(systemName: "bag.fill")
                    }
                }
                .tag(2)

            AuctionHouseView()
                .environmentObject(auctionViewModel)
                .environmentObject(economyManager)
                .environmentObject(farmViewModel)
                .environmentObject(bestiaryViewModel)
                .tabItem {
                    Label {
                        Text(LocalizationManager.shared.localized("tab_auction"))
                    } icon: {
                        Image(systemName: "storefront.fill")
                    }
                }
                .tag(3)
        }
        .tint(Color(hex: 0xF39C12))
        .onAppear {
            bestiaryViewModel.loadEntries()
            AdMobManager.shared.markSessionStarted()
            configureTabBarAppearance()
        }
        .onChange(of: scenePhase) { newPhase in
            switch newPhase {
            case .background:
                lastBackgroundDate = Date().timeIntervalSince1970
            case .active:
                let elapsed = Date().timeIntervalSince1970 - lastBackgroundDate
                if elapsed >= 4 * 3600 {
                    AdMobManager.shared.presentInterstitialIfReady()
                }
            default:
                break
            }
        }
    }

    // MARK: - Tab Bar Appearance

    private func configureTabBarAppearance() {
        let woodDark = UIColor(red: 0.23, green: 0.14, blue: 0.06, alpha: 1.0)
        let woodBorder = UIColor(red: 0.42, green: 0.25, blue: 0.12, alpha: 1.0)

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = woodDark

        // Top separator line (wood border)
        appearance.shadowColor = woodBorder

        // Normal item color
        let normalAttrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(red: 0.62, green: 0.50, blue: 0.36, alpha: 1.0)
        ]
        // Selected item color (warm gold)
        let selectedAttrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(red: 0.95, green: 0.61, blue: 0.07, alpha: 1.0)
        ]

        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttrs
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttrs
        appearance.stackedLayoutAppearance.normal.iconColor =
            UIColor(red: 0.62, green: 0.50, blue: 0.36, alpha: 1.0)
        appearance.stackedLayoutAppearance.selected.iconColor =
            UIColor(red: 0.95, green: 0.61, blue: 0.07, alpha: 1.0)

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
