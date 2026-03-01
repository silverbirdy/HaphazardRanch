# Ranch Legends iOS — Development Milestone Plan

> **Purpose**: Each milestone is scoped to fit within a single 150k–200k token context window.
> At the end of every milestone, the developer writes a `HANDOFF.md` snapshot so the next session can resume instantly with zero ambiguity.

---

## Architecture Overview (Read Before Any Milestone)

```
Ranch Legends/
├── App/
│   ├── Ranch LegendsApp.swift
│   └── ContentView.swift          # Root TabView
├── Core/
│   ├── Models/                    # CoreData entities + Swift structs
│   ├── Engine/                    # Breeding, Genetics, Auction, Economy
│   ├── Persistence/               # CoreDataStack, Repositories
│   └── Extensions/
├── Features/
│   ├── Farm/                      # Home screen
│   ├── Breeding/                  # Breeding lab
│   ├── Bestiary/                  # Pokédex
│   ├── Auction/                   # NPC auction + instant sell
│   ├── Shop/                      # Item & animal shop
│   ├── AnimalDetail/              # Profile, lineage tree
│   └── Settings/                  # Language, prefs
├── Resources/
│   ├── Sprites/                   # Pixel art assets (PNG sprite sheets)
│   ├── Localizable/               # en/ko/ja/zh-Hans/es .strings
│   └── Data/                      # animals.json, items.json
└── Tests/
    ├── EngineTests/               # Breeding + genetics probability tests
    └── UITests/
```

**Tech Stack**
- Language: Swift 5.9+
- UI: SwiftUI
- Persistence: CoreData
- Ads: Google Mobile Ads SDK (AdMob)
- Minimum iOS: 16.0
- Pixel art rendering: SpriteKit (within SwiftUI via `SpriteView`)
- Localization: `Localizable.strings` × 5 languages

---

## Milestone 1 — Foundation & Core Engine
**Estimated context usage: ~120k tokens**
**Goal**: Runnable app shell + all data models + breeding probability engine (no UI beyond skeleton).

### Scope
- [ ] Xcode project setup (SwiftUI, CoreData, folder structure as above)
- [ ] CoreData schema: `AnimalEntity`, `ItemEntity`, `BreedingRecordEntity`, `BestiaryEntryEntity`
- [ ] Swift value types: `Animal`, `AnimalGrade`, `ColorVariant`, `SizeTier`, `Item`, `GeneticRecord`
- [ ] Seed data loader: parse `animals.json`, `items.json` on first launch
- [ ] `BreedingEngine.swift` — core probability engine
  - `breed(parentA:, parentB:, item:) -> BreedingResult`
  - Grade probability roll
  - Color variant inheritance roll
  - Size determination
  - Generation calculation
- [ ] `GeneticsEngine.swift` — lineage + inheritance
  - Color gene inheritance probability tables
  - Generation depth tracking (cap Gen 6)
  - Purity score calculation
- [ ] Unit tests for BreedingEngine (100+ probability cases)
- [ ] Root `TabView` shell (5 tabs, empty placeholder views)
- [ ] Basic `LocalizationManager.swift` (reads iOS locale, falls back to EN)

### Key Files Produced
```
Ranch LegendsApp.swift
ContentView.swift (TabView shell)
Core/Models/Animal.swift
Core/Models/Item.swift
Core/Models/GeneticRecord.swift
Core/Engine/BreedingEngine.swift
Core/Engine/GeneticsEngine.swift
Core/Persistence/CoreDataStack.swift
Core/Persistence/AnimalRepository.swift
Resources/Data/animals.json         ← ALL 1000 outcomes
Resources/Data/items.json           ← ALL items
Tests/EngineTests/BreedingEngineTests.swift
```

### Acceptance Criteria
- App launches without crash
- `BreedingEngine.breed(chicken, chicken, nil)` returns correct probability distribution
- Genetic inheritance unit tests pass
- All JSON data loads correctly on first launch

### Handoff Template (write to `HANDOFF-M1.md` when done)
```markdown
## Milestone 1 Complete
### What was built
- [list files created]
### Data schema (CoreData entities + fields)
- [paste entity definitions]
### Engine API
- [paste BreedingEngine + GeneticsEngine public interfaces]
### Known issues / deferred
- [list anything deferred]
### Next: Milestone 2 starting point
- Start with FarmView.swift
- Sprite sheet format: [confirm format here]
```

---

## Milestone 2 — Farm Screen & Animal Display
**Estimated context usage: ~150k tokens**
**Goal**: Full farm home screen + animal card + animal detail screen with lineage tree.

### Prerequisites
- Milestone 1 complete and `HANDOFF-M1.md` present

### Scope
- [ ] `FarmView.swift` — main home screen
  - Pixel art farm background (time-of-day variants: morning/day/evening/night)
  - Animal grid/list toggle
  - Animal count + gold balance header
  - Empty state ("Your farm is empty. Start with a Chicken!")
- [ ] `AnimalCardView.swift` — reusable card component
  - Pixel art sprite rendering via SpriteKit
  - Grade glow border (color per grade)
  - Variant badge overlay (Albino shimmer, Golden glow, Shiny color-cycle animation)
  - Size reflected in card dimensions
  - Generation badge (G1/G2/G3+)
- [ ] `AnimalDetailView.swift`
  - Full stats display
  - Lineage family tree (2 generations, SwiftUI canvas)
  - Genetic traits list (inherited genes)
  - Action buttons: [Breed] [Sell Instantly] [List on Auction]
- [ ] `SpriteRenderer.swift` — pixel art sprite sheet parser
  - Load sprite sheet PNG
  - Extract frame by animal ID + animation state
  - Color palette swap for variants (shader or pixel-replace)
- [ ] `GoldBalanceView.swift` — persistent gold display
- [ ] Localization: all FarmView + AnimalDetailView strings wired to Localizable.strings

### Key Files Produced
```
Features/Farm/FarmView.swift
Features/Farm/AnimalCardView.swift
Features/AnimalDetail/AnimalDetailView.swift
Features/AnimalDetail/LineageTreeView.swift
Core/Rendering/SpriteRenderer.swift
Resources/Localizable/en.lproj/Localizable.strings
Resources/Localizable/ko.lproj/Localizable.strings
Resources/Localizable/ja.lproj/Localizable.strings
Resources/Localizable/zh-Hans.lproj/Localizable.strings
Resources/Localizable/es.lproj/Localizable.strings
```

### Acceptance Criteria
- Farm screen shows owned animals as pixel art cards
- Tapping a card opens detail with lineage tree
- Color variants render with correct palette + animation
- All UI text displays in correct language based on iOS setting

### Handoff Template → `HANDOFF-M2.md`
```markdown
## Milestone 2 Complete
### Sprite sheet format & naming convention
### Color variant palette swap implementation (shader vs pixel-replace)
### Localization key naming convention used
### Known rendering issues
### Next: Milestone 3 — BreedingView
```

---

## Milestone 3 — Breeding Lab
**Estimated context usage: ~170k tokens**
**Goal**: Full breeding screen, item selection, probability animation, result reveal, egg hatching.

### Prerequisites
- `HANDOFF-M1.md` + `HANDOFF-M2.md`

### Scope
- [ ] `BreedingLabView.swift` — main breeding screen
  - Parent A + Parent B selector slots
  - Item slot (optional, shows locked state if no item)
  - "Possible Outcomes" preview panel (shows probability breakdown)
  - Breed button (disabled until 2 parents selected)
- [ ] `AnimalPickerView.swift` — scrollable owned animal selector
  - Filterable by category (Poultry / Mammal / Reptile / Mythical)
  - Shows breeding cooldown timer if animal is on cooldown
- [ ] `ItemPickerView.swift` — item selector with effect description
- [ ] `BreedingAnimationView.swift` — breeding in progress
  - Pixel art animation (parents + sparkle/heart/magic effects)
  - Timer countdown or instant (based on grade)
  - Rewarded ad offer: "Boost rare chance +5% — Watch Ad" (optional banner)
- [ ] `HatchResultView.swift` — egg crack + reveal animation
  - Grade-appropriate reveal effect (Common: simple crack, Legendary: full screen particle burst)
  - New animal display with stats
  - Genetic record auto-saved
- [ ] `BreedingCooldownManager.swift` — timer management per animal
- [ ] `BreedingHistoryView.swift` — log of past breedings

### Key Files Produced
```
Features/Breeding/BreedingLabView.swift
Features/Breeding/AnimalPickerView.swift
Features/Breeding/ItemPickerView.swift
Features/Breeding/BreedingAnimationView.swift
Features/Breeding/HatchResultView.swift
Features/Breeding/BreedingCooldownManager.swift
Features/Breeding/BreedingHistoryView.swift
```

### Acceptance Criteria
- Can select 2 animals + optional item and start breeding
- Probability preview shows correct percentages from BreedingEngine
- Result matches probability distribution (testable via simulation)
- Genetic record saved correctly after hatch
- Rewarded ad prompt appears (non-blocking)

### Handoff Template → `HANDOFF-M3.md`
```markdown
## Milestone 3 Complete
### Breeding animation: what was implemented vs deferred
### Rewarded ad integration status (stub vs real SDK)
### Cooldown timer implementation details
### BreedingEngine call site pattern
### Next: Milestone 4 — Bestiary + Genetics
```

---

## Milestone 4 — Bestiary & Genetic Profiles
**Estimated context usage: ~130k tokens**
**Goal**: Full Pokédex-style bestiary + deep genetic profile view.

### Prerequisites
- `HANDOFF-M1.md` through `HANDOFF-M3.md`

### Scope
- [ ] `BestiaryView.swift` — main Pokédex screen
  - Grid of all ~45 base species + discoverable variants
  - Locked entries show silhouette + "???" name
  - Unlocked entries show sprite + name + grade + first-discovered date
  - Filter by category + grade
  - Completion counter (e.g., "42 / 200 discovered")
- [ ] `BestiaryDetailView.swift` — single species detail
  - Lore/flavor text (from copy-sheet, 5 languages)
  - All color variants discovered/undiscovered
  - Known breeding recipes that can produce this animal
  - Auction price history (local, last 10 sales)
- [ ] `GeneticProfileView.swift` — per-animal genetics deep dive
  - Full family tree (up to Gen 6)
  - Visible inherited trait list (e.g., Albino / parent-origin / generation lineage)
  - Gene expression visualization
  - Inheritance probability for next breeding
  - "Genetic value score" for auction
- [ ] `BestiaryProgressView.swift` — milestone tracker
  - % completion per category
  - Reward unlocks at 25% / 50% / 75% / 100%
- [ ] Bestiary unlock notification trigger (after hatch)

### Key Files Produced
```
Features/Bestiary/BestiaryView.swift
Features/Bestiary/BestiaryDetailView.swift
Features/Bestiary/GeneticProfileView.swift
Features/Bestiary/BestiaryProgressView.swift
Core/Persistence/BestiaryRepository.swift
```

### Acceptance Criteria
- New animal from hatching auto-registers in bestiary
- Locked entries show silhouette until discovered
- Family tree renders correctly for Gen 3+ animals
- Genetic profile shows inherited traits for non-normal variants (e.g., Albino)
- Completion milestones trigger reward

### Handoff Template → `HANDOFF-M4.md`
```markdown
## Milestone 4 Complete
### Bestiary data model: how unlock state is persisted
### Family tree rendering approach (Canvas vs recursive VStack)
### Locked silhouette generation method
### Next: Milestone 5 — Auction + Shop
```

---

## Milestone 5 — Auction House & Shop
**Estimated context usage: ~160k tokens**
**Goal**: Full NPC simulation auction + instant sell + item/animal shop.

### Prerequisites
- `HANDOFF-M1.md` through `HANDOFF-M4.md`

### Scope
- [ ] `AuctionHouseView.swift` — main auction screen
  - Active listings (player's own)
  - Browse available animals (NPC-listed + player-listed)
  - Start auction flow
- [ ] `ListAnimalView.swift` — create listing
  - Set starting price (suggested based on grade/size/variant)
  - Auction duration selector (30s simulation vs timed)
- [ ] `AuctionSimulationEngine.swift`
  - NPC bidder count formula: f(grade, size, colorVariant)
  - Bid increment algorithm
  - Animated bid feed (NPC names + amounts appearing in sequence)
  - Final result: sold price + winner NPC name
- [ ] `AuctionResultView.swift` — won/lost + gold update
- [ ] `InstantSellEngine.swift` — market price calculator
  - `calculateMarketPrice(animal:) -> Int`
  - Formula: Base × SizeMultiplier × RarityMultiplier × ColorVariantMultiplier
- [ ] `ShopView.swift`
  - Items tab: all items with prices, descriptions, "how to use"
  - Animals tab: starter animals for purchase (Chicken always available)
  - Gold display + purchase flow
  - "Watch ad for free item" slot (rewarded ad)
- [ ] `EconomyManager.swift` — gold balance, transaction history, gold sink triggers

### Key Files Produced
```
Features/Auction/AuctionHouseView.swift
Features/Auction/ListAnimalView.swift
Features/Auction/AuctionResultView.swift
Features/Shop/ShopView.swift
Core/Engine/AuctionSimulationEngine.swift
Core/Engine/InstantSellEngine.swift
Core/Engine/EconomyManager.swift
```

### Acceptance Criteria
- Listing an animal triggers NPC bidding simulation with animation
- Sold price matches formula within expected range
- Instant sell calculates correct price per formula
- Gold correctly updates after all transactions
- Shop purchases deduct gold and add item/animal to inventory

### Handoff Template → `HANDOFF-M5.md`
```markdown
## Milestone 5 Complete
### AuctionSimulationEngine: NPC count + bid formula constants used
### EconomyManager: gold sink triggers implemented
### InstantSellEngine price formula final constants
### Next: Milestone 6 — AdMob + Localization + Settings
```

---

## Milestone 6 — AdMob Integration, Localization & Settings
**Estimated context usage: ~140k tokens**
**Goal**: Live ads, all 5 languages wired, settings screen, push notifications.

### Prerequisites
- `HANDOFF-M1.md` through `HANDOFF-M5.md`
- AdMob account + App ID + Ad Unit IDs ready

### Scope
- [ ] `AdMobManager.swift` — singleton ad manager
  - Rewarded ad: preload + present + completion callback
  - Interstitial: preload + trigger points wired
  - Banner: persistent bottom banner on FarmView + BestiaryView
  - Frequency cap enforcement (1 interstitial / 5 min, max 4/session)
  - First-session shield (no interstitials in session 1)
  - Offline graceful fallback
- [ ] Wire all rewarded ad touchpoints:
  - BreedingLab: +5% rare chance boost
  - Shop: free daily item
  - Auction: retry at no cost
- [ ] Wire all interstitial touchpoints:
  - Post-hatch result (after 3rd breed in session)
  - Post-auction completion
  - App resume after 4h
- [ ] `LocalizationManager.swift` finalize
  - Auto-detect iOS system language
  - Runtime language switch (no app restart)
  - Fallback chain: user pref → iOS locale → EN
- [ ] Wire all `Localizable.strings` keys across all 5 languages
  - Verify CJK rendering (SF Pro supports all)
  - Test Spanish text expansion (UI must not clip)
- [ ] `SettingsView.swift`
  - Language picker (EN / 한국어 / 日本語 / 中文 / Español)
  - Sound toggle, notification toggle
  - App version, credits
- [ ] Push notification setup (`UNUserNotificationCenter`)
  - Breeding complete notification
  - Auction result notification
  - Daily reward reminder (opt-in)

### Key Files Produced
```
Features/Settings/SettingsView.swift
Core/Ads/AdMobManager.swift
Core/Localization/LocalizationManager.swift
Resources/Localizable/ (all 5 .strings files — fully wired)
```

### Acceptance Criteria
- Rewarded ads load and reward player on completion
- Interstitials fire at correct trigger points, respect frequency caps
- Language switch in Settings immediately updates all UI text
- CJK characters render without cutoff
- Push notifications fire correctly

### Handoff Template → `HANDOFF-M6.md`
```markdown
## Milestone 6 Complete
### AdMob App ID + Ad Unit IDs (or test IDs) used
### Frequency cap state: where is it persisted?
### Any localization keys missing / hardcoded strings remaining
### Notification permission flow: what was implemented
### Next: Milestone 7 — Tutorial + Polish + App Store
```

---

## Milestone 7 — Tutorial, Polish & App Store Submission
**Estimated context usage: ~150k tokens**
**Goal**: Onboarding tutorial, visual polish, performance, App Store submission.

### Prerequisites
- `HANDOFF-M1.md` through `HANDOFF-M6.md`

### Scope
- [ ] `TutorialView.swift` — onboarding flow
  - Step 1: Welcome + meet your first Chicken
  - Step 2: Farm basics (feed, wait, collect)
  - Step 3: Breeding intro (select two chickens)
  - Step 4: First hatch reveal (guaranteed Common result)
  - Step 5: Bestiary registration moment
  - Step 6: Auction intro (sell first animal)
  - Step 7: Item system teaser
  - Skip option after step 2
- [ ] Performance pass
  - Profile on iPhone 12 (minimum target)
  - Sprite sheet memory optimization
  - CoreData fetch request optimization (NSFetchedResultsController)
  - Limit active SpriteKit nodes on farm screen
- [ ] Visual polish
  - Screen transition animations
  - Haptic feedback (hatch reveal, auction win, rare discovery)
  - Particle effects for Legendary hatch
  - Loading states
- [ ] App Store preparation
  - App icon (pixel art, all required sizes)
  - Screenshots × 5 languages × 3 device sizes
  - App Store description (5 languages, from copy-sheet)
  - Privacy policy (no personal data collected)
  - Age rating questionnaire
  - TestFlight build

### Key Files Produced
```
Features/Onboarding/TutorialView.swift
Resources/Assets.xcassets/AppIcon
Tests/UITests/ (smoke tests for main flows)
```

### Acceptance Criteria
- New user completes tutorial in under 3 minutes
- No crash on iPhone 12 iOS 16 in 10-minute session
- App Store connect listing ready for review
- TestFlight build installable

### Final Handoff → `HANDOFF-FINAL.md`
```markdown
## Ranch Legends — Launch Ready
### TestFlight link
### App Store Connect status
### Known bugs / post-launch backlog
### v2.0 candidates (IAP, social features, new species expansion)
```

---

## Milestone Summary

| # | Milestone | Key Deliverable | Est. Context |
|---|-----------|----------------|--------------|
| M1 | Foundation & Core Engine | BreedingEngine + GeneticsEngine + Data | ~120k |
| M2 | Farm & Animal Display | FarmView + SpriteRenderer + Localization files | ~150k |
| M3 | Breeding Lab | Full breeding flow + hatch reveal | ~170k |
| M4 | Bestiary & Genetics | Pokédex + lineage tree | ~130k |
| M5 | Auction & Shop | NPC auction sim + economy | ~160k |
| M6 | Ads + Localization + Settings | AdMob live + 5 languages wired | ~140k |
| M7 | Tutorial + Polish + Launch | Onboarding + App Store | ~150k |

## How to Resume a Milestone in a New Context

1. Read `docs/planning/ios-milestone-plan.md` (this file) — understand overall architecture
2. Read `HANDOFF-M[N-1].md` — previous milestone's completion state
3. Read the target milestone section above — scope + file list
4. Read referenced docs as needed:
   - `docs/planning/PRD.md` — product requirements
   - `docs/planning/animal-species.md` — all animals + combinations
   - `docs/planning/game-design-document.md` — balance numbers
   - `docs/planning/copy-sheet.md` — all UI strings (5 languages)
   - `docs/planning/monetization-strategy.md` — ad placement rules
   - `docs/design/ios-design-spec.md` — pixel art + UI specs
5. Begin implementation from the checklist
6. On completion, write `HANDOFF-M[N].md` before closing context
