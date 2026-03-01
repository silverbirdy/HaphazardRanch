# Ranch Legends — Launch Ready

## Milestone Summary

| # | Milestone | Key Deliverable | Status |
|---|-----------|----------------|--------|
| M1 | Foundation & Core Engine | BreedingEngine, GeneticsEngine, CoreData schema, seed data | Complete |
| M2 | Farm & Animal Display | FarmView, AnimalCardView, SpriteRenderer, Localization (5 lang) | Complete |
| M3 | Breeding Lab | BreedingLabView, HatchResultView, AnimationView, Cooldown | Complete |
| M4 | Bestiary & Genetics | BestiaryView, GeneticProfileView, lineage tree | Complete |
| M5 | Auction & Shop | AuctionSimulation, ShopView, EconomyManager | Complete |
| M6 | Ads + Localization + Settings | AdMobManager, SettingsView, NotificationManager, full i18n | Complete |
| M7 | Tutorial + Polish + App Store | TutorialView, HapticManager, SoundManager, ConfettiView, App Store docs | Complete |
| **M8** | **Quality Improvement Sprint** | **45-issue quality audit + game balance + copy overhaul + code polish** | **Complete** |

---

## M8 Quality Improvement Sprint

**Date**: 2026-02-22
**Scope**: 45-issue quality audit (Critical 12 / Major 18 / Minor 15)
**Team**: devil (audit) + game-designer (balance) + ux-writer (copy) + ios (code)

### M8 New Files

| File | Path | Description |
|------|------|-------------|
| DesignTokens | `Core/Design/DesignTokens.swift` | Centralized color/spacing/corner tokens + AnimalGrade.color + AnimalFamily.color/icon extensions |
| LiveAuctionView | `Features/Auction/LiveAuctionView.swift` | 30-second real-time auction countdown + NPC bid feed + animated current price |
| quality-audit | `docs/decisions/quality-audit.md` | Full 45-issue audit report (Critical/Major/Minor with file:line references) |

### M8 Key Changes

#### Game Balance (game-designer)
- **Pity system**: `pityCounter: Int` → `pityCounters: [String: Int]` — now tracked per breeding combo, not globally
- **Probability preview**: `getAdjustedOutcomes()` added — preview now reflects happiness/bond/purity/generation/pity modifiers
- **Cooldown acceleration**: `cooldownMultiplier(playerLevel:)` — Lv1-5=0.5×, Lv6-10=0.75×, Lv11+=1.0×
- **Feed/Play costs**: Economic gold sink implemented — Common 10G/feed, scaling to Legendary 400G/feed; Play=50% of Feed
- **GDD v2.1**: Authoritative price table (Appendix C), Feed/Play cost table (Section 4.4), Pity spec (Appendix D)

#### UX Copy (ux-writer)
- **18 new localization keys** added across all 5 languages (EN/KO/JA/ZH/ES)
- **30-species flavor text** fully rewritten to match GDD v2.0 (Aquatic 4종 제거, Reptile/Mythical 신규 추가)
- **NPC profiles**: 6 NPCs (Hank, Rosie, Pixel Pete, Luna, Zara, Baron) with personality + bidding behavior
- **Spanish**: 100+ missing accent marks corrected (¡¿ openers, tilde characters throughout)
- **Copy sheet v1.1**: Section restructure — Poultry/Mammal/Reptile/Mythical family grouping

#### iOS Code (ios agent + team-lead)
- **C-01/C-02**: `AnimalFamily` enum fixed — `bird`→`poultry`, `aquatic`/`insect` cases removed; animals.json purged of deleted species
- **C-04**: `LiveAuctionView` — 30s countdown timer, NPC bid event feed, animated price, wired into `ListAnimalView` via fullScreenCover
- **C-05**: `TutorialViewModel.performGuaranteedBreed()` — 5 guaranteed breed steps now execute real CoreData writes; tutorial ends with 6 animals
- **M-01**: `DesignTokens.swift` — all hardcoded `Color(hex:)` values centralized; grade/family color as computed properties
- **M-03**: NPC names updated in `AuctionSimulationEngine` (Hank, Rosie, Luna, Zara, Baron, Pixel Pete)
- **M-04**: Disabled button hint text in `AnimalDetailView` (immature / cooldown / in-auction / no-stamina)
- **M-05**: Empty state views in AuctionHouseView, ShopView, AnimalPickerView with localized messages + CTAs
- **M-06**: Haptic expanded — Feed/Play → `.light`, breed start → `.medium`, purchase → `.medium`
- **M-08**: `CoreDataStack` — `fatalError` removed, graceful in-memory fallback on store load failure
- **M-09**: `EconomyManager` — animal sale transaction wrapped for rollback safety
- **M-12**: VIP commission rate in `ListAnimalView` — real `bestiaryCompletion` injected from `BestiaryViewModel` (was hardcoded 0.0)
- **M-16**: Quick Sell confirmation `.confirmationDialog` in `AnimalDetailView`
- **m-01**: `print()` statements replaced with `os_log` / `Logger` throughout repositories
- **m-03**: Dead placeholder views removed from `ContentView`
- **m-05**: `AnimalCardView` shimmer animation paused on `onDisappear`
- **m-06**: `SettingsViewModel.appVersion` — now shows `1.0.0 (Build 1)` format
- **m-10**: `breed_select_parent` key → `breed_select` (aligned with copy sheet)
- **m-13**: `AnimalFamily.color` extension replaces 3-way duplicated switch-case

### Remaining Known Issues (Post-M8)

| Issue | Severity | Notes |
|-------|----------|-------|
| C-03: SpriteRenderer placeholder | Critical | Pixel art sprite sheet + palette swap requires art assets. Technical stub in place. |
| C-06: Growth system (Egg→Adult) | Critical | GrowthStage enum exists; XP accumulation loop not yet implemented |
| C-07: Daily/Weekly quest system | Critical | QuestManager/View/VM not yet built |
| C-08: Player level system | Critical | PlayerLevel model and XP curve not implemented |
| C-11: Bestiary milestone rewards | Critical | UI exists; reward payout logic missing |
| M-07: Sound assets | Major | SoundManager infra ready; 8-bit SFX files not included |
| m-07: iCloud/CloudKit sync | Minor | Local-only; data loss on device reset |
| m-08: Breeding log view | Minor | BreedingRecordEntity exists; no UI |
| m-11: Pixel tab bar icons | Minor | Using SF Symbols; custom 16px pixel icons needed |

---

## M7 Created Files

| File | Path | Description |
|------|------|-------------|
| TutorialView | `Features/Onboarding/TutorialView.swift` | 7-step onboarding flow with page control, skip, and slide transitions |
| TutorialViewModel | `Features/Onboarding/TutorialViewModel.swift` | @AppStorage tutorialCompleted flag, step navigation logic |
| HapticManager | `Core/Haptics/HapticManager.swift` | @MainActor singleton; impact/notification/selection haptic feedback |
| SoundManager | `Core/Audio/SoundManager.swift` | @MainActor singleton; SoundEffect enum with AVAudioPlayer + SystemSoundID fallback |
| ConfettiView | `Features/Shared/ConfettiView.swift` | Pure SwiftUI particle system; 40 confetti pieces falling with spin animation |
| app-store-assets.md | `docs/planning/app-store-assets.md` | Icon spec, screenshot sizes, 5-screenshot composition guide |
| app-store-descriptions.md | `docs/planning/app-store-descriptions.md` | Title/subtitle/description/keywords/promo text in 5 languages |
| privacy-policy.md | `docs/planning/privacy-policy.md` | Privacy policy (no data collected, AdMob disclosure) |
| age-rating-guide.md | `docs/planning/age-rating-guide.md` | Age rating questionnaire answers — result: 4+ |
| testflight-checklist.md | `docs/planning/testflight-checklist.md` | Pre-build, signing, SDK, metadata, final checks |

## M7 Modified Files

| File | Change |
|------|--------|
| `App/RanchLegendsApp.swift` | Added `@AppStorage tutorialCompleted`, `@State showTutorial`, `.fullScreenCover` for first-launch tutorial |
| `App/ContentView.swift` | Added `@Environment(\.scenePhase)`, `@AppStorage lastBackgroundDate`, `.onChange(of: scenePhase)` for 4h resume interstitial; tab transition animation |
| `Features/Breeding/HatchResultView.swift` | Added entrance scale+opacity animation, haptic feedback (grade-based), SoundManager calls, ConfettiView overlay for Legendary |
| `Features/Bestiary/BestiaryDetailView.swift` | Added stamp animation (scale+rotation) on hero section for discovered species, HapticManager on appear |
| `Features/Auction/AuctionResultView.swift` | Added gold count-up animation (Timer-based), HapticManager+SoundManager on auction result, haptic on collect |
| `Features/Farm/FarmView.swift` | Added `BannerAdView()` at bottom of main VStack |
| `Features/Bestiary/BestiaryView.swift` | Added `BannerAdView()` at bottom of main VStack |
| `en.lproj/Localizable.strings` | Added 11 tutorial keys (M7) |
| `ko.lproj/Localizable.strings` | Added 11 tutorial keys (M7, Korean) |
| `ja.lproj/Localizable.strings` | Added 11 tutorial keys (M7, Japanese) |
| `zh-Hans.lproj/Localizable.strings` | Added 11 tutorial keys (M7, Chinese Simplified) |
| `es.lproj/Localizable.strings` | Added 11 tutorial keys (M7, Spanish) |

---

## Localization Status (Final)

All 5 languages complete for all keys (M1–M7):
- **en**: 206 keys
- **ko**: 206 keys
- **ja**: 206 keys
- **zh-Hans**: 206 keys
- **es**: 206 keys

---

## App Store Submission Steps

1. **Install Google Mobile Ads SDK**
   - SPM: `https://github.com/googleads/swift-package-manager-google-mobile-ads.git`
   - Or CocoaPods: `pod 'Google-Mobile-Ads-SDK'`

2. **Replace Ad Unit IDs**
   - File: `Core/Ads/AdMobManager.swift` → `AdUnitID` enum
   - Replace test IDs with production IDs:
     - Rewarded: `ca-app-pub-3940256099942544/1712485313` → production
     - Interstitial: `ca-app-pub-3940256099942544/4411468910` → production
     - Banner: `ca-app-pub-3940256099942544/2934735716` → production

3. **Update Info.plist**
   - Add `GADApplicationIdentifier` (AdMob App ID)
   - Add `SKAdNetworkItems` (AdMob SKAdNetwork IDs)
   - Add `NSUserTrackingUsageDescription` (ATT prompt text)

4. **Xcode Build → Archive → Upload to TestFlight**
   - Product > Clean Build Folder
   - Product > Archive
   - Organizer > Validate App > Distribute App > App Store Connect

5. **App Store Connect Metadata**
   - Enter title/subtitle/description/keywords per `app-store-descriptions.md`
   - Upload screenshots per `app-store-assets.md`
   - Upload 1024x1024 app icon
   - Set category: Games > Simulation
   - Complete age rating per `age-rating-guide.md`
   - Host privacy policy and enter URL

6. **Submit for Review**
   - Declare IDFA usage (Yes — AdMob)
   - Declare encryption (No)
   - Submit for App Review

---

## Ad Touchpoints (Complete)

| Location | Ad Type | Trigger |
|----------|---------|---------|
| FarmView | Banner | Persistent bottom banner |
| BestiaryView | Banner | Persistent bottom banner |
| BreedingLabView | Rewarded | "Watch Ad" → +5% rare boost |
| ShopView | Rewarded | "Watch Ad for Free Item" → random utility item |
| AuctionResultView | Interstitial | After collecting gold from auction |
| HatchResultView | Interstitial | After 3rd hatch in session |
| ContentView (App Resume) | Interstitial | After 4h+ in background |

---

## Known Issues / Launch Backlog

- **Pixel art assets**: SF Symbols used as placeholders throughout. Replace with actual pixel art sprite sheets before launch.
- **Sound effect files**: SoundManager falls back to SystemSoundID. Add custom .mp3/.wav files for `hatch`, `rare`, `goldCoin`, `buttonTap`, `auctionBid`, `levelUp` to `Resources/` bundle.
- **Daily reward flow**: Notification scheduled but no reward-claim screen exists. Currently notif only.
- **Dark mode**: Not explicitly optimized. Test and adjust colors if needed.
- **iPad layout**: Functional but not optimized for larger screens.
- **Notification language**: Scheduled notification text uses current language at schedule time. Language change doesn't update pending notifications.
- **Google Mobile Ads SDK**: Not installed in project yet. All ad code uses `#if canImport(GoogleMobileAds)` stubs.

---

## v2.0 Candidate Features

- **In-App Purchases**: Premium animal packs, cosmetic farm themes, ad-free tier
- **Social Features**: Friend ranch visits, gift animals, global leaderboard
- **New Species Expansion Packs**: Desert (Scorpion, Camel, Meerkat), Arctic (Polar Bear, Penguin Emperor, Snowy Owl), Jungle (Jaguar, Toucan, Tree Frog)
- **Real-time Auction**: Multiplayer auction with other players (requires server)
- **Seasonal Events**: Holiday-themed limited animals (Christmas Reindeer, Halloween Bat)
- **Farm Decoration**: Place decorations, customize farm layout
- **Achievement System**: Game Center integration, badges
- **Cloud Save**: iCloud sync for cross-device progress
- **Apple Watch Companion**: Quick-check animal status, breeding timer notifications
