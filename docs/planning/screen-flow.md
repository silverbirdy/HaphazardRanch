# Ranch Legends — Screen Flow & UI Specification

## 1. Overall Screen Architecture

```
[Splash] → [Login] → [Tutorial (first time)] → [Home/Farm]
                                                    │
                ┌───────────┬──────────┬────────────┼──────────┬──────────┐
                ▼           ▼          ▼            ▼          ▼          ▼
          [Breeding    [Collection [NPC Market-  [Shop]   [Animal    [Settings]
           Lab]         Book]       place]                 Detail]
                │          │           │            │
                ▼          ▼           ▼            ▼
          [Breeding   [Species    [Listing     [Purchase
           Result]     Detail]     Detail]      Confirm]
                │                     │
                ▼                     ▼
          [Egg Hatch]          [Bid/Buy]
```

### Tab Bar (Bottom Navigation — 5 tabs)
```
┌──────────┬──────────┬──────────┬──────────┬──────────┐
│ 🏠 Farm  │ 🧬 Breed │ 📖 Book  │ 🏛 Market│ 🛒 Shop  │
└──────────┴──────────┴──────────┴──────────┴──────────┘
```

---

## 2. Screen Definitions

### 2.1 Splash Screen

**Purpose**: App loading, branding

| Element | Description |
|---------|-------------|
| Background | Pixel art farm landscape, gentle fade-in |
| Logo | "Ranch Legends" in pixel font, centered |
| Loading | Pixel-style progress bar at bottom |
| Transition | Auto-navigate to Login (first launch) or Home (returning user) |

---

### 2.2 Login

**Purpose**: Account creation / authentication

| Element | Description |
|---------|-------------|
| Background | Animated pixel farm with idle Chicken |
| Sign In with Apple | Primary CTA — Apple HIG compliant button |
| Game Center | Auto-detect and offer linkage popup |
| Guest Play | "Play without signing in" text button (bottom) |
| Legal | Terms of Service / Privacy Policy links (bottom) |

**States**:
- Default: Apple Sign In button active
- Loading: Button spinner animation
- Success → Nickname setup (first time) or Home
- Failure → Error toast with retry option

**Localization Note**: Login screen text must accommodate longest translation (German tends ~30% longer than English). Use auto-layout constraints, not fixed widths.

---

### 2.3 Tutorial (First Time Only)

**Purpose**: Teach core loop — raise → breed → collect

| Step | Content | Screen |
|------|---------|--------|
| 1 | "Welcome to your farm! Here's your first Chicken." | Home, overlay coach marks |
| 2 | "Try feeding your Chicken!" | Highlight Feed button |
| 3 | "Your Chicken is now Adult!" (time skip) | Home |
| 4 | "Let's visit the Breeding Lab!" | Navigate to Breeding tab |
| 5 | Free second Chicken granted, place both in breed slots | Breeding Lab |
| 6 | "You can add an item for better results!" (show item slot) | Breeding Lab |
| 7 | "Congratulations! New animal discovered!" | Hatching reveal |
| 8 | "Registered in your Collection Book!" | Collection Book |
| 9 | Tutorial rewards: 500G + 3 Premium Feed + 1 Flame Stone | Reward popup |

**Skip**: "Skip Tutorial" button (top-right), confirmation dialog before skipping.

---

### 2.4 Home / Farm ⭐ Main Screen

**Purpose**: Animal management, interactions, status overview

```
┌─────────────────────────────────────────────┐
│ [⚙️]                      Gold: 1,250G 💎12 │  ← Status bar
│                                              │
│  ☁️             ☀️            ☁️             │  ← Sky (time-synced)
│                                              │
│     🐔(M)      🐱(L)       🐶(S)           │
│     idle        walk         idle            │  ← Pixel animals
│  🌿   🌸   🌿    🌻   🌿   🌸   🌿        │     (tappable)
│                                              │
│     🐰(T)              🦊(G)                │
│     hop          idle+sparkle               │
│  🌿   🌳   🌿   🌿   🌳   🌿              │  ← Farm floor
│                                              │
│  [empty] [empty] [+ Expand]                  │  ← Empty slots
│                                              │
│                                    🔔(3)     │  ← Notification bell
├──────────────────────────────────────────────┤
│  🏠Farm  🧬Breed  📖Book  🏛Market  🛒Shop  │  ← Tab bar
└──────────────────────────────────────────────┘
```

**Note**: (T)=Tiny, (S)=Small, (M)=Medium, (L)=Large, (G)=Giant — size displayed via sprite scale.
Color variants shown via sprite palette (golden shimmer, albino white, etc.)

**UI Elements:**

| Element | Position | Behavior |
|---------|----------|----------|
| Status bar | Top | Settings (left), Gold/Gems (right). Tap currency → Shop |
| Sky background | Top 1/3 | Real-time synced (dawn/day/dusk/night). Clouds drift slowly |
| Animal sprites | Farm area | 2–4 frame idle animation. Free roaming. Tappable. Size varies by tier |
| Farm floor | Bottom 2/3 | Pixel grass/flower/tree tiles |
| Empty slots | Bottom | Show available slots. [+ Expand] → purchase popup |
| Notification bell | Bottom-right | Badge count for unread events |
| Tab bar | Bottom | 5 tabs, current tab highlighted |

**Animal Tap → Action Popup:**
```
┌──────────────────────┐
│    🐔 Clucky          │  ← Name
│    Lv.5 ★Common (M)  │  ← Level, Grade, Size
│    [Spotted]          │  ← Color variant badge (if not Normal)
│ ──────────────────── │
│  😊 Happiness: 72     │
│  ⚡ Stamina: 85       │
│  💕 Bond: 40          │
│ ──────────────────── │
│ [🍖Feed] [🎾Play]    │
│ [✋Pet]  [📋Details]  │
└──────────────────────┘
```

**Interactions:**
- Feed: Select feed type → eating animation → Happiness/Stamina UP particles
- Play: Throw toy → animal chases → Happiness UP
- Pet: Touch gesture → heart particles → Bond UP

**Ad Touchpoint**: After returning from 30+ min absence → interstitial ad before farm loads.

**States:**
- Default: Animals idle-animated
- Notifications pending: Red badge on bell
- Breeding/hatching in progress: Timer banner at top
- No animals (first launch): Tutorial trigger
- Farm full: "Expand your farm!" prompt

---

### 2.5 Animal Detail

**Purpose**: Individual animal info, genetic lineage, and management actions

```
┌─────────────────────────────────────────────┐
│ [← Back]          Animal Detail              │
│                                              │
│          ┌────────────────┐                  │
│          │                │                  │
│          │   🐱 (64×64)  │  ← Enlarged sprite
│          │   animated     │     (shows size/variant)
│          └────────────────┘                  │
│                                              │
│   Name: Luna         Grade: ★★★ Rare         │
│   Species: Mooncat   Size: Large             │
│   Variant: [Golden ✨]  Lv: 12               │
│   Stage: Adult       Gen: G2 [Hybrid]        │  ← Generation + Purity
│                                              │
│   ┌────────────────────────────┐             │
│   │ 😊 Happiness ████████░░ 82 │             │
│   │ ⚡ Stamina   █████████░ 92 │             │
│   │ 💕 Bond      ██████░░░░ 58 │             │
│   └────────────────────────────┘             │
│                                              │
│   ── Lineage ──                              │
│   Parents: Clucky(Chicken) × Shadow(Wildcat) │
│   Item Used: Moonstone                       │
│   Discovered: 2026-01-15                     │
│   Inherited Traits: [Golden Gene]            │
│   🏆 Champion Lineage (8 unique ancestors)   │
│                                              │
│   [🌳 View Family Tree]                     │  ← Opens tree view
│                                              │
│ ┌──────────┬────────────┬────────────┐       │
│ │ 🧬Breed  │ 🏛Auction   │ 💰Sell Now │       │
│ └──────────┴────────────┴────────────┘       │
│                                              │
│   Estimated Value: 63,000G                   │
│   (Rare×Large×Golden×Lineage = 2000×5×15×1.16)│
└─────────────────────────────────────────────┘
```

**Family Tree View (tap "View Family Tree"):**
```
┌─────────────────────────────────────────────┐
│ [← Back]         🌳 Family Tree              │
│                                              │
│                 🐱 Luna                      │
│              G2 Mooncat ★★★                  │
│              [Golden ✨]                     │
│             /             \                  │
│     🐔 Clucky           🐱 Shadow           │
│     G1 Chicken ★        G1 Wildcat ★        │
│     [Normal]            [Normal]             │
│    /        \          /         \           │
│  (starter) (starter) (unknown) (unknown)     │
│                                              │
│  ── Genetic Info ──                          │
│  Generation: G2 (Hybrid)                     │
│  Unique Ancestors: 8                         │
│  Purity: Hybrid (cross-family)               │
│  Variant Gene: Golden (inherited from item)  │
│  Lineage Value Bonus: +16%                   │
└─────────────────────────────────────────────┘
```

**Generation Badge Display:**
| Badge | Meaning | Color |
|-------|---------|-------|
| G1 | Base species | Gray |
| G2 | First-bred hybrid | Blue |
| G3 | Hybrid of hybrids | Purple |
| G4+ | Deep lineage | Gold (animated) |

**Breed Button**: Available for ALL owned adult animals (hybrids included).

**States:**
- Baby/Young: Breed/Auction/Sell buttons disabled ("Must be Adult")
- Breeding cooldown: Breed button shows remaining time
- On marketplace: "Listed for Auction" badge, other actions disabled

---

### 2.6 Breeding Lab 🧬

**Purpose**: Select two animals + optional item to start breeding

```
┌─────────────────────────────────────────────┐
│ [← Back]         Breeding Lab 🧬            │
│                                              │
│   ┌──────────┐  ❤️  ┌──────────┐            │
│   │          │ ───▶ │          │            │
│   │  Slot A  │      │  Slot B  │            │
│   │ [Select] │      │ [Select] │            │
│   └──────────┘      └──────────┘            │
│                                              │
│          ┌──────────────┐                    │
│          │   + Item     │                    │
│          │  [Optional]  │  ← Item slot       │
│          └──────────────┘                    │
│                                              │
│   ┌────────────────────────────────┐         │
│   │  Expected Outcomes             │         │
│   │                                │         │
│   │  WITHOUT ITEM:                 │         │
│   │  Chicken (45%) | Horse (45%)   │         │
│   │  Trothen [U] (10%)            │         │
│   │  🔒 Rare+ locked (add item)   │         │
│   │                                │         │
│   │  WITH Magic Horn:              │         │
│   │  Chicken (30%) | Horse (30%)   │         │
│   │  Trothen [U] (22%)            │         │
│   │  Pegacolt [R] (15%)           │         │
│   │  Unicorn [L] ★ (3%)           │         │
│   │                                │         │
│   │  Breeding Time: 2 hours        │         │
│   │  Stamina Cost: 30 each         │         │
│   └────────────────────────────────┘         │
│                                              │
│   [📺 Watch Ad: +5% Rare Boost]             │  ← Rewarded ad
│                                              │
│         ┌────────────────────┐               │
│         │   🧬 Start Breed!  │               │
│         └────────────────────┘               │
│                                              │
│   📋 In Progress:                            │
│   ├ Clucky × Luna [████████░░ 75%] 30m left │
│   └ (1 slot active / 1 max)                 │
└─────────────────────────────────────────────┘
```

**Animal Selection Bottom Sheet:**
```
┌─────────────────────────────────────────────┐
│ Select Animal for Breeding        [× Close] │
│ ─────────────────────────────────────────── │
│ Filter: [All ▼] [Adults Only ✓] [Stamina 50+]│
│                                              │
│ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐        │
│ │ 🐔(M)│ │ 🐱(L)│ │ 🐶(S)│ │ 🐰(T)│       │
│ │Clucky│ │Luna  │ │Rex   │ │Hoppy │        │
│ │★C    │ │★★★R  │ │★★U   │ │★C    │        │
│ │⚡85  │ │⚡92  │ │⚡45❌│ │⚡70  │        │
│ │[Gold]│ │      │ │      │ │[Spot]│        │
│ └──────┘ └──────┘ └──────┘ └──────┘        │
│ (Low-stamina animals shown with red border)  │
└─────────────────────────────────────────────┘
```

**Item Selection Bottom Sheet:**
```
┌─────────────────────────────────────────────┐
│ Select Breeding Item              [× Close] │
│ ─────────────────────────────────────────── │
│ [🔥Elements] [🐉Mythical] [🎨Variant] [⚡Utility]│
│                                              │
│ ┌────────────────────────────────────┐       │
│ │ 🔥 Flame Stone          ×3        │       │
│ │ Unlocks Fire-type Rare+ outcomes   │       │
│ └────────────────────────────────────┘       │
│ ┌────────────────────────────────────┐       │
│ │ 🦄 Unicorn Horn          ×1       │       │
│ │ Unlocks Unicorn-type Legendaries   │       │
│ └────────────────────────────────────┘       │
│ ┌────────────────────────────────────┐       │
│ │ ✨ Gilded Dust            ×2       │       │
│ │ Chance to produce Golden variant   │       │
│ └────────────────────────────────────┘       │
│                                              │
│ [Breed without item]                         │
└─────────────────────────────────────────────┘
```

**Rewarded Ad Integration:**
- "Watch Ad: +5% Rare Boost" button appears when both animals are selected
- Watching ad adds a temporary +5% boost to all Rare+ outcome probabilities for this single breed
- Visual indicator: green glow on outcome panel showing boosted percentages
- Limit: 3 times per day

**States:**
- Empty: Both slots empty, breed button disabled
- One selected: "Select second animal" hint on empty slot
- Both selected (no item): Base outcomes shown, Rare+ marked as "🔒 Add item to unlock"
- Both selected + item: Full outcome table with enhanced probabilities
- Breeding in progress: Progress bar at bottom, slots locked
- Special combo detected: "✨ Special combination detected!" hint banner

---

### 2.7 Breeding Result / Egg Hatching

**Purpose**: Reveal breeding outcome with dramatic animation

```
[Breeding complete notification → tap]
                │
                ▼
┌─────────────────────────────────────────────┐
│           🥚 An egg appeared!                │
│                                              │
│              ┌────────┐                      │
│              │        │                      │
│              │  🥚    │  ← Pixel egg wobble  │
│              │        │                      │
│              └────────┘                      │
│                                              │
│         Hatching in: 1h 23m                  │
│         ████████░░░░░░░ 62%                  │
│                                              │
│  [⏰ Notify Me] [💎 Instant Hatch (5💎)]     │
│  [📺 Watch Ad: Free Hatch]                   │  ← Rewarded ad
└─────────────────────────────────────────────┘
```

**Rewarded Ad**: "Watch Ad: Free Hatch" skips the entire hatch timer (limit: 2/day)

```
[Hatch timer complete OR instant/ad hatch]
                │
                ▼
┌─────────────────────────────────────────────┐
│                                              │
│         🥚 Hatching...!                      │
│                                              │
│         Egg crack animation                  │
│         (pixel effects + screen shake)       │
│                                              │
│              💥 Burst! 💥                    │
│                                              │
│       ★★★ Rare! ★★★                         │  ← Grade reveal
│                                              │
│         ┌────────────────┐                   │
│         │   🐱           │                   │
│         │   Mooncat      │  ← New animal     │
│         │   Rare ★★★     │     reveal        │
│         │   Size: Large  │                   │
│         │   [Golden ✨]  │  ← Variant badge  │
│         └────────────────┘                   │
│                                              │
│   📖 Registered in Collection Book! (new!)   │
│                                              │
│         [OK] [📖 View in Book]               │
└─────────────────────────────────────────────┘
```

**Ad Touchpoint**: Interstitial ad shown AFTER the player taps OK (never during reveal animation).

**Grade-Based Hatch Animation:**

| Grade | Animation |
|-------|-----------|
| Common | Egg cracks → simple particles |
| Uncommon | Egg cracks → green light beam |
| Rare | Egg cracks → blue flash + screen shake |
| Epic | Egg cracks → purple aura + screen shake + pixel fireworks |
| Legendary | Screen turns gold → egg EXPLODES → gold particle shower + fanfare SFX |

**Variant Reveal**: If color variant is non-Normal, additional reveal after grade:
- "✨ Golden Variant!" with gold shimmer overlay
- "🤍 Albino!" with white flash
- "🌈 SHINY!" with rainbow particle cascade

**Size Reveal**: Size badge appears below species name (Tiny/Small/Medium/Large/Giant).

---

### 2.8 Collection Book 📖

**Purpose**: Browse discovered/undiscovered species, track progress

```
┌─────────────────────────────────────────────┐
│          📖 Collection Book                  │
│    Progress: 124/1000 (12.4%) ████░░░░░░    │
│                                              │
│  [All] [Poultry] [Mammals] [Reptiles]        │
│  [Mythical-Fantasy] [Mythical-Prehistoric]   │  ← Family filter
│                                              │
│  Sort: [#ID] [Grade] [Recently Found]        │
│                                              │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐       │
│  │ 🐔   │ │ 🐱   │ │ ❓   │ │ ❓   │       │
│  │Chicken│ │Mooncat│ │ ???  │ │ ???  │       │
│  │★C    │ │★★★R  │ │★★U  │ │★★★★E│        │
│  └──────┘ └──────┘ └──────┘ └──────┘       │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐       │
│  │ 🐶   │ │ ❓   │ │ 🦊   │ │ ❓   │       │
│  │Jindo │ │ ???  │ │Vulpix│ │ ???  │        │
│  │★★U   │ │★C   │ │★★★R │ │★★★★★L│       │
│  └──────┘ └──────┘ └──────┘ └──────┘       │
│                                              │
│  ── Milestone Rewards ──                     │
│  [✅10%] [🔒25%] [🔒50%] [🔒75%] [🔒100%]  │
├──────────────────────────────────────────────┤
│  🏠Farm  🧬Breed  📖Book  🏛Market  🛒Shop  │
└──────────────────────────────────────────────┘
```

**Species Entry States:**

| State | Display |
|-------|---------|
| Discovered | Color sprite, full name, grade shown |
| Undiscovered (hint) | "???" + grade stars only + silhouette |
| Undiscovered (no hint) | "???" + lock icon |

**Species Detail (tap discovered species):**
```
┌─────────────────────────────────────────────┐
│ [← Back]                                     │
│          ┌────────────────┐                  │
│          │   🐱           │                  │
│          │   Mooncat      │                  │
│          └────────────────┘                  │
│                                              │
│  Grade: ★★★ Rare                             │
│  Family: Mammals > Feline                    │
│  Size Range: Small – Large                   │
│  Description: "A mysterious cat born under   │
│    moonlight. Its silver fur glows at night." │
│                                              │
│  First Found: 2026-01-15                     │
│  Times Owned: 3                              │
│                                              │
│  ── Color Variants Found ──                  │
│  [✅Normal] [✅Spotted] [🔒Melanistic]       │
│  [🔒Albino] [🔒Golden] [🔒Shiny]            │
│                                              │
│  ── Breeding Hint ──                         │
│  "Discovered from Bird × Feline combo"       │
│  "Higher happiness increases rare odds"      │
│  "Try using a Moonstone item..."             │
└─────────────────────────────────────────────┘
```

---

### 2.9 NPC Marketplace 🏛

**Purpose**: Buy/sell animals via NPC-driven economy (local, no server)

```
┌─────────────────────────────────────────────┐
│          🏛 Marketplace                      │
│                                              │
│  [🔥Hot] [⏰Ending Soon] [💰High Value] [🆕New]│
│  Filter: [Grade ▼] [Family ▼] [Price ▼]     │
│                                              │
│  ── NPC CATALOG (Buy) ──                     │
│  ┌───────────────────────────────────┐       │
│  │ 🐱 Mooncat  ★★★Rare  (L)        │       │
│  │ 😊92 ⚡88 💕75  [Spotted]        │       │
│  │ Price: 3,500G         [Buy Now]  │       │
│  │ Available: 11h 42m               │       │
│  └───────────────────────────────────┘       │
│  ┌───────────────────────────────────┐       │
│  │ 🦊 Blazefox  ★★★★Epic  (G)      │       │
│  │ 😊95 ⚡90 💕80  [Golden ✨]      │       │
│  │ Price: 85,000G        [Buy Now]  │       │
│  │ Available: 23h 15m               │       │
│  └───────────────────────────────────┘       │
│                                              │
│  ── MY LISTINGS (Sell) ──                    │
│  [📤 List Animal for Sale]                   │
│                                              │
│  🐔 Clucky → Current bid: 450G (3 NPC bids) │
│     Ends in: 6h 20m                         │
│                                              │
│  ── HISTORY ──                               │
│  [📜 Past Transactions (12)]                 │
├──────────────────────────────────────────────┤
│  🏠Farm  🧬Breed  📖Book  🏛Market  🛒Shop  │
└──────────────────────────────────────────────┘
```

**NPC Catalog**: Refreshes every 24 hours. Stock determined by player progression level + seeded RNG. Higher progression → rarer animals appear.

**Listing Flow:**
```
┌─────────────────────────────────────────────┐
│ [× Cancel]      List for Sale     [Confirm] │
│                                              │
│  Select animal:                              │
│  ┌──────┐ ┌──────┐ ┌──────┐                │
│  │ 🐱   │ │ 🐶   │ │ 🦊   │                │
│  │Luna  │ │Rex   │ │Ruby  │                │
│  │★★★R  │ │★★U   │ │★★★R  │                │
│  └──────┘ └──────┘ └──────┘                │
│                                              │
│  Starting Price: [___________] G             │
│  (Min 1,000G / Suggested: 2,000G)           │
│                                              │
│  Duration: [12h] [24h] [48h]                │
│                                              │
│  Fee: 5% of final sale price                │
│  ⚠️ Animal unavailable during listing        │
└─────────────────────────────────────────────┘
```

**NPC Bidding Behavior:**
- NPC bidders appear at semi-random intervals
- Bid amounts: +10–25% above previous bid
- Number of bids correlates with animal grade/rarity
- Common animals: 1–3 NPC bids
- Legendary animals: 8–15 NPC bids
- Determines using seeded PRNG for consistency

**Ad Touchpoint**: Interstitial ad shown after completing a marketplace transaction (buy or sell).

---

### 2.10 Shop 🛒

**Purpose**: Purchase items and currency
- Animal shop policy: sells pure species only (`H_*` synthetic hybrids are not sold in shop).

```
┌─────────────────────────────────────────────┐
│          🛒 Shop                             │
│                           Gold: 1,250G 💎12  │
│                                              │
│ [🍖Feed] [🧪Items] [🏡Farm] [💎Premium]     │
│                                              │
│ ── 🍖 Feed ──                                │
│ ┌──────────────────────────────────┐         │
│ │ 🌾 Basic Feed                    │         │
│ │ Happiness +5, Stamina +10       │         │
│ │ 50G                  [Buy]      │         │
│ └──────────────────────────────────┘         │
│ ┌──────────────────────────────────┐         │
│ │ 🥩 Premium Feed                  │         │
│ │ Happiness +15, Stamina +25      │         │
│ │ 200G                 [Buy]      │         │
│ └──────────────────────────────────┘         │
│                                              │
│ ── 🧪 Breeding Items ──                     │
│ ┌──────────────────────────────────┐         │
│ │ 🔥 Flame Stone                   │         │
│ │ Unlocks Fire-type Rare+ results  │         │
│ │ 800G                 [Buy]      │         │
│ └──────────────────────────────────┘         │
│ ┌──────────────────────────────────┐         │
│ │ ✨ Gilded Dust                   │         │
│ │ Chance for Golden color variant  │         │
│ │ 2,000G               [Buy]     │         │
│ └──────────────────────────────────┘         │
│                                              │
│ ── 📺 Free Item (Ad) ──                     │
│ ┌──────────────────────────────────┐         │
│ │ 🎁 Watch Ad → Free Random Item!  │         │  ← Rewarded ad
│ │ Today: 0/1 claimed              │         │
│ └──────────────────────────────────┘         │
│                                              │
│ ── 💎 Premium ──                             │
│ 💎10 → $0.99   💎55 → $4.99                 │
│ 💎120 → $9.99  💎650 → $49.99               │
│                                              │
│ 🚫 Remove Ads → $4.99 (one-time)            │
├──────────────────────────────────────────────┤
│ 🏠Farm  🧬Breed  📖Book  🏛Market  🛒Shop   │
└──────────────────────────────────────────────┘
```

**Purchase Confirmation Popup:**
```
┌─────────────────────────────┐
│     Confirm Purchase         │
│                              │
│  🔥 Flame Stone × 1         │
│  Price: 800G                 │
│                              │
│  Quantity: [-] 1 [+]         │
│  Total: 800G                 │
│                              │
│  [Cancel]     [Buy]          │
└─────────────────────────────┘
```

**Ad Touchpoint**: "Watch Ad → Free Random Item!" once per day. Grants 1 random Common/Uncommon breeding item.

---

### 2.11 Notifications

**Purpose**: In-game event alerts

```
┌─────────────────────────────────────────────┐
│ [← Back]          🔔 Notifications           │
│                                              │
│  ● Breeding complete!              5m ago    │
│    Clucky × Luna produced an egg             │
│                                              │
│  ● Marketplace bid received!      30m ago    │
│    NPC Trader offered 1,200G for...          │
│                                              │
│  ○ Egg hatched!                   2h ago     │
│    A new animal is waiting!                  │
│                                              │
│  ○ Auction sold!                 yesterday   │
│    Mooncat sold for 3,500G                   │
└─────────────────────────────────────────────┘
```

**Notification Types:**

| Type | In-App | Push | Tap Action |
|------|--------|------|------------|
| Breeding complete | ✅ | ✅ | → Breeding Lab (egg) |
| Egg hatch ready | ✅ | ✅ | → Hatch animation |
| Marketplace bid | ✅ | ✅ | → Listing detail |
| Marketplace sold | ✅ | ✅ | → Transaction result |
| Stamina recovered | ✅ | ❌ | → Animal detail |
| Collection milestone | ✅ | ✅ | → Collection Book (reward) |
| Daily reward available | ✅ | ✅ | → Shop (claim) |

**Push Notifications**: Implemented via local `UNUserNotificationCenter` (no server needed). Scheduled at breeding/hatching start time + duration.

---

### 2.12 Settings ⚙️

```
┌─────────────────────────────────────────────┐
│ [← Back]          ⚙️ Settings               │
│                                              │
│  ── Account ──                               │
│  Nickname: Ranch LegendsFan         [Change]        │
│  Apple ID: Connected                         │
│  Game Center: Connected                      │
│                                              │
│  ── Language ──                              │
│  Language: English            [Change ▼]     │
│  (English, 한국어, 日本語, 简体中文, Español) │
│                                              │
│  ── Notifications ──                         │
│  Breeding/Hatching           [ON 🔵]         │
│  Marketplace                 [ON 🔵]         │
│  Daily Rewards               [ON 🔵]         │
│                                              │
│  ── Sound ──                                 │
│  Background Music           [████░░] 70%     │
│  Sound Effects              [█████░] 85%     │
│                                              │
│  ── Other ──                                 │
│  Terms of Service                [>]         │
│  Privacy Policy                  [>]         │
│  Support                         [>]         │
│  Restore Purchases               [>]         │
│  App Version: v1.0.0                         │
│                                              │
│  [🔴 Sign Out]                               │
│  [⚠️ Delete Account]                         │
└─────────────────────────────────────────────┘
```

**Localization Note**: Language selector changes ALL in-game text including animal names, collection entries, and item descriptions. Animal names use localized string tables.

---

## 3. Navigation Summary

### 3.1 Core Loop Flow
```
Farm (Home)
  ├─ Tap animal → Action popup → Feed/Play/Pet
  ├─ Tap animal → Details → Animal Detail
  │   ├─ Breed → Breeding Lab (auto-fills slot)
  │   ├─ List Sale → Marketplace listing
  │   └─ Sell Now → Confirm popup → Gold earned
  ├─ Tab: Breed → Select A + B + Item → Start → Egg
  │   └─ Egg hatch → Reveal animation → New animal → Collection
  ├─ Tab: Book → Species grid → Species detail
  ├─ Tab: Market → Browse/Buy/List/Sell
  └─ Tab: Shop → Categories → Purchase
```

### 3.2 Ad Touchpoints Summary

| Location | Type | Trigger | Cap |
|----------|------|---------|-----|
| Breeding Lab | Rewarded | Player taps "+5% Rare Boost" | 3/day |
| Egg Hatch | Rewarded | Player taps "Free Hatch" | 2/day |
| Shop | Rewarded | Player taps "Free Random Item" | 1/day |
| Farm (re-entry) | Interstitial | Return after 30+ min | 1/session |
| Post-breeding result | Interstitial | After tapping OK on hatch reveal | 1/20 min |
| Post-marketplace txn | Interstitial | After buy/sell confirmation | 1/20 min |
| Daily Spin | Rewarded | Daily wheel spin | 1/day |
| Stamina Restore | Rewarded | Quick stamina recovery | 3/day |
| Double Gold | Rewarded | 2× on next NPC sale | 2/day |

### 3.3 Deep Links (Push Notification Entry Points)

| Push Content | Destination |
|-------------|-------------|
| Breeding complete | Breeding Lab → Egg view |
| Hatch ready | Hatch animation screen |
| Marketplace bid | Listing detail |
| Marketplace sold | Transaction result |
| Daily reward | Shop → Claim section |
| App icon tap | Farm (Home) |

### 3.4 Popups & Modals

| Popup | Trigger | Content |
|-------|---------|---------|
| Animal Action | Tap animal on farm | Feed/Play/Pet/Details |
| Purchase Confirm | Shop buy button | Quantity, total, confirm/cancel |
| Sell Now Confirm | Instant sell button | Price breakdown, confirm/cancel |
| Listing Confirm | Marketplace list button | Start price, duration, fee |
| Slot Expansion | Farm [+ Expand] | Cost, confirm/cancel |
| Reward Claim | Collection milestone | Reward contents, claim button |
| Level Up | Animal levels up | New level, unlocked content |
| Error | Network/system error | Message, retry/dismiss |
| Variant Reveal | Non-normal variant hatched | Variant name + special animation |
