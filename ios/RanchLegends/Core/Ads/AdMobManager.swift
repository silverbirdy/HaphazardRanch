import Foundation
import os
import SwiftUI
import UIKit

#if canImport(GoogleMobileAds)
import GoogleMobileAds
#endif

private let logger = Logger(subsystem: "com.ranchlegends", category: "AdMob")

// MARK: - Ad Unit IDs (Test)

private enum AdUnitID {
    static let rewarded = "ca-app-pub-3940256099942544/1712485313"
    static let interstitial = "ca-app-pub-3940256099942544/4411468910"
    static let banner = "ca-app-pub-3940256099942544/2934735716"
}

// MARK: - AdMobManager

@MainActor
final class AdMobManager: ObservableObject {
    static let shared = AdMobManager()

    // MARK: - Published State

    @Published var isRewardedAdReady = false
    @Published var isInterstitialReady = false
    @Published var isAdAvailable = true

    // MARK: - Frequency Cap

    private static let interstitialCooldown: TimeInterval = 300 // 5 minutes
    private static let maxInterstitialsPerSession = 4
    private static let firstSessionKey = "com.ranchlegends.adFirstSessionDone"

    @AppStorage("com.ranchlegends.adFirstSessionDone") private var adFirstSessionDone = false

    private(set) var interstitialLastShown: Date?
    private(set) var sessionInterstitialCount: Int = 0

    var isFirstSession: Bool {
        !adFirstSessionDone
    }

    // MARK: - Init

    private init() {
        #if canImport(GoogleMobileAds)
        GADMobileAds.sharedInstance().start { [weak self] _ in
            Task { @MainActor in
                self?.preloadRewarded()
                self?.preloadInterstitial()
            }
        }
        #else
        // SDK not available — stub mode
        isAdAvailable = false
        #endif
    }

    // MARK: - First Session

    func markSessionStarted() {
        if isFirstSession {
            // First session: no interstitials, mark done for next session
            adFirstSessionDone = true
        }
    }

    // MARK: - Rewarded Ad

    #if canImport(GoogleMobileAds)
    private var rewardedAd: GADRewardedAd?
    #endif

    func preloadRewarded() {
        #if canImport(GoogleMobileAds)
        GADRewardedAd.load(withAdUnitID: AdUnitID.rewarded, request: GADRequest()) { [weak self] ad, error in
            Task { @MainActor in
                if let ad = ad {
                    self?.rewardedAd = ad
                    self?.isRewardedAdReady = true
                } else {
                    self?.isRewardedAdReady = false
                    logger.error("AdMob Rewarded load error: \(error?.localizedDescription ?? "unknown")")
                }
            }
        }
        #else
        isRewardedAdReady = false
        #endif
    }

    func presentRewarded(from viewController: UIViewController? = nil, completion: @escaping (Bool) -> Void) {
        #if canImport(GoogleMobileAds)
        guard let ad = rewardedAd,
              let root = viewController ?? UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow })?.rootViewController else {
            completion(false)
            return
        }

        ad.present(fromRootViewController: root) { [weak self] in
            completion(true)
            Task { @MainActor in
                self?.isRewardedAdReady = false
                self?.preloadRewarded()
            }
        }
        #else
        // Stub: show a dialog so developers can see the ad flow in the simulator
        let root = viewController ?? UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?.rootViewController

        guard let root else {
            completion(false)
            return
        }

        let alert = UIAlertController(
            title: "📺 Rewarded Ad",
            message: "Google Mobile Ads SDK is not installed.\nThis simulates a rewarded ad.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "✅ Earn Reward", style: .default) { _ in
            completion(true)
        })
        alert.addAction(UIAlertAction(title: "Skip", style: .cancel) { _ in
            completion(false)
        })
        root.present(alert, animated: true)
        #endif
    }

    // MARK: - Interstitial Ad

    #if canImport(GoogleMobileAds)
    private var interstitialAd: GADInterstitialAd?
    #endif

    func preloadInterstitial() {
        #if canImport(GoogleMobileAds)
        GADInterstitialAd.load(withAdUnitID: AdUnitID.interstitial, request: GADRequest()) { [weak self] ad, error in
            Task { @MainActor in
                if let ad = ad {
                    self?.interstitialAd = ad
                    self?.isInterstitialReady = true
                } else {
                    self?.isInterstitialReady = false
                    logger.error("AdMob Interstitial load error: \(error?.localizedDescription ?? "unknown")")
                }
            }
        }
        #else
        isInterstitialReady = false
        #endif
    }

    func canShowInterstitial() -> Bool {
        guard !isFirstSession else { return false }

        if let last = interstitialLastShown {
            guard Date().timeIntervalSince(last) >= Self.interstitialCooldown else { return false }
        }

        guard sessionInterstitialCount < Self.maxInterstitialsPerSession else { return false }

        return true
    }

    func presentInterstitialIfReady(from viewController: UIViewController? = nil) {
        guard canShowInterstitial() else { return }

        #if canImport(GoogleMobileAds)
        guard let ad = interstitialAd,
              let root = viewController ?? UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow })?.rootViewController else {
            return
        }

        ad.present(fromRootViewController: root)
        interstitialLastShown = Date()
        sessionInterstitialCount += 1
        isInterstitialReady = false
        preloadInterstitial()
        #else
        // Stub: just update cap state
        interstitialLastShown = Date()
        sessionInterstitialCount += 1
        #endif
    }
}

// MARK: - Banner Ad View (UIViewRepresentable Stub)

struct BannerAdView: View {
    var body: some View {
        #if canImport(GoogleMobileAds)
        BannerAdRepresentable()
            .frame(height: 50)
        #else
        // Stub banner placeholder
        Rectangle()
            .fill(Color.gray.opacity(0.1))
            .frame(height: 50)
            .overlay(
                Text("Ad")
                    .font(.caption2)
                    .foregroundColor(.gray.opacity(0.5))
            )
        #endif
    }
}

#if canImport(GoogleMobileAds)
struct BannerAdRepresentable: UIViewRepresentable {
    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = AdUnitID.banner
        banner.rootViewController = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?.rootViewController
        banner.load(GADRequest())
        return banner
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {}
}
#endif
