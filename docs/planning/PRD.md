# Ranch Legends — Product Requirements Document (PRD)

## 1. Product Vision

**Ranch Legends** is a pixel-art animal breeding and collecting iOS game. Players start with a single Chicken and discover hundreds of unique animals through strategic breeding, items, and genetic lineage chains. Four animal families (Poultry, Mammals, Reptiles, Mythical), an NPC-driven 30-second live auction, a collection book, and a cozy pixel farm — all running 100% offline on-device.

**Core Promise**: "Simple to play, endlessly collectible, pixel-perfect charm."
**Architecture**: Fully local / no backend. SwiftData on-device. No server, no API.

---

## 2. Target Users (Global)

- **Age**: 16–35
- **Regions**: Worldwide
- **Languages**: English (default), Korean, Japanese, Chinese (Simplified), Spanish
- **Platform**: iOS 16+ (iPhone primary, iPad compatible)

### Personas

| Persona | Description | Core Motivation |
|---------|-------------|-----------------|
| Collector Mia (24, US) | Completionist, works in tech | 100% collection, rare discoveries |
| Breeder Aisha (32, UK) | Loves genetics/combo systems | Breeding chains, legendary hunting |
| Cozy Gamer Leo (20, DE) | Pixel art fan, plays casually | Farm decoration, cute animals |
| Lineage Hunter Yuki (28, JP) | Marketplace strategist | Champion bloodlines, Gen 5+ exclusives |

---

## 3. Core Systems

### 3.1 Animal Raising

Grow from Egg → Baby → Young → Adult. Only Adults can breed.
Core progression is genetics-focused (pair selection, lineage, purity, generation).

- Individual nickname support: each animal instance can have an optional custom nickname.
  Nicknames are saved per animal `id` and never change species/default names globally.

| Stat | Range | Effect |
|------|-------|--------|
| Level | 1+ | Progress marker for each individual |
| Generation | G1–G6 | Raises long-term breeding value |
| Genetic Purity | 0.0–1.0 tiered | Affects genetic class and market value |

### 3.2 Animal Categories (4 Families)

| Family | Base Species | Count |
|--------|-------------|-------|
| Poultry | Chicken, Duck, Owl, Eagle, Parrot, Penguin, Flamingo, Crow | 8 |
| Mammals | Cat, Dog, Rabbit, Horse, Fox, Deer, Bear, Wolf, Sheep, Pig | 10 |
| Reptiles | Lizard, Chameleon, Turtle | 3 |
| Mythical — Fantasy | Dragon Whelp, Phoenix Chick, Unicorn Foal, Griffin Cub, Pegasus Foal, Cerberus Pup, Kirin Foal, Hydra Hatchling | 8 |
| Mythical — Prehistoric | T-Rex Hatchling, Velociraptor Kit, Pterodactyl Chick, Triceratops Calf, Mammoth Calf, Saber-tooth Cub, Brachiosaurus Baby, Megalodon Pup | 8 |
| **Total Base** | | **37** |

### 3.3 Breeding System

**Formula:** `Animal A × Animal B [+ Item] → Runtime outcome resolver`

- Same species: `A × A -> A` (100% species lock).
- Pure same-species breeding speed-up: Breed `10s`, Hatch `10s`
  (applies when both parents are the same non-hybrid species ID).
- Hybrid naming: runtime blend of parent names using
  `ParentA stem + ParentB leading pronounceable chunk` (boundary smoothing),
  e.g. `Duck + Chicken -> Duckchi`.
- Pure-species cross: `A + B -> A / B / AB-hybrid` only.
- Hybrid-involved cross (`H_*` parent included):
parents + direct component singles + pairwise synthetic hybrids only.
- Synthetic hybrid ID format: `H_<sortedParentA>_<sortedParentB>`.
- Hybrid sprite rendering source of truth: `speciesId` (`H_*` components), so Farm/Breeding/Auction
  display the same hybrid appearance.
- `combinations.json` is not used.

**Grade System:**

| Grade | Color | Base Price |
|-------|-------|-----------|
| Common | Gray `#A0A0A0` | 100G |
| Uncommon | Green `#4CAF50` | 500G |
| Rare | Blue `#2196F3` | 2,000G |
| Epic | Purple `#9C27B0` | 10,000G |
| Legendary | Gold `#FFD700` | 50,000G |

### 3.4 Hybrid Breeding System

**Every animal produced from breeding can itself be bred again.** No dead ends.

- **Gen 1** = Base species (Chicken, Cat, Lizard, etc.)
- **Gen 2** = First-bred offspring (two Gen 1 parents)
- **Gen 3+** = Hybrid of hybrids (at least one parent is Gen 2+)

**Multi-generation mechanics:**
- Some species are ONLY discoverable from Gen 3+ parents
- Higher generation parents get +2% Rare+ probability per generation above Gen 1
- Breeding two Gen 3+ parents can produce Gen 4 exclusive mythical creatures
- A ChickenHorse hybrid retains both "Bird" and "Mammal" type tags from ancestors
- Breeding ChickenHorse × LizardCat combines Bird+Mammal+Reptile+Shadow → unique outcomes

### 3.5 Genetic Lineage System

Every animal stores its complete genetic history:

| Field | Description |
|-------|-------------|
| Parents | Animal A + Animal B that produced it |
| Item Used | Breeding catalyst (if any) |
| Generation | G1 (base), G2 (first bred), G3+ (hybrid of hybrids) |
| Lineage Depth | Total unique ancestors in family tree |
| Variant Gene | Inherited color variant tendency from parents |
| Genetic Purity | Purebred / Hybrid / Multi-hybrid |
| Birthdate | Timestamp of creation |

**Variant Inheritance:**
- Parent has color variant → offspring 15% chance to inherit (vs base 0.2%)
- BOTH parents same variant → 35% inheritance chance
- Creates cultivatable "breeding lines" (Golden lineage, Shiny lineage)

**Lineage Value Bonus:**
- `1.0 + (unique_ancestor_count × 0.02)` (max +40% at 20 ancestors)
- Displayed as "Champion Lineage" badge
- Champion Lineage animals attract extra NPC bidders at auction

**Animal Profile Display:**
- Family tree view (2 generations back)
- Generation badge (G1 / G2 / G3+)
- "Genetic Purity" indicator (Purebred vs Hybrid)
- Inherited traits list

### 3.6 Item System

| Category | Count | Examples |
|----------|-------|---------|
| Element Stones | 9 | Flame Stone, Frost Crystal, Shadow Gem |
| Fantasy Catalysts | 8 | Dragon Scale, Phoenix Feather, Unicorn Horn |
| Prehistoric Catalysts | 3 | Fossil Shard, Ancient Amber, Primordial Egg |
| Color Variant Items | 6 | Albino Essence, Gilded Dust, Prismatic Shard |
| Size Items | 4 | Tiny Mushroom, Giant's Nectar |
| Utility Items | 13 | Breeding Accelerator, Stamina Potion |

Full catalog: `docs/planning/item-catalog.md`

### 3.7 Size System

| Size | Sprite | Price Mult | Probability |
|------|--------|-----------|-------------|
| Tiny | 8×8 px | ×1.0 | 10% |
| Small | 16×16 px | ×1.5 | 25% |
| Medium | 32×32 px | ×2.5 | 40% |
| Large | 48×48 px | ×5.0 | 20% |
| Giant | 64×64 px | ×12.0 | 5% |

### 3.8 Color Variant System

| Variant | Mult | Base Probability |
|---------|------|-----------------|
| Normal | ×1 | 93.4% |
| Spotted | ×2 | 5% |
| Melanistic | ×8 | 1% |
| Albino | ×20 | 0.3% |
| Golden | ×15 | 0.2% |
| Shiny | ×25 | 0.1% |

### 3.9 Price Formula

**Sale Price = Base Grade Price × Size Mult × Variant Mult × Generation Bonus × Purity Bonus**

- Generation Bonus = `1 + generationValueBonus`
- Purity Bonus = `1 + geneticPurity.marketPriceBonus`

### 3.10 Collection Book

Auto-registers on first discovery. Families: Poultry, Mammals, Reptiles, Mythical (Fantasy + Prehistoric).

Milestones: 10% → +1 Breed Slot | 25% → Special Feed | 50% → Fee Discount | 75% → Legendary Hints | 100% → Hidden Boss + Title.

### 3.11 NPC Marketplace — 30-Second Live Auction

1. Player lists an animal for auction
2. 30-second countdown begins immediately
3. NPC bidders appear and place bids in real-time (animated)
4. Players watch the bidding excitement unfold
5. At 0 seconds, highest NPC bid wins

**NPC Bidder Scaling:**

| Animal Quality | NPC Bidders | Price Range | Bid Frequency |
|---------------|-------------|-------------|---------------|
| Common / Normal | 3–4 NPCs | 80–120% base | Every 8–10s |
| Uncommon / Spotted | 4–6 NPCs | 100–180% base | Every 6–8s |
| Rare / Melanistic | 6–8 NPCs | 150–300% base | Every 4–6s |
| Epic / Albino | 8–10 NPCs | 200–500% base | Every 3–4s |
| Legendary / Golden / Shiny | 10–15 NPCs | 300–1000% base | Every 2–3s |

- NPC names randomly generated ("TraderJohn", "BreederLuna")
- Last 5 seconds: "bidding war" mode with rapid bids
- Champion Lineage animals attract +2–3 extra bidders
- Fee: 5% (3% after 50% collection)
- Auction result persistence:
  - At auction close, `finalPrice`, `currentBid`, winner, and bid history are stored together.
  - On collect, listing status changes from `sold` to `collected` (record is kept, not deleted).
  - Collected listings remain re-openable from Auction History for later review.

**NPC Catalog (Buy):** Rotating daily catalog. **Instant Sell:** Quick-sell at ~60% market value.

### 3.12 Shop

Feed, Breeding Items, Utility, Farm Decor (Gold) | Premium Gem Packs (IAP).
Animal shop listings and box-animal rewards are limited to pure species only
(registry species IDs; synthetic hybrids `H_*` are excluded from shop sales).

### 3.13 Farm (Home Screen)

Pixel animals roaming at their Size tier and Color variant. Touch → interact. Slots: 6→20. Day/night cycle synced to device time.

---

## 4. Ad Monetization (AdMob)

Free-to-play with ads. No pay-to-win.

### Rewarded Ads

| Touchpoint | Reward | Cap |
|------------|--------|-----|
| Breeding boost | +5% rare probability | 3/day |
| Breeding/Hatching instant finish | Skip current breeding or hatching phase timer | 2/day |
| Free daily item | Random breeding item | 1/day |
| Double auction gold | 2× on next sale | 2/day |
| Daily Spin | Random reward | 1/day |

### Interstitial Ads

After auction (post 30s bidding) | After hatching OK | Session re-entry (30+ min). Max 1/20 min.

### Ad-Free
"Ranch Legends Premium" one-time IAP ($4.99) removes interstitials. Rewarded ads remain.

---

## 5. User Stories

1. Raise animals to Adult for breeding.
2. Breed two Adults with item to discover new species.
3. Watch exciting hatching animations.
4. Auto-register species in collection book.
5. Auction animals and watch 30-second NPC bidding war.
6. Breed hybrids with other animals for Gen 3+ species.
7. View full family tree going back generations.
8. "Champion Lineage" animals attract more bidders.
9. Golden parents produce Golden offspring more often.
10. Discover prehistoric creatures using Fossil Shards and Ancient Amber.
11. Find Fantasy mythicals (Dragon, Phoenix, Unicorn).
12. Watch rewarded ad for breeding boost.
13. Expand farm and decorate.
14. Receive push notifications for breeding/hatching completion.

---

## 6. MVP Scope (v1.0)

- [x] Animal raising (4 growth stages), Breeding with Item slot
- [x] Hybrid breeding (all offspring breedable, multi-gen chains)
- [x] Genetic lineage tracking (family tree, generation, variant inheritance)
- [x] 37 base species (4 families) + hundreds of discoverable hybrids
- [x] 5 size tiers + 6 color variants per species
- [x] Item system (Element, Fantasy, Prehistoric, Variant, Size, Utility)
- [x] Collection book with milestones
- [x] 30-second NPC live auction + Instant Sell + NPC catalog
- [x] Shop, Farm with day/night cycle
- [x] AdMob (rewarded + interstitial), Push notifications (local)
- [x] Tutorial, 5-language localization (EN/KR/JP/CN/ES)
- [x] Offline-only / no server

---

## 7. KPIs

| Metric | Target (3 months) |
|--------|-------------------|
| DAU | 10,000+ |
| D1/D7/D30 Retention | 40%/25%/12% |
| Avg Session | 12+ min |
| Breeding Attempts/DAU | 3+ |
| ARPDAU (ads) | $0.08+ |
| ARPU (IAP) | $0.30+ |
| Rating | 4.5+ |

---

## 8. Technical Architecture (Local-Only)

| Component | Technology |
|-----------|-----------|
| Platform | iOS 16.0+ |
| Language | Swift 5.9+ |
| UI | SwiftUI + SpriteKit |
| Architecture | MVVM + Clean Architecture |
| Storage | SwiftData |
| Breeding Engine | Local PRNG with pity system |
| NPC Auction | Algorithmic 30s bidding |
| Notifications | Local (UNUserNotificationCenter) |
| Auth | Apple Sign In + Game Center |
| Ads | Google AdMob SDK |
| Analytics | Firebase Analytics |
| IAP | StoreKit 2 |
| Localization | String Catalogs — EN, KR, JP, CN, ES |
| Font | Pixel font for decorative headers; SF Pro for body/UI/CJK |
| Networking | NONE |

### Data Model

```
Animal {
  id, speciesId, name, grade, size, colorVariant,
  level, happiness, stamina, bond, growthStage,
  parentA_id, parentB_id,
  itemUsed_id,
  generation,                    // G1, G2, G3+
  lineageDepth,                  // unique ancestor count
  variantGene: String?,          // inherited variant tendency
  geneticPurity: PurityType,     // purebred / hybrid / multi-hybrid
  discoveredAt, isOnMarketplace
}

GeneticRecord {
  animalId, ancestorTree: [AncestorNode],
  inheritedTraits: [String]
}

AuctionSession {
  animalId, startPrice, currentBid, npcBidders: [NPCBidder],
  duration: 30, bidEvents: [BidEvent], finalPrice, winner, status  // active -> sold -> collected
}
```

---

## 9. Global Launch Strategy

### Language Support
- English (default), Korean, Japanese, Chinese (Simplified), Spanish
- Auto-detect from iOS system language; manual override in Settings
- Pixel font for decorative headers only — SF Pro for all body/UI text (CJK support)

### Launch Plan
1. TestFlight → 2 weeks | 2. Soft launch (CA, AU) → 2 weeks | 3. Global launch | 4. Tier 3+ within 4 weeks

---

## 10. Risks & Mitigations

| Risk | Mitigation |
|------|-----------|
| Breeding frustration | Pity system, visible probabilities |
| Gold inflation | NPC price caps, fees, gold sinks |
| Content exhaustion | Season events, Gen 3+ depth |
| Ad fatigue | Strict caps, ad-free IAP |
| Apple review (gacha) | Probabilities displayed transparently |
| Hybrid complexity | Progressive unlock, tutorial basics first |
| Lineage data growth | Prune beyond 5 gen in storage, display up to 3 |
