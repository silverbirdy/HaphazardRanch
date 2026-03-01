# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Ranch Legends** — a pixel-art animal breeding and collecting iOS game built with SwiftUI + SpriteKit. Runs 100% offline (no backend). Players breed animals, manage genetics, compete in live auctions, and complete a collection bestiary.

- **Platform**: iOS 16.0+, Swift 5.9
- **Bundle ID**: `com.ranchlegends.app`
- **Status**: M8 complete. Blocking items remain before App Store launch.

---

## Build & Test

**Project generation** (XcodeGen — run only when `project.yml` changes):
```bash
xcodegen generate --spec ios/project.yml
```

**CLI build for simulator:**
```bash
xcodebuild -project ios/RanchLegends.xcodeproj \
  -scheme RanchLegends \
  -destination 'platform=iOS Simulator,id=<UDID>' \
  -configuration Debug build
```

**Install & launch on booted simulator:**
```bash
xcrun simctl list devices booted          # find UDID
xcrun simctl install <UDID> path/to/RanchLegends.app
xcrun simctl launch <UDID> com.ranchlegends.app
```

**Restart simulator:**
```bash
xcrun simctl shutdown <UDID> && sleep 2 && xcrun simctl boot <UDID>
open -a Simulator
```

**Run tests** (`Cmd+U` in Xcode, or target `RanchLegendsTests`):
- `RanchLegends/Tests/EngineTests/BreedingEngineTests.swift` — 10,000-iteration probability distribution validation
- `RanchLegends/Tests/RenderingTests/PixelArtRendererTests.swift` — CGImage generation tests

**No CocoaPods, SPM packages, or Makefile.** Pure Xcode build system.

> Google Mobile Ads SDK is **not yet installed**. `AdMobManager.swift` uses `#canImport(GoogleMobileAds)` guards. All ad calls compile but are no-ops until the SDK is added.

---

## Architecture

MVVM + Clean layers:

```
App/          → Entry point (@main), tab container, tutorial overlay
Core/
  Engine/     → Pure business logic (no UI dependencies)
  Models/     → Data structs (Animal, AnimalSpecies, GeneticRecord, Item)
  Persistence/→ CoreData stack + Repositories (CRUD only)
  ViewModels/ → @ObservableObject @MainActor, owns engines + repos
  Rendering/  → Pixel art sprite loading, CGImage generation, animation
  Design/     → DesignTokens (colors, spacing, radii)
  Managers/   → BreedingCooldownManager
  Ads/        → AdMobManager
  Audio/      → SoundManager
  Haptics/    → HapticManager
  Notifications/ → NotificationManager
Features/     → SwiftUI views per feature module
Resources/
  Data/       → JSON data files (animals, items, combinations, sprites/)
  Localizable/→ Localization .strings files (*.lproj)
```

**Key constraint**: ViewModels call Engines; Views never call Engines directly.

**App initialization sequence** (`RanchLegendsApp.swift`):
1. `CoreDataStack.shared` initialized
2. `SeedDataLoader` runs on first launch (items seeded with `quantity = 0`)
3. `SpriteRegistry.shared.loadAll()` loads pixel art JSON
4. `TutorialView` shown if `tutorialCompleted` is false in UserDefaults

---

## Core Systems

### CoreData (Programmatic Schema)
Defined in `CoreDataStack.createManagedObjectModel()` — **no `.xcdatamodeld` file**.
Entities: `AnimalEntity`, `ItemEntity`, `BreedingRecordEntity`, `BestiaryEntryEntity`, `AuctionListingEntity`.
In-memory fallback used for previews and tests.

`ItemEntity.quantity` tracks player inventory. Incremented by `ShopViewModel.grantItem()`, decremented by `BreedingViewModel.deductItemQuantity()`. **Never reset via `ItemRepository.save()`** — quantity is managed directly on the entity.

### Breeding Engine (`Core/Engine/BreedingEngine.swift`)
- **교배 시스템은 공식 기반(formula-driven)이며, 결과를 JSON에 하드코딩하지 않는다.**

#### 핵심 설계 철학 — 유전자 족보(Genetic Lineage)
> **족보가 동물의 정체성이다.** 교배 결과는 테이블로 정해지지 않으며, 부모의 유전 형질이 자식에게 상속되는 공식으로 모든 것이 결정된다.

- 동물의 이름, 외형, 능력치, 희귀도는 모두 **족보에서 파생**된다
- 결과를 미리 정해두는 lookup table 없음 — 모든 교배 결과는 **런타임 공식 계산**
- 족보 깊이·순수도·조상 다양성이 경매 가치와 게임 내 파워를 결정

#### 교배 공식
| 조합 | 결과 |
|------|------|
| 동종 × 동종 | 동종 (순수 유전자 유지) |
| 이종 × 이종 | 하이브리드 (두 부모 형질 상속, 이름 자동 합성) |

- 하이브리드 이름 = 부모 이름 합성 (예: 오리 + 닭 = 오리닭)
- 하이브리드 희귀도 = 부모 희귀도 + 족보 깊이 + 순수도 보정값으로 계산
- Grade modifier stack: happiness (+5%), bond (+5%), level (+3%), purity (+10%), generation (+2%/gen above G1)

### Genetics Engine (`Core/Engine/GeneticsEngine.swift`)
- `AncestorNode` binary tree, max depth 6; unique ancestor count capped at 20
- Variant inheritance: 15% base → +30% if both parents share non-normal variant
- Purity score: same-family → maintained; cross-family → `× 0.7`; mutation → 0.9
- Lineage value bonus: `1.0 + (uniqueAncestors × 0.02)`, max +40%
- **Champion Lineage badge** threshold: 10+ unique ancestors → +2–3 extra NPC bidders in auction

### Auction Engine (`Core/Engine/AuctionSimulationEngine.swift`)
- 30-second live auction; 3–15 NPC bidders scaled by grade/lineage/variant
- Last 5 seconds: rapid bidding war mode

### Economy (`Core/Engine/EconomyManager.swift`)
- `@MainActor` singleton; persists `goldBalance` + `transactionHistory` in UserDefaults
- Instant sell ≈ 50% of market price (`Core/Engine/InstantSellEngine.swift`)
- Auction commission: 5% (drops to 3% at 50% bestiary completion)
- Pricing formula: `basePrice × sizeMultiplier × variantMultiplier × levelBonus × lineageBonus`

### Pixel Art Rendering (`Core/Rendering/`)
- **Format**: 16×16 indexed-color; pixel 0 = transparent, indices 1–5 map to palette colors
- **JSON path**: `Resources/Data/sprites/{speciesName}.json` → bundle subdirectory `Data/sprites`
- `SpriteRegistry` (singleton in `SpriteDataLoader.swift`) loads all JSONs at startup
- `PixelArtRenderer.swift` generates `CGImage` with palette remapping and `SpotPattern` bitmask overlay
- `PixelSpriteView.swift` animates frames via `.task(id:)` + `Task.sleep`; `NSCache` limit 512 entries
- `SpriteRenderer.swift` — top-level `SpriteView`: checks registry, delegates to `PixelSpriteView`, falls back to emoji if sprite not found

### Localization (`Core/Managers/LocalizationManager.swift`)
- 5 languages: EN, KO, JA, ZH-Hans, ES
- Auto-detects iOS system language; manual override stored in UserDefaults
- String files in `Resources/Localizable/[lang].lproj/Localizable.strings`

**규칙: 모든 화면 노출 문자열은 반드시 언어팩에서 관리한다.**
- 새 문자열 추가 시 **5개 파일 모두** 동시에 추가해야 한다.
- 뷰에서 직접 문자열 리터럴 사용 금지 — 반드시 `LocalizationManager.shared.localized("key")` 사용.
- 키 누락 시 키 이름이 그대로 노출되므로, 빌드 전 5개 파일 모두 키 추가 확인.
- 새 키 추가 예시:
  ```bash
  # en.lproj/Localizable.strings
  "my_new_key" = "English text";
  # ko.lproj/Localizable.strings
  "my_new_key" = "한국어 텍스트";
  # ja / zh-Hans / es 동일하게 추가
  ```

### Design Tokens (`Core/Design/DesignTokens.swift`)
All colors, spacing (8/16/24/32pt), and corner radii (8/12/16pt) are centralized here. `Color(hex: 0xRRGGBB)` extension is used throughout — do not hardcode raw hex values in views.

---

## Feature Modules (`Features/`)

| Feature | Key Views |
|---------|-----------|
| **Farm** | `FarmView`, `AnimalCardView` — feed/play interactions, time-of-day ambience |
| **Breeding** | `BreedingLabView`, `AnimalPickerView`, `ItemPickerView`, `HatchResultView`, `ProbabilityPreviewView` |
| **Shop** | `ShopView` — buy elements/catalysts; `ShopViewModel` manages daily refresh + mystery boxes |
| **Auction** | `AuctionHouseView`, `ListAnimalView`, `LiveAuctionView`, `AuctionResultView` |
| **Bestiary** | `BestiaryView`, `BestiaryDetailView`, `GeneticProfileView` — collection + lineage |
| **AnimalDetail** | `AnimalDetailView`, `LineageTreeView` |
| **Settings** | `SettingsView` + `SettingsViewModel` — language, audio, notifications |
| **Onboarding** | `TutorialView` + `TutorialViewModel` |
| **Shared** | `GoldBalanceView`, `ConfettiView` |

---

## Data Files

Located in `ios/RanchLegends/Resources/Data/`:
- `animals.json` — 실존 동물 87종 (B01~B119 범위, 전설류 제외)
- `items.json` — 43 items (elements, catalysts, utility); decoded with `quantity = 0` always
- ~~`combinations.json`~~ — **삭제됨. 교배는 유전 형질 상속 공식으로 처리 (데이터 테이블 불필요)**
- `sprites/` — pixel art JSON files, one per species (folder reference — new files auto-included)
- `archive/` — 아카이브 디렉토리 (전설류 동물, 제거된 조합 데이터, 전설류 스프라이트)

Seed data is loaded by `SeedDataLoader.swift` on first launch (idempotent). `loadRegistries()` is called on every launch to populate in-memory `ItemRegistry` and `SpeciesRegistry`.

---

## 동물 데이터 관리 규칙

### 새 동물 추가 시 — 아카이브 우선 확인
사용자가 새 동물을 언급하면 반드시 아래 순서로 처리한다:

1. **아카이브 확인 먼저**
   - `Resources/Data/archive/animals_legendary.json` — 전설류 동물 목록
   - `Resources/Data/archive/sprites/` — 아카이브된 스프라이트
   - 이름 또는 ID로 검색 (대소문자 무관)

2. **아카이브에 있으면 → 복귀**
   - `animals.json`에 해당 항목 추가
   - `archive/animals_legendary.json`에서 제거
   - `archive/sprites/{name}.json` → `sprites/{name}.json` 이동
   - family 값을 적절한 실존 계열로 변경 (예: `legendary` → `mammal`)

3. **아카이브에 없으면 → 신규 생성**
   - `animals.json`에 새 항목 추가 (ID는 기존 최대값 +1)
   - 스프라이트 도트 신규 제작 필요 여부 확인 후 진행

### 데이터 제거 시 — 반드시 아카이브 백업 후 삭제 (예외 없음)
**어떤 데이터든 삭제 전 반드시 archive에 저장한다. 아카이브 없는 삭제는 절대 금지.**

| 삭제 대상 | 아카이브 위치 | 처리 방식 |
|-----------|-------------|----------|
| `animals.json` 항목 | `archive/animals_legendary.json` | 항목 append 후 삭제 |
| `combinations.json` 조합/outcome | `archive/removed_outcomes.json` | 내역 기록 후 삭제 |
| `sprites/*.json` 파일 | `archive/sprites/` | 이동 (cp → rm, 직접 삭제 금지) |
| 기타 데이터 파일 | `archive/` 하위 적절한 파일 | 백업 확인 후 삭제 |

---

## Known Blockers (App Store Launch)

| ID | Issue | Location |
|----|-------|---------|
| C-06 | Growth system (Egg→Baby→Young→Adult) not implemented | No XP/stage progression logic |
| C-07 | Daily/Weekly quest system missing | `QuestManager` not created |
| C-08 | Player level system missing | `PlayerLevel` model not created |
| — | Google Mobile Ads SDK not installed | `AdMobManager.swift` stubs |

---

## Key Docs

| Document | Path |
|----------|------|
| PRD | `docs/planning/PRD.md` |
| Game Design Doc (v2.1) | `docs/planning/game-design-document.md` |
| Species + Unlock Chains | `docs/planning/animal-species.md` |
| 43 Items Catalog | `docs/planning/item-catalog.md` |
| Copy Sheet (206 keys) | `docs/planning/copy-sheet.md` |
| iOS Design Spec | `docs/design/ios-design-spec.md` |
| Quality Audit (45 issues) | `docs/decisions/quality-audit.md` |
| TestFlight Checklist | `docs/planning/testflight-checklist.md` |
