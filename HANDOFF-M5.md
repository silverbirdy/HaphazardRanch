# M5 Handoff: Auction House & Shop

## Created Files

| File | Path | Description |
|------|------|-------------|
| AuctionListingEntity+CoreData | `Core/Persistence/AuctionListingEntity+CoreData.swift` | NSManagedObject subclass for AuctionListingEntity; AuctionListing value type (id, animalId, minBid, currentBid, status, bidEvents, auctionMode); AuctionStatus enum (active/sold/cancelled/expired) |
| AuctionRepository | `Core/Persistence/AuctionRepository.swift` | CoreData persistence — createListing, fetchMyListings, fetchBrowseListings, fetchById, updateBid, completeListing, cancelListing, expireListing, delete |
| AuctionSimulationEngine | `Core/Engine/AuctionSimulationEngine.swift` | NPC auction simulation — bidderCount formula, bid sequence generation, simulateAuction (sync), simulateAuctionAsync (with per-bid callback); BidEvent struct (npcName, amount, delayMs); AuctionSimulationResult struct |
| InstantSellEngine | `Core/Engine/InstantSellEngine.swift` | Market price & instant sell price calculation; suggestedMinBid, recommendedStartingPrice helpers |
| EconomyManager | `Core/Engine/EconomyManager.swift` | @MainActor singleton ObservableObject; goldBalance via UserDefaults; creditGold/deductGold with TransactionRecord history; commission calculation; refresh() for cross-ViewModel sync |
| AuctionViewModel | `Core/ViewModels/AuctionViewModel.swift` | @MainActor ObservableObject; myListings/browseListings; listAnimal, startSimulation (async), instantSell, cancelListing, collectResult, completeListing (with result persistence); AuctionDuration enum; SimulationState enum |
| AuctionHouseView | `Features/Auction/AuctionHouseView.swift` | NavigationStack + segmented tabs (My Listings / Browse); gold banner; FAB for listing; simulation/collect/cancel buttons; instant sell with confirmation alert |
| ListAnimalView | `Features/Auction/ListAnimalView.swift` | Horizontal animal chip selector; starting price TextField; AuctionDuration picker (Instant/1 Hour/24 Hours); warning banner; Start Auction button |
| AuctionResultView | `Features/Auction/AuctionResultView.swift` | Animated bid feed (slide-in transitions); final price display; winner NPC name; Collect Gold button with commission display; supports both live simulation and reviewing stored results |
| ShopView | `Features/Shop/ShopView.swift` | Segmented tabs (Items / Animals); gold banner; item catalog grouped by ItemType; starter animal purchase; Watch Ad placeholder (M6); buy flow with gold deduction |

## Modified Files

| File | Change |
|------|--------|
| `Core/Persistence/CoreDataStack.swift` | Added `bidEventsJSON` (String, optional) and `auctionMode` (String, default "quick") attributes to AuctionListingEntity definition |
| `Core/Persistence/OtherEntities+CoreData.swift` | Removed duplicate AuctionListingEntity class (consolidated into AuctionListingEntity+CoreData.swift) |
| `App/ContentView.swift` | Replaced `AuctionPlaceholderView()` with `AuctionHouseView()` at tab 3; replaced `ShopPlaceholderView()` with `ShopView()` at tab 4; added `@StateObject auctionViewModel`, `@StateObject economyManager`; injected `.environmentObject(auctionViewModel)`, `.environmentObject(economyManager)`, `.environmentObject(farmViewModel)` |
| `en.lproj/Localizable.strings` | Added 17 keys: `auction_title`, `auction_my_listings`, `auction_list_btn`, `auction_list_title`, `auction_select_animal`, `auction_starting_price`, `auction_recommended`, `auction_duration`, `auction_unavailable_warning`, `auction_current_price`, `auction_detail_title`, `shop_title`, `shop_tab_items`, `shop_tab_animals`, `shop_buy`, `shop_empty`, `purchase_success` |
| `ko.lproj/Localizable.strings` | Added 17 keys (Korean translations) |
| `ja.lproj/Localizable.strings` | Added 17 keys (English fallback) |
| `zh-Hans.lproj/Localizable.strings` | Added 17 keys (English fallback) |
| `es.lproj/Localizable.strings` | Added 17 keys (English fallback) |

## AuctionSimulationEngine Constants

### Bidder Count Formula
```
bidderCount = gradeBase + colorBonus + sizeBonus + genBonus + random(0,1)
             min: 1, max: unbounded (typically 3–12)

gradeBase:   Common=1, Uncommon=2, Rare=3, Epic=4, Legendary=5
colorBonus:  Normal/Spotted=0, Melanistic/Albino=1, Golden/Shiny=2
sizeBonus:   Tiny/Small/Normal=0, Large/Giant=1
genBonus:    Gen0-2=0, Gen3-4=1, Gen5+=2
```

### Bid Increment
```
Each bid: currentPrice + random(5%–15% of currentPrice)
Total bids per auction: bidderCount × random(2–4) rounds
Delay between bids: random(800–2500ms)
```

### NPC Name Pool (8 names)
`Farmer Jake, Lady Vex, Doc Breed, Mira the Collector, Old Roy, Princess Fluff, Baron Scales, Aunt Penny`

## EconomyManager

### Gold Persistence
- UserDefaults key: `com.ranchlegends.goldBalance`
- Same key shared with `FarmViewModel.goldBalance`
- `refresh()` syncs EconomyManager from UserDefaults after FarmViewModel changes

### Commission Formula
```
Default rate:  5%
Reduced rate:  3% (when bestiary completion >= 50%)
Commission = salePrice × rate
Net proceeds = salePrice - commission
```

### Transaction History
- Stored in UserDefaults key: `com.ranchlegends.transactionHistory`
- Max 100 records (FIFO)
- Types: auctionSale, instantSell, shopPurchase, breedingFee, reward

## InstantSellEngine Constants

```
Market Price = Animal.marketPrice
             = Base(grade) × SizeMultiplier × ColorVariantMultiplier
               × ConditionMultiplier × GenMultiplier × HybridMultiplier

Instant Sell Price = Market Price × 0.7

Suggested Min Bid  = Market Price / 2
Recommended Start  = Market Price (full)
```

### Grade Base Prices
| Grade | Base Price | Instant Sell Base |
|-------|-----------|-------------------|
| Common | 100G | 60G |
| Uncommon | 500G | 300G |
| Rare | 2,000G | 1,200G |
| Epic | 8,000G | 5,000G |
| Legendary | 35,000G | 20,000G |

### Multipliers (from Animal struct)
| Factor | Values |
|--------|--------|
| Size | Tiny=0.7, Small=0.85, Normal=1.0, Large=1.5, Giant=2.5 |
| Color | Normal=1.0, Spotted=1.3, Melanistic=1.5, Albino=2.0, Golden=3.0, Shiny=5.0 |
| Condition | Happy(90+)=1.15, Normal=1.0, Sad(<50)=0.7 |

## AuctionViewModel State

```
init → loadListings()
  └─ AuctionRepository.fetchMyListings()  → myListings
  └─ AuctionRepository.fetchBrowseListings() → browseListings

listAnimal(animal, minBid, duration)
  └─ animal.isOnMarketplace = true → AnimalRepository.save
  └─ AuctionRepository.createListing → loadListings()

completeListing(listing, result)
  └─ AuctionRepository.completeListing (status → sold)
  └─ Persist bidEventsJSON to entity
  └─ loadListings()

collectResult(listing)
  └─ EconomyManager.creditGold(net proceeds after commission)
  └─ AnimalRepository.delete(animal)
  └─ AuctionRepository.delete(listing)
  └─ loadListings()

cancelListing(listing)
  └─ AuctionRepository.cancelListing
  └─ animal.isOnMarketplace = false → AnimalRepository.save
  └─ loadListings()

instantSell(animal) → Int
  └─ InstantSellEngine.calculateInstantSellPrice
  └─ EconomyManager.creditGold(net proceeds)
  └─ AnimalRepository.delete(animal)

fetchSellableAnimals() → [Animal]
  └─ AnimalRepository.fetchAdults().filter { !isOnMarketplace }
```

## ContentView Tab Structure (M5)

```
TabView
├── Tab 0: FarmView            (farmViewModel)
├── Tab 1: BreedingLabView     (farmViewModel, breedingViewModel, bestiaryViewModel)
├── Tab 2: BestiaryView        (bestiaryViewModel)
├── Tab 3: AuctionHouseView    (auctionViewModel, economyManager, farmViewModel)  ← NEW
└── Tab 4: ShopView            (economyManager, farmViewModel)                     ← NEW
```

## Architecture Decisions

- **EconomyManager singleton** rather than extending FarmViewModel — avoids breaking existing M2 views that depend on FarmViewModel.goldBalance. Both share the same UserDefaults key; `refresh()` syncs them.
- **AuctionDuration enum** in AuctionViewModel (not a CoreData field) — the "Instant" option runs simulation immediately; "1 Hour" and "24 Hours" store `expiresAt` but currently also run simulation on-demand. Real timer-based expiry deferred to M6.
- **BidEvents stored as JSON** in `bidEventsJSON` attribute — allows reviewing past auction results after app restart without a separate BidEvent entity.
- **Browse tab = Instant Sell** — Browse shows the player's own sellable animals with instant sell prices, not NPC-listed animals. This simplifies the economy to two sell paths: Auction (higher potential price, delayed) vs Instant Sell (guaranteed price, immediate).
- **ShopView uses ItemRegistry + SpeciesRegistry** — reads from the in-memory registries loaded at app start, not CoreData ItemEntity. Purchase increments `ItemEntity.quantity` directly via NSFetchRequest.
- **No EnvironmentObject chaining for EconomyManager into BreedingLabView** — existing breeding fee logic uses `BreedingViewModel.goldBalance` (synced from FarmViewModel). EconomyManager is only injected into Auction and Shop tabs.

## Known Issues / Deferred to M6+

- **ja/zh-Hans/es localization**: Auction and Shop keys use English fallback. Proper translations deferred.
- **Real timer-based auctions**: "1 Hour" and "24 Hours" duration modes currently run instant simulation. Background timer + local notification for real-time auctions deferred to M6.
- **AdMob "Watch Ad for Free Item"**: ShopView has a placeholder button. Real Google Mobile Ads SDK integration in M6.
- **NPC Browse listings**: Browse tab currently shows player's own animals for instant sell. NPC-generated purchase listings (buy animals from NPCs) deferred to M6.
- **Auction bid persistence during simulation**: If app is killed during live bid animation, progress is lost. The final result is persisted only after simulation completes. Background persistence of partial results deferred.
- **FarmViewModel ↔ EconomyManager gold sync**: Both read/write the same UserDefaults key. `refresh()` must be called manually after FarmViewModel changes gold (e.g., breeding fee). A proper Combine-based observation or merging into a single gold source is recommended for M6.
- **Item quantity display in ShopView**: ShopView shows items from ItemRegistry (catalog) but doesn't display the player's current owned quantity. Inventory display deferred.
- **Auction fee display in ListAnimalView**: Commission percentage is not shown in the listing flow. Only displayed in AuctionResultView after sale.

## M6 Starting Point: AdMob + Localization + Settings

The Settings screen (`SettingsView` placeholder) should:
1. **AdMob integration**: Wire `AdMobManager.swift` to all reward/interstitial touchpoints (BreedingLab boost, ShopView free item, post-auction interstitial).
2. **Full localization**: Complete ja/zh-Hans/es translations for all M3–M5 keys.
3. **Settings screen**: Language picker, sound toggle, notification toggle, app version.
4. **Push notifications**: Breeding complete, auction result, daily reward reminder.
