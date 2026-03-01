# M4 Handoff: Bestiary & Genetic Profiles

## Created Files

| File | Path | Description |
|------|------|-------------|
| BestiaryRepository | `Core/Persistence/BestiaryRepository.swift` | CoreData persistence for BestiaryEntryEntity — unlock, fetchAll, fetchEntry, isUnlocked |
| BestiaryViewModel | `Core/ViewModels/BestiaryViewModel.swift` | @MainActor ObservableObject; merges SpeciesRegistry (all 45 species) with CoreData unlock state into displayEntries; selectedFamily & searchText filters; progressByFamily |
| BestiaryView | `Features/Bestiary/BestiaryView.swift` | NavigationStack + searchable + family filter chips + LazyVGrid 3-col; discovered cells show species initial + grade border; undiscovered cells show grey lock + ???; sheet to BestiaryDetailView; FAB to BestiaryProgressView |
| BestiaryDetailView | `Features/Bestiary/BestiaryDetailView.swift` | ScrollView with hero icon, family badge, grade stars, first-discovered date, 6 color variant badges, breeding hints section (reverse-lookup via AnimalSpecies.requiredParentAId/B + BreedingEngine.getPossibleOutcomes same-species fallback) |
| BestiaryProgressView | `Features/Bestiary/BestiaryProgressView.swift` | Overall circular progress card, milestone badges (25/50/75/100% — gold medal vs lock icon), per-family linear ProgressView breakdown |
| GeneticProfileView | `Features/Bestiary/GeneticProfileView.swift` | 4-section sheet: Family Tree (LineageTreeView reuse), Genetic Purity (circular progress + tier legend), Color Inheritance (GeneticsEngine.calculateVariantInheritanceProbability with real parents or animal-self demo), Genetic Value (formula: gradeMultiplier × 100 × purityScore × generationBonus) |

## Modified Files

| File | Change |
|------|--------|
| `App/ContentView.swift` | Added `@StateObject bestiaryViewModel`; replaced `BestiaryPlaceholderView` with `BestiaryView().environmentObject(bestiaryViewModel)`; injected `bestiaryViewModel` into BreedingLabView chain; called `bestiaryViewModel.loadEntries()` in `.onAppear` |
| `Features/AnimalDetail/AnimalDetailView.swift` | Added `@State showGeneticProfile`; added "Genetic Profile" button (indigo, dna icon) above action buttons; `.sheet { GeneticProfileView(animal:) }` |
| `Core/ViewModels/BreedingViewModel.swift` | Added `CoreData` import; added `itemRepository`, `bestiaryRepository` properties; `startBreeding()` calls `deductStamina(from:amount:)` −20 for both parents, saved to CoreData; `collectResult()` calls `bestiaryRepository.unlock(speciesId:)` and `deductItemQuantity(itemId:)` (clamps at 0, never deletes); added private helpers `deductStamina` and `deductItemQuantity` |
| `en.lproj/Localizable.strings` | Added 19 `bestiary_*` and `genetic_*` keys |
| `ko.lproj/Localizable.strings` | Added 19 keys (Korean translations) |
| `ja.lproj/Localizable.strings` | Added 19 keys (English fallback) |
| `zh-Hans.lproj/Localizable.strings` | Added 19 keys (English fallback) |
| `es.lproj/Localizable.strings` | Added 19 keys (English fallback) |

## BestiaryViewModel State

```
init → loadEntries() (called from ContentView.onAppear)
  └─ SpeciesRegistry.shared.allSpecies() + BestiaryRepository.fetchAll()
     └─ merge → displayEntries: [BestiaryDisplayEntry]

filteredEntries = displayEntries
  .filter(selectedFamily)
  .filter(searchText — discovered only)

unlock(speciesId:)
  └─ BestiaryRepository.unlock() → CoreData save
  └─ patch displayEntries[idx] in-place (no full reload)

progressByFamily → [AnimalFamily: (discovered, total)]
completionText → "N / 45 Discovered"
```

## BreedingViewModel Changes (M3 Deferred → Resolved in M4)

### Stamina Deduction
- `startBreeding()` calls `deductStamina(from:amount:20)` for parentA and parentB.
- Saves updated `Animal` struct (stamina clamped to 0) via `AnimalRepository.save()`.
- Updates `selectedParentA` / `selectedParentB` in-memory to reflect new stamina.
- `canBreed` check (stamina >= 20) continues to work correctly on next breed attempt.

### Item Quantity Deduction
- `collectResult()` calls `deductItemQuantity(itemId:)` when `selectedItem != nil`.
- Direct `NSFetchRequest<ItemEntity>` → `entity.quantity = max(0, entity.quantity - 1)`.
- Quantity clamps at 0; item entity is never deleted (inventory management in M5).

### Bestiary Unlock on Collect
- `collectResult()` calls `bestiaryRepository.unlock(speciesId: result.speciesId)`.
- `BestiaryRepository.unlock()` idempotent: creates or updates, sets `firstDiscoveredAt = Date()`.
- `BestiaryViewModel.unlock()` also callable directly from UI if needed.

## Architecture Decisions

- **BestiaryDisplayEntry** is a value type (struct) — not a CoreData entity wrapper — to decouple SwiftUI from NSManagedObject lifecycle.
- **Reverse breeding lookup** in BestiaryDetailView uses `AnimalSpecies.requiredParentAId/B` fields (already parsed from combinations.json into the SpeciesRegistry) rather than iterating the opaque `combinationsMap` inside BreedingEngine. This avoids exposing private state.
- **GeneticProfileView** uses real parents from `AnimalRepository` when available; falls back to animal-self as both virtual parents for G1 starters, ensuring the color inheritance section always shows meaningful data.
- **BestiaryViewModel.unlock()** patches `displayEntries` in-place for O(n) efficiency rather than full reload on every hatch.
- **No EnvironmentObject chaining into GeneticProfileView** — it receives `animal: Animal` directly and creates its own `AnimalRepository` instance (consistent with LineageTreeView pattern).

## Known Issues / Deferred to M5+

- **Per-variant discovery tracking**: Color variant badges in BestiaryDetailView show all variants as "available" once the species is discovered. Tracking which specific variants the player has seen requires a new `BestiaryVariantEntity` or an additional attribute on `BestiaryEntryEntity` (e.g., `discoveredVariants: String` comma-separated). Deferred to M5.
- **SpriteView in BestiaryCell**: `SpriteView` requires an `Animal` instance (with `colorVariant`, `size`, etc.), but `BestiaryDisplayEntry` only has `AnimalSpecies`. BestiaryCell currently renders the species name's first initial + grade color. A lightweight `SpriteView(speciesId:grade:variant:size:)` overload could be added in M5 for proper pixel art rendering.
- **Combinations.json reverse index**: `BestiaryDetailView.findBreedingHints()` only surfaces recipes that are encoded in `AnimalSpecies.requiredParentAId/B`. Combinations that come from `combinations.json` but aren't reflected in species fields (e.g., many-to-one cross-breed outcomes) are not shown. A full reverse-index helper on `BreedingEngine` is the correct solution for M5.
- **ja/zh-Hans/es localization**: Using English fallback. Proper translations deferred.
- **BestiaryViewModel not injected into FarmView or AnimalDetailView**: AnimalDetailView launches GeneticProfileView as a standalone sheet without `bestiaryViewModel`, so it can't trigger bestiary unlock from within. Unlock currently happens only from `BreedingViewModel.collectResult()`. If future interactions (e.g., releasing a wild animal) need bestiary unlock, add `bestiaryViewModel` to FarmView's environment chain.

## M5 Starting Point: Auction House

The Auction screen (`AuctionPlaceholderView` in ContentView.swift tab 3) should:
1. **List animals for auction**: Allow player to select an animal from FarmView and set a minimum bid price (default: `animal.marketPrice`).
2. **NPC bidding simulation**: After listing, NPC bids arrive on a timer (e.g., every 5–30 minutes). NPC bid amount = random within `minBid × 1.0 ... minBid × 2.5` based on NPC "persona" (collector, breeder, investor).
3. **Auction resolution**: After 24 hours (or player-triggered early close), highest bid wins. Gold is credited to player balance (shared UserDefaults key `com.ranchlegends.goldBalance`).
4. **Animal state**: `animal.isOnMarketplace = true` during auction. Remove animal from FarmView. Restore on auction cancel.
5. **Agents to involve**: `server` for AuctionViewModel + AuctionRepository + NPCAuctionEngine; `ios` for AuctionListView + BidHistoryView.
6. **New entities needed**: `AuctionListingEntity` (animalId, minBid, listedAt, expiresAt, currentBid, npcBuyerId), backed by CoreData.
7. **Key screen**: `AuctionListView` — two tabs: "My Listings" and "Browse" (NPC-generated listings for player to buy from).
