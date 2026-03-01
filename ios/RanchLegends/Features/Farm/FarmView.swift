import SwiftUI

struct FarmView: View {
    @EnvironmentObject var viewModel: FarmViewModel
    @Binding var selectedTab: Int
    @State private var selectedAnimal: Animal?
    @State private var showSettings = false
    @State private var showBestiary = false
    @State private var isWatchingAd = false
    @State private var showRewardToast = false
    @StateObject private var bestiaryVM = BestiaryViewModel()

    private let gridColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                // ── Sky ──────────────────────────────────────────────
                LinearGradient(
                    colors: viewModel.timeOfDay.skyGradient,
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // ── Clouds ───────────────────────────────────────────
                cloudLayer
                    .ignoresSafeArea()

                // ── Grass strip ──────────────────────────────────────
                LinearGradient(
                    colors: viewModel.timeOfDay.grassColors,
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 100)
                .ignoresSafeArea(edges: .bottom)

                // ── Content ──────────────────────────────────────────
                VStack(spacing: 0) {
                    headerBar
                        .padding(.horizontal, 14)
                        .padding(.top, 8)
                        .padding(.bottom, 10)

                    if viewModel.goldBalance < 1000 {
                        adRewardBanner
                            .padding(.bottom, 8)
                    }

                    if !viewModel.isEmpty {
                        sectionLabel
                    }

                    if viewModel.isEmpty {
                        emptyState
                    } else {
                        animalContent
                    }

                    BannerAdView()
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                viewModel.fetchAnimals()
                viewModel.updateTimeOfDay()
            }
            .overlay(alignment: .top) {
                if showRewardToast {
                    rewardToast
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .padding(.top, 60)
                        .zIndex(99)
                }
            }
            .animation(.spring(response: 0.35), value: showRewardToast)
            .sheet(item: $selectedAnimal) { animal in
                AnimalDetailView(animal: animal, onRequestBreed: {
                    selectedTab = 1
                }, onRequestAuction: {
                    selectedTab = 3
                })
                    .environmentObject(viewModel)
            }
            .sheet(isPresented: $showBestiary) {
                BestiaryView()
                    .environmentObject(bestiaryVM)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environmentObject(LocalizationManager.shared)
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Header (Game HUD)

    private var headerBar: some View {
        HStack(spacing: 8) {
            // Animal count
            HStack(spacing: 4) {
                Text("🐾")
                    .font(.system(size: 13))
                Text("\(viewModel.animalCount)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(DesignTokens.Colors.parchment)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(DesignTokens.Colors.woodDark)
                    .overlay(Capsule().stroke(DesignTokens.Colors.woodLight.opacity(0.5), lineWidth: 1))
            )

            Spacer()

            // Sort
            Menu {
                ForEach(SortOption.allCases, id: \.self) { option in
                    Button {
                        viewModel.sortOption = option
                        viewModel.fetchAnimals()
                    } label: {
                        HStack {
                            Text(option.label)
                            if viewModel.sortOption == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                hudCircleButton(icon: "arrow.up.arrow.down")
            }

            GoldBalanceView(size: .compact)

            Button { showBestiary = true } label: {
                hudCircleButton(icon: "books.vertical.fill")
            }

            Button { showSettings = true } label: {
                hudCircleButton(icon: "gearshape.fill")
            }
        }
    }

    private func hudCircleButton(icon: String) -> some View {
        Image(systemName: icon)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(DesignTokens.Colors.parchment)
            .frame(width: 34, height: 34)
            .background(
                Circle()
                    .fill(DesignTokens.Colors.woodDark)
                    .overlay(Circle().stroke(DesignTokens.Colors.woodLight.opacity(0.5), lineWidth: 1))
            )
    }

    // MARK: - Section Label

    private var sectionLabel: some View {
        HStack(spacing: 6) {
            Text(LocalizationManager.shared.localized("farm_my_ranch"))
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.35), radius: 1, x: 0, y: 1)
            Text("· \(viewModel.animalCount)")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.65))
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle()
                    .fill(DesignTokens.Colors.woodDark.opacity(0.5))
                    .frame(width: 80, height: 80)
                Image(systemName: "leaf.fill")
                    .font(.system(size: 36))
                    .foregroundColor(DesignTokens.Colors.parchment)
            }
            Text(LocalizationManager.shared.localized("farm_empty"))
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .shadow(color: .black.opacity(0.3), radius: 2)
            Button {
                selectedTab = 2
                NotificationCenter.default.post(name: .openShopAnimalsTab, object: nil)
            } label: {
                Text(LocalizationManager.shared.localized("farm_get_chicken"))
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(DesignTokens.Colors.parchment)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 13)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(DesignTokens.Colors.woodMid)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(DesignTokens.Colors.woodLight, lineWidth: 1.5)
                            )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
            }
            Spacer()
        }
    }

    // MARK: - Animal Grid

    private var animalContent: some View {
        ScrollView {
            LazyVGrid(columns: gridColumns, spacing: 10) {
                ForEach(viewModel.animals) { animal in
                    AnimalCardView(animal: animal)
                        .onTapGesture { selectedAnimal = animal }
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 120)
        }
    }

    // MARK: - Ad Reward Banner (shown when gold < 1,000)

    private var adRewardBanner: some View {
        Button {
            guard !isWatchingAd else { return }
            isWatchingAd = true
            AdMobManager.shared.presentRewarded { success in
                Task { @MainActor in
                    if success {
                        viewModel.grantAdReward()
                        withAnimation { showRewardToast = true }
                        try? await Task.sleep(for: .seconds(2.2))
                        withAnimation { showRewardToast = false }
                    }
                    isWatchingAd = false
                }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isWatchingAd ? "hourglass" : "play.rectangle.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: 0xFFD700))

                Text(isWatchingAd
                     ? LocalizationManager.shared.localized("farm_ad_loading")
                     : LocalizationManager.shared.localized("farm_watch_ad_reward"))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(DesignTokens.Colors.parchment)

                Spacer()

                Text(LocalizationManager.shared.localized("farm_ad_reward_amount"))
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: 0xFFD700))

                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(DesignTokens.Colors.parchment.opacity(0.5))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(DesignTokens.Colors.woodDark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: 0xFFD700).opacity(0.45), lineWidth: 1.5)
                    )
            )
            .opacity(isWatchingAd ? 0.6 : 1.0)
        }
        .disabled(isWatchingAd)
        .padding(.horizontal, 14)
    }

    // MARK: - Reward Toast

    private var rewardToast: some View {
        HStack(spacing: 8) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(Color(hex: 0xFFD700))
            Text(LocalizationManager.shared.localized("farm_ad_reward_amount"))
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
            Text(LocalizationManager.shared.localized("farm_reward_received"))
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.85))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 11)
        .background(
            Capsule()
                .fill(Color(hex: 0x1A3D24).opacity(0.92))
                .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
        )
    }

    // MARK: - Cloud Layer

    private var cloudLayer: some View {
        GeometryReader { geo in
            ZStack {
                pixelCloud(width: 82, height: 32)
                    .position(x: geo.size.width * 0.14, y: 88)
                    .opacity(0.82)
                pixelCloud(width: 60, height: 24)
                    .position(x: geo.size.width * 0.61, y: 60)
                    .opacity(0.70)
                pixelCloud(width: 72, height: 28)
                    .position(x: geo.size.width * 0.87, y: 108)
                    .opacity(0.75)
            }
        }
    }

    private func pixelCloud(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Capsule()
                .fill(Color.white)
                .frame(width: width, height: height)
            Circle()
                .fill(Color.white)
                .frame(width: height * 1.5, height: height * 1.5)
                .offset(x: -width * 0.14, y: -height * 0.45)
            Circle()
                .fill(Color.white)
                .frame(width: height * 1.1, height: height * 1.1)
                .offset(x: width * 0.22, y: -height * 0.35)
        }
    }
}
