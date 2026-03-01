# Milestone 2 Complete — Farm Screen & Animal Display

## What was built

### New Files Created
```
ios/RanchLegends/Core/Rendering/SpriteRenderer.swift
ios/RanchLegends/Core/ViewModels/FarmViewModel.swift
ios/RanchLegends/Features/Farm/FarmView.swift
ios/RanchLegends/Features/Farm/AnimalCardView.swift
ios/RanchLegends/Features/AnimalDetail/AnimalDetailView.swift
ios/RanchLegends/Features/AnimalDetail/LineageTreeView.swift
ios/RanchLegends/Features/Shared/GoldBalanceView.swift
ios/RanchLegends/Resources/Localizable/en.lproj/Localizable.strings
ios/RanchLegends/Resources/Localizable/ko.lproj/Localizable.strings
ios/RanchLegends/Resources/Localizable/ja.lproj/Localizable.strings
ios/RanchLegends/Resources/Localizable/zh-Hans.lproj/Localizable.strings
ios/RanchLegends/Resources/Localizable/es.lproj/Localizable.strings
```

### Modified Files
```
ios/RanchLegends/App/ContentView.swift — FarmPlaceholderView → FarmView + FarmViewModel, tab labels localized
```

## Sprite sheet format & naming convention

Expected format: `{speciesId}_{sizeTier}.png` (e.g., `chicken_medium.png`, `mooncat_large.png`)

Sprite sheet row layout:
- Row 0: Idle (4 frames, 4 FPS)
- Row 1: Walk (4 frames, 8 FPS)
- Row 2: Eat (3 frames, 6 FPS)
- Row 3: Happy (3 frames, 6 FPS)
- Row 4: Sleep (2 frames, 2 FPS)

**Current implementation**: No actual sprite sheets loaded. All sprites render as **colored rectangle placeholders** with:
- Grade-based primary color (Common=#A0A0A0, Uncommon=#4CAF50, Rare=#2196F3, Epic=#9C27B0, Legendary=#FFD700)
- ColorVariant-based secondary color overlay
- Species ID initial letters displayed as text overlay
- Size tier scales the sprite via `SizeTier.spriteScale` multiplier

To load real assets: implement `UIImage`-based sprite sheet parsing in `SpriteRenderer.swift`, replacing the `SpriteView` body with actual texture frames.

## Color variant implementation

Placeholder colored squares with variant-specific rendering:
- **Normal**: Grade color only, no badge
- **Spotted**: Brown (#8B4513) secondary, brown circle badge
- **Melanistic**: Near-black (#1A1A1A) secondary, dark circle badge
- **Albino**: White (#FAFAFA) secondary, white badge with pink outline
- **Golden**: Gold (#FFD700) secondary + shimmer animation overlay, gold badge
- **Shiny**: Rainbow `AngularGradient` cycling overlay (2s loop), rainbow badge with color cycling

When real sprites are available, replace palette swap in `SpriteView` with `SKShader` or pixel manipulation in `SpriteRenderer`.

## Localization key naming convention

Keys follow a prefix-based naming convention:
- `app_*` — App identity (tagline, subtitle)
- `farm_*` — Farm screen UI
- `action_*` — Animal interaction actions
- `stat_*` — Stat labels
- `stage_*` — Growth stages
- `detail_*` — Animal detail screen
- `grade_*` — Grade names
- `result_*` — Hatch result text
- `variant_*` — Color variant names/discovery
- `err_*` — Error & empty states
- `tab_*` — Tab bar labels
- `btn_*` — General buttons
- `term_*` — Glossary/terminology

All keys use `NSLocalizedString(key, comment: "")` via `LocalizationManager.shared.localized(_:)`.

## Architecture decisions

1. **FarmViewModel** is `@MainActor` `ObservableObject`, injected via `.environmentObject()` from ContentView
2. **Gold balance** persisted in UserDefaults (key: `com.ranchlegends.goldBalance`, default: 500)
3. **Time-of-day** computed from real device time: Dawn(6-10), Day(10-16), Dusk(16-20), Night(20-6)
4. **Grid/List toggle** using `ViewMode` enum, LazyVGrid (2 columns) vs LazyVStack
5. **Sort options**: newest (discoveredAt desc), grade (desc), name (asc)
6. **LineageTreeView** uses recursive approach: fetches parentA/parentB from CoreData, then their parents (2 generations deep)
7. **AnimalCardView** supports both grid (~150×170pt) and list (~80pt height) display modes
8. **SpriteView** is pure SwiftUI (no SpriteKit dependency in M2) — ready for SpriteKit migration when real assets arrive
9. **Color(hex:)** extension added in SpriteRenderer.swift, available project-wide

## Known issues / deferred

- No actual sprite sheet assets — all sprites are colored placeholder rectangles
- SpriteKit integration deferred until real PNG sprite sheets are available
- Breed button on AnimalDetailView is disabled (M3)
- Quick Sell / List at Auction buttons disabled (M5)
- "Get a Chicken" empty-state button disabled (M5 shop)
- Particle effects for Legendary/Epic cards are simplified (opacity overlay only, no SKEmitterNode)
- Dark mode uses in-game time-of-day colors, not iOS system dark mode (v1.1)
- `FarmPlaceholderView` struct still exists in ContentView.swift but no longer used as tab content

## Next: Milestone 3 — BreedingView

Starting point:
- Create `Features/Breeding/BreedingLabView.swift`
- Wire Breed tab from placeholder to real BreedingLabView
- Implement `AnimalPickerView` (filterable by family, growth stage, cooldown)
- Implement `ItemPickerView` (from ItemRepository)
- Connect `BreedingEngine.breed()` with probability preview and result flow
- Create `HatchResultView` with grade-appropriate reveal animation
- Add `BreedingCooldownManager` for per-animal cooldown tracking
