# M6 Handoff: AdMob Integration, Localization & Settings

## Created Files

| File | Path | Description |
|------|------|-------------|
| AdMobManager | `Core/Ads/AdMobManager.swift` | @MainActor singleton ObservableObject; rewarded ad (preload + present + callback); interstitial (preload + presentIfReady); BannerAdView (UIViewRepresentable stub); frequency cap (5min cooldown, max 4/session); first-session shield; `#if canImport(GoogleMobileAds)` conditional compilation |
| NotificationManager | `Core/Notifications/NotificationManager.swift` | @MainActor singleton ObservableObject; requestPermission async; scheduleBreedingComplete; scheduleAuctionResult; scheduleDailyReward (10 AM); cancelNotification; isPermissionGranted @Published |
| SettingsView | `Features/Settings/SettingsView.swift` | NavigationStack + List; language picker (5 languages); sound effects toggle (AppStorage); notifications toggle (with permission request); app version + credits |
| SettingsViewModel | `Features/Settings/SettingsViewModel.swift` | @MainActor ObservableObject; soundEnabled (AppStorage); notificationsEnabled; toggleNotifications with permission flow; appVersion from Bundle |

## Modified Files

| File | Change |
|------|--------|
| `Core/LocalizationManager.swift` | Upgraded to runtime language switching: `loadBundle()` loads correct `.lproj` bundle per `currentLanguage`; `localized()` reads from language-specific bundle with English fallback; added `t()` alias |
| `Core/ViewModels/BreedingViewModel.swift` | Added `adBoostActive: Bool` and `sessionHatchCount: Int`; breed() passes `bonusRareChance: 0.05` when ad boost active; increments sessionHatchCount on collectResult; schedules breeding complete notification via NotificationManager |
| `Features/Breeding/BreedingLabView.swift` | Added `@StateObject adManager`; ad boost section (Watch Ad button → +5% rare chance toggle); passes `sessionHatchCount` to HatchResultView |
| `Features/Breeding/HatchResultView.swift` | Added `sessionHatchCount` param and `@StateObject adManager`; shows interstitial on dismiss when sessionHatchCount >= 3 |
| `Features/Shop/ShopView.swift` | Added `@StateObject adManager`; replaced placeholder ad section with real rewarded ad flow; `grantRandomUtilityItem()` gives random utility item on ad completion |
| `Features/Auction/AuctionResultView.swift` | Added `@StateObject adManager`; calls `presentInterstitialIfReady()` after collecting auction gold |
| `App/ContentView.swift` | Added Settings tab (tag 5) with `SettingsView`; calls `AdMobManager.shared.markSessionStarted()` on appear |
| `App/RanchLegendsApp.swift` | No changes (already injects LocalizationManager as environmentObject) |
| `en.lproj/Localizable.strings` | Added 18 keys: shop_watch_ad, shop_watch_ad_desc, shop_watch_btn, shop_ad_reward_result, breed_ad_boost, breed_ad_boost_desc, breed_watch_ad, settings_title/language/sound/notifications/game/info/version/credits/credits_text, notif_breeding_title/body, notif_auction_title/body, notif_daily_title/body |
| `ko.lproj/Localizable.strings` | Added same 18 keys (Korean translations) |
| `ja.lproj/Localizable.strings` | Translated ALL M3+M4+M5 keys from English fallback to Japanese + added 18 M6 keys |
| `zh-Hans.lproj/Localizable.strings` | Translated ALL M3+M4+M5 keys from English fallback to Chinese Simplified + added 18 M6 keys |
| `es.lproj/Localizable.strings` | Translated ALL M3+M4+M5 keys from English fallback to Spanish + added 18 M6 keys |

## AdMob Test Ad Unit IDs

| Ad Type | Test ID |
|---------|---------|
| Rewarded | `ca-app-pub-3940256099942544/1712485313` |
| Interstitial | `ca-app-pub-3940256099942544/4411468910` |
| Banner | `ca-app-pub-3940256099942544/2934735716` |

All IDs are Google's official test IDs. Replace with production IDs before App Store submission.

## Frequency Cap State

| Key/Property | Storage | Description |
|--------------|---------|-------------|
| `adFirstSessionDone` | AppStorage `"com.ranchlegends.adFirstSessionDone"` | False on first launch → no interstitials; set to true after first session |
| `interstitialLastShown` | In-memory (AdMobManager) | Date of last interstitial; resets each app launch |
| `sessionInterstitialCount` | In-memory (AdMobManager) | Count per session; resets each app launch |
| `canShowInterstitial()` | Computed | `!isFirstSession && timeSinceLast >= 5min && sessionCount < 4` |

## Ad Touchpoints

| Location | Ad Type | Trigger |
|----------|---------|---------|
| BreedingLabView | Rewarded | "Watch Ad" button → +5% rare boost for next breed |
| ShopView | Rewarded | "Watch Ad for Free Item" → random utility item granted |
| AuctionResultView | Interstitial | After collecting gold from sold auction |
| HatchResultView | Interstitial | After 3rd hatch in session (sessionHatchCount >= 3) |

## Notification Permission Flow

1. User toggles "Notifications" ON in SettingsView
2. `SettingsViewModel.toggleNotifications(true)` calls `NotificationManager.requestPermission()`
3. iOS shows system permission dialog (first time only)
4. If granted: `isPermissionGranted = true`, `scheduleDailyReward()` set for 10 AM daily
5. If denied: toggle resets to OFF
6. Breeding complete notifications scheduled automatically in `BreedingViewModel.collectResult()`

## Localization Status

All 5 languages fully translated for all keys (M1–M6):
- **en**: 177 + 18 = 195 keys (source of truth)
- **ko**: 195 keys (complete Korean translations)
- **ja**: 195 keys (complete Japanese translations — M3/M4/M5 keys were English fallback, now fully translated)
- **zh-Hans**: 195 keys (complete Chinese Simplified translations — same as ja)
- **es**: 195 keys (complete Spanish translations — same as ja)

Runtime language switching works via `LocalizationManager.setLanguage()` → reloads `.lproj` bundle → `@Published` triggers UI refresh.

## ContentView Tab Structure (M6)

```
TabView
├── Tab 0: FarmView            (farmViewModel)
├── Tab 1: BreedingLabView     (farmViewModel, breedingViewModel, bestiaryViewModel)
├── Tab 2: BestiaryView        (bestiaryViewModel)
├── Tab 3: AuctionHouseView    (auctionViewModel, economyManager, farmViewModel)
├── Tab 4: ShopView            (economyManager, farmViewModel)
└── Tab 5: SettingsView        (localizationManager)                               ← NEW
```

## Known Issues / Deferred to M7

- **Google Mobile Ads SDK not installed**: All ad code uses `#if canImport(GoogleMobileAds)`. In stub mode, rewarded ads always succeed (return `true`), interstitials are no-ops, banners show gray placeholder. Install SDK via SPM/CocoaPods before production.
- **Banner ad placement**: BannerAdView component exists but is not placed on any screen yet. FarmView + BestiaryView placement deferred to M7 polish.
- **Sound effects toggle**: AppStorage key `"com.ranchlegends.soundEnabled"` is saved but no audio system exists yet. Wire to SFX manager in M7.
- **App resume interstitial**: "After 4h background" interstitial trigger not implemented. Requires ScenePhase monitoring in M7.
- **Daily reward content**: Notification scheduled but no actual reward-claim flow exists. M7 tutorial can introduce daily login reward.
- **Notification localization refresh**: Scheduled notification text is set at schedule time using current language. If user changes language, already-scheduled notifications retain old language text.

## M7 Starting Point: Tutorial + Polish + App Store

1. **Tutorial flow**: Onboarding TutorialView for new users
2. **Visual polish**: Screen transitions, haptic feedback, particle effects
3. **Performance**: SpriteKit optimization, CoreData fetch tuning
4. **Sound system**: Wire soundEnabled toggle to SFX manager
5. **Banner ads**: Place BannerAdView on FarmView + BestiaryView
6. **App Store**: Icon, screenshots, descriptions, TestFlight build
