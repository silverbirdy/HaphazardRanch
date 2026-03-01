# Ranch Legends - Devil's Advocate Review

**Reviewer**: Devil (Critical Reviewer)
**Date**: 2026-02-22
**Status**: Phase 1 Complete Review
**Documents Reviewed**: PRD, Market Research, Screen Flow, iOS Design Spec, Animal Species

---

## CRITICAL CONTRADICTION ALERT

Before any feature-level review, there is a **fundamental architectural contradiction** that must be resolved immediately.

### The Server vs. Local Problem (Severity: BLOCKER)

The project brief states: **"No backend (fully local). Free-to-play with AdMob monetization."**

However, the PRD specifies:
- REST API (auction/trade sync) — Section 8
- Node.js/NestJS + PostgreSQL server — Section 8
- WebSocket (auction bid notifications) — Section 8
- Apple Sign In + Game Center authentication — Section 8
- Player-to-player auction bidding (PlayerA, PlayerB) — Section 4.4

**This is a BLOCKER.** The entire auction system, which is marketed as a core differentiator ("이중 경제: 경매(PvP 거래) + 즉시판매(NPC 안전망)"), **cannot function without a server**. The team must decide:

| Option | Implication |
|--------|------------|
| A) Go fully local (no server) | Remove PvP auction entirely. Replace with NPC-only economy. Rewrite PRD Sections 4.4, 8, 9. |
| B) Build a server | Add significant cost, development time, and operational complexity. Need server team. |
| C) Hybrid (Game Center leaderboards + local) | Very limited multiplayer. No real-time auction possible. |

**Recommendation**: Option A for MVP. The PvP auction is the PRD's biggest feature but also its biggest risk. Ship without it, validate the core breeding loop first, add server-based auction in v1.1 if the game finds product-market fit.

### The Category Removal Cascade — Aquatic AND Reptile (Severity: BLOCKER)

**Update (2026-02-22)**: Categories narrowed to **Poultry, Mammal, Mythical only**. Both Aquatic and Reptile are removed.

However, `animal-species.md` still includes both families in full. The cascade damage is catastrophic.

#### Direct Removals (9 species)

| # | Species | Grade | Family | Status |
|---|---------|-------|--------|--------|
| 015 | Lizard | ★ Common | Reptile | **REMOVED** |
| 016 | Chameleon | ★★★ Rare | Reptile | **REMOVED** |
| 017 | Turtle | ★★ Uncommon | Reptile | **REMOVED** |
| 018 | Baby Dragon | ★★★★ Epic | Reptile | **REMOVED** |
| 019 | Dragon | ★★★★★ Legendary | Reptile | **REMOVED** |
| 020 | Goldfish | ★ Common | Aquatic | **REMOVED** |
| 021 | Seahorse | ★★ Uncommon | Aquatic | **REMOVED** |
| 022 | Giant Octopus | ★★★ Rare | Aquatic | **REMOVED** |
| 023 | Sea Dragon | ★★★★ Epic | Aquatic | **REMOVED** |

#### Broken Recipes — Cascading Failures (4 more species)

| # | Species | Grade | Original Recipe | Broken Because |
|---|---------|-------|----------------|----------------|
| 003 | Duck | ★ Common | Chicken x **Goldfish** | Goldfish removed (Aquatic) |
| 004 | Peacock | ★★★ Rare | Golden Chicken x **Duck** | Duck's recipe broken |
| 005 | Phoenix | ★★★★★ Legendary | **Peacock** x **Baby Dragon** | Both broken/removed |
| 025 | Kirin | ★★★★★ Legendary | Unicorn x **Dragon** | Dragon removed (Reptile) |

#### What Survives: 12 of 25 Species (48%)

| # | Species | Grade | Family | Recipe | Status |
|---|---------|-------|--------|--------|--------|
| 001 | Chicken | ★ | Poultry | Start animal | OK |
| 002 | Golden Chicken | ★★ | Poultry | Chicken x Chicken | OK |
| 006 | Wild Cat | ★ | Mammal | Chicken x Chicken (10% mutation) | OK |
| 007 | Moonlight Cat | ★★★ | Mammal | Wild Cat x Chicken | OK |
| 008 | Jindo Dog | ★★ | Mammal | Wild Cat x Wild Cat | OK |
| 009 | Rabbit | ★ | Mammal | Chicken x Wild Cat | OK |
| 010 | Snow Rabbit | ★★★ | Mammal | Rabbit x Rabbit | OK |
| 011 | Fox | ★★ | Mammal | Jindo Dog x Wild Cat | OK |
| 012 | Nine-Tail Fox | ★★★★★ | Mammal | Fox x Moonlight Cat | OK |
| 013 | Sheep | ★★ | Mammal | Rabbit x Jindo Dog | OK |
| 014 | Unicorn | ★★★★ | Mythical | Sheep x Snow Rabbit | OK |
| 024 | Spirit | ★★★★ | Mythical | Moonlight Cat x Snow Rabbit | OK |

#### Post-Removal Grade Distribution — DEVASTATED

| Grade | Before | After | Lost | Impact |
|-------|--------|-------|------|--------|
| ★ Common | 5 | 3 | -2 (Lizard, Goldfish) | Mutation pool shrinks — only Wild Cat from Chicken x Chicken |
| ★★ Uncommon | 7 | 4 | -3 (Turtle, Seahorse, Duck) | OK — still functional |
| ★★★ Rare | 5 | 2 | -3 (Chameleon, Octopus, Peacock) | **SEVERE** — only 2 rare species |
| ★★★★ Epic | 4 | 2 | -2 (Baby Dragon, Sea Dragon) | Unicorn and Spirit only |
| ★★★★★ Legendary | 4 | **1** | -3 (Dragon, Phoenix, Kirin) | **CRITICAL — Only Nine-Tail Fox** |

#### The Legendary Crisis

The game's aspirational endgame is destroyed:
- **Before**: 4 Legendaries (Phoenix, Nine-Tail Fox, Dragon, Kirin)
- **After**: **1 Legendary** (Nine-Tail Fox only)

A collection game with only ONE top-tier trophy animal has no endgame. Once a player gets Nine-Tail Fox, there is nothing left to chase. The "ultimate breeding" that Kirin represented (Unicorn x Dragon at 75% bestiary completion) — the game's capstone goal — is gone.

#### The Poultry Crisis

Poultry family is reduced to **2 species** (Chicken and Golden Chicken). This is not a "family" — it's a dead-end. The player starts in Poultry but must immediately leave it because there's nothing to do there. The bestiary's Poultry tab will feel empty and pointless.

#### The Mammal Dominance Problem

9 of 12 surviving species are Mammals. The game is essentially "Mammal Breeder with 2 Chickens and 2 Mythicals." There's no variety in gameplay feel — every breeding pair is some combination of cats, dogs, rabbits, foxes, and sheep.

#### The Breeding Tree Narrows to a Single Path

The surviving tree is essentially linear:
```
Chicken
├── Chicken x Chicken → Golden Chicken (dead end)
├── (10% mutation) → Wild Cat
│   ├── Wild Cat x Chicken → Moonlight Cat
│   │   ├── Moonlight Cat x Fox → Nine-Tail Fox (THE ONLY LEGENDARY)
│   │   └── Moonlight Cat x Snow Rabbit → Spirit
│   ├── Wild Cat x Wild Cat → Jindo Dog
│   │   └── Jindo Dog x Wild Cat → Fox
│   └── Chicken x Wild Cat → Rabbit
│       ├── Rabbit x Rabbit → Snow Rabbit
│       └── Rabbit x Jindo Dog → Sheep
│           └── Sheep x Snow Rabbit → Unicorn
└── (NO more mutations — Lizard/Goldfish removed)
```

There's only **one meaningful branch point** (Wild Cat). Every player follows the exact same path. There's no exploration, no alternate routes, no "I wonder what happens if..." moments.

#### Recommendation: This Requires a FULL Redesign, Not a Patch

Removing 2 of 5 families while keeping the same tree structure doesn't work. The team has three options:

**Option A — Expand Remaining Families (Recommended)**:
- Add 8-12 new species across Poultry, Mammal, and Mythical
- Design at least 3 new Legendaries (target: 4 total)
- Add at least 3 new Rares (target: 5 total)
- Create multiple breeding paths — at least 2 distinct routes to each Legendary
- Add new base mutation from Chicken x Chicken (replace Lizard/Goldfish slots)
- **Rough scope**: Redesign ~60% of the species list and entire breeding tree

**Option B — Restore Reptile, Remove Only Aquatic**:
- Reptile provides the Dragon lineage (Baby Dragon → Dragon → Kirin), which is the game's most exciting content
- Only 4 species lost (Aquatic) instead of 13
- Remap Duck's recipe to not need Goldfish (e.g., Chicken x Lizard → Duck)
- **Rough scope**: Remap 2-3 recipes, add 2-3 replacements

**Option C — Reduce Total Scope Accordingly**:
- Accept 12 species as MVP
- But this makes the content cliff arrive in ~1 week instead of ~3 weeks
- Must have v1.1 expansion species READY at launch

**My strong recommendation is Option B.** Reptile → Dragon → Kirin is the game's most aspirational content chain. Removing it guts the endgame. Aquatic removal is fine (4 species, none critical to the main tree if Duck is remapped). But losing Dragons in a creature-collection game is self-inflicted damage.

---

## 1. Game Design Risks

### 1.1 Punishing Early Game Funnel (Severity: HIGH)

The player starts with **1 Chicken**. To unlock the game's core diversity:

```
Chicken x Chicken → 50% another Chicken, 20% Golden Chicken, 10% Wild Cat, 10% ???, 10% FAIL
```

With Reptile and Aquatic removed, the Lizard (5%) and Goldfish (5%) mutation slots are gone. **Wild Cat is now the ONLY mutation path out of Poultry.** That 10% chance is the entire game's gateway.

- Each breeding attempt costs **1-hour wait + 30 min hatching + 6-hour cooldown** = ~7.5 hours per attempt
- To unlock Wild Cat (the ONLY path to 9 of 12 species): **10% chance per attempt**
- Expected time to first Wild Cat: ~10 attempts = **~75 hours** (3+ days of real time)
- **There are NO other mutations to discover.** Failed mutations now yield... nothing new.

With the old 5-family system, at least a failed Wild Cat roll might yield a Lizard or Goldfish, giving the player *something* new. Now it's Wild Cat or bust. A player who breeds Chickens 15 times and only gets Chickens and Golden Chickens has seen 100% of the Poultry family. They will quit.

**Recommendation** (UPGRADED to CRITICAL given 3-category change):
- **MUST give Wild Cat as a starting animal** alongside Chicken. There is no alternative path. Making players RNG-grind for the only gateway species is a retention death sentence.
- Or: Guarantee Wild Cat on the 2nd or 3rd breed (scripted early game)
- Remove the "fail (no egg)" outcome entirely
- Redesign the mutation table to include new base species for the remaining categories

### 1.2 Breeding Slot Bottleneck (Severity: HIGH)

Only **1 breeding slot** is available at a time (PRD: "최대 1건 동시 진행"). With breeding taking 1-4 hours + hatching 0.5-2 hours + cooldown 4-12 hours, a dedicated player can do **2-3 breeds per day maximum**.

With 25 species and deep dependency chains (Chicken → Golden Chicken → Peacock → Phoenix requires at minimum 3 sequential breeds), completing the bestiary takes **months**.

KPI says "교배 시도 횟수/DAU: 3회+" but mathematically, 3 breeds/day is the **theoretical maximum** for active players, not an average.

**Recommendation**:
- Allow 2 breeding slots from the start
- Sell additional slots (3rd, 4th) as premium progression
- Reduce breeding time for Common/Uncommon to 30 minutes

### 1.3 Deterministic Recipes Kill Replayability (Severity: MEDIUM)

The breeding system uses **fixed recipes**: Wild Cat x Chicken = Moonlight Cat (always, with probability). Once a player knows the recipes (which are revealed via hints), breeding becomes a checklist, not exploration.

The "surprise" factor disappears after ~2 weeks. Players will just follow wiki guides.

**Recommendation**:
- Add random mutation outcomes (small chance of unexpected species from any breeding)
- Add seasonal/time-based variant recipes that rotate
- Consider environmental factors (weather, farm decorations) that influence outcomes

### 1.4 Color Variants Not Designed (Severity: MEDIUM)

The project brief mentions "Color variants (Albino, Golden, Shiny) with massive price multipliers" but **no document specifies**:
- How many color variants exist per species
- What triggers color variants
- What the price multipliers are
- Whether color variants count as separate bestiary entries

This is a major content multiplier that's completely undesigned.

**Recommendation**: Design the color variant system before development. It fundamentally affects art pipeline (every variant = new sprite sheet), economy (price multipliers), and bestiary scope.

### 1.5 Size Tiers Not Designed (Severity: MEDIUM)

The project brief mentions "Size tiers affect price (Tiny to Giant)" but this system is **absent from all documents**.

**Recommendation**: Either design it or explicitly cut it from MVP scope.

---

## 2. Economy Risks

### 2.1 NPC Auction is Just "Instant Sell with Extra Steps" (Severity: HIGH)

If the game is truly local (no server), the auction house can only feature NPC bidders. This means:
- Players set a price → NPCs "bid" → player gets gold after a timer
- This is functionally identical to the Instant Sell system but with a 12-48 hour delay

There's no reason for players to use the auction over instant sell unless auction prices are significantly higher. But if they are, instant sell becomes useless.

**Recommendation**:
- If going local-only: Replace auction with a "Market Board" where sell prices fluctuate based on supply/demand algorithms (simulated economy)
- Create meaningful difference: Auction gives 2-3x instant sell price but locks the animal for 24 hours

### 2.2 Gold Sink Deficit (Severity: HIGH)

Gold sources:
- Auction sales (from NPC buyers = gold printed from nothing)
- Instant sell (gold printed from nothing)

Gold sinks:
- Feed (50-500G per purchase)
- Items (breeding accelerators, cooldown reduction)
- Farm expansion (one-time purchases)

**Problem**: Animals are literally gold-printing machines with no cap. A player with 20 animals can generate thousands of gold/day by selling commons. With limited sinks, gold becomes worthless quickly.

The PRD acknowledges this risk but only proposes "수수료 조절, 시즌 리셋" — resetting currency is extremely hostile to players.

**Recommendation**:
- Add recurring gold sinks: daily maintenance costs per animal, breeding fees, feed that decays
- Cap NPC buy prices based on total gold in economy (dynamic pricing)
- Add a prestige/reset system that's opt-in and rewarding, not forced

### 2.3 Legendary Animals Break the Economy (Severity: MEDIUM)

Legendary instant sell: **30,000G**. Common instant sell: **60G**. That's a **500x difference**.

A player with one Dragon can sell it for 30,000G, buy 600 basic feeds (50G each), and bootstrap an entirely new farm. The moment a player gets their first Legendary, economic pressure evaporates.

**Recommendation**:
- Legendaries should be unsellable (or sellable only once with a special quest)
- Or reduce the price gap (10x-50x max, not 500x)
- Or add level-gated unlock for selling higher-tier animals

---

## 3. Technical Risks

### 3.1 Art Pipeline is Massive (Severity: HIGH)

MVP requires:
- 25 species x 5 grade variants = **125 sprite sheets** (PRD says 20 species, animal-species has 25 — another inconsistency)
- Each sheet: 16 frames at 32x32 base + @2x + @3x = **48 sprites per sheet**
- Total: **6,000 individual sprite frames** for animals alone
- Plus: environment tiles, UI assets, effects, eggs (5 variants)

For a pixel art game, this is still substantial. A single artist would need **3-4 months** just for animal sprites.

**Question**: Are "grade variants" actual visual changes (different sprite per grade)? If Golden Chicken looks different from common Chicken, that's 125 unique designs. If it's just a color swap, it's much easier but less exciting.

**Recommendation**:
- Use color palette swaps for grade variants (1 base design, 5 color palettes per species)
- This reduces unique designs from 125 to 25
- MVP with 15 species, not 25

### 3.2 SpriteKit + SwiftUI Integration (Severity: MEDIUM)

The design calls for SpriteKit (farm scene, animations, particles) embedded in a SwiftUI app (UI, navigation, system screens). This hybrid architecture has known pain points:
- `SpriteView` in SwiftUI has memory management quirks
- Touch events need careful routing between SwiftUI and SpriteKit layers
- State synchronization between SwiftUI's `@State`/`@Observable` and SpriteKit's scene graph

**Recommendation**:
- Prototype the farm screen early (SpriteKit scene in SwiftUI with touch interactions)
- Define clear boundaries: SpriteKit handles ONLY the farm canvas, SwiftUI handles everything else
- Consider using SpriteKit for the entire game if the UI is simple enough

### 3.3 Local Data Growth (Severity: MEDIUM)

With 20 farm slots, breeding history, bestiary, and auction logs, the SwiftData store will grow over time. Consider:
- Each animal: stats, parents, birth date, sprite reference = ~500 bytes
- Breeding history (for the tree display): grows linearly
- Auction history: if stored, grows indefinitely

Not a major concern for v1.0, but **no backup/restore system is designed**. If a player loses their phone, everything is gone.

**Recommendation**:
- Implement iCloud sync (CloudKit + SwiftData) for save data
- This is nearly free and expected by iOS users
- Add manual save export/import as backup

### 3.4 iPhone Compatibility Concern (Severity: LOW)

PRD says "iPhone 12 이상 권장" but targets iOS 16.0+. iOS 16 supports iPhone 8 and above. A pixel art game with SpriteKit should run fine on iPhone 8.

**Recommendation**: Target iPhone 8+ to maximize addressable market. Pixel art is lightweight.

---

## 4. Monetization Risks

### 4.1 No Rewarded Ad System Designed (Severity: HIGH)

The project brief says "Free-to-play with AdMob monetization" but **no document describes where ads appear**. The shop mentions "프리미엄" IAP packages but no ad placements.

For an F2P casual game, rewarded ads are the primary revenue driver. Without them:
- Banner ads: ~$0.10 eCPM → negligible
- Interstitial ads: intrusive, causes uninstalls if frequent
- Rewarded ads: player-initiated, high eCPM ($5-15), positive user experience

**No rewarded ad touchpoints are designed.**

**Recommendation**: Design rewarded ad placements immediately:
- Watch ad → skip breeding cooldown
- Watch ad → instant egg hatch
- Watch ad → bonus gold multiplier on sale
- Watch ad → extra breeding attempt (temporary slot)
- Watch ad → reveal a bestiary hint
- Daily "free gift" via rewarded ad

### 4.2 ARPU Target Disconnect (Severity: HIGH)

Target ARPU: $0.50. But:
- If AdMob-only (no IAP): rewarded ads yield ~$0.05-0.15 per user per day. Monthly ARPU ≈ $1.50-4.50. This is feasible IF rewarded ad frequency is designed.
- If IAP-focused: need whale spending. But gem packages ($0.99-$49.99) with only "instant hatch" and "cooldown skip" as uses won't drive high IAP conversion.

**The PRD describes IAP gem packages but the brief says AdMob monetization.** Which is it?

**Recommendation**: Decide the monetization model clearly:
- Option A: Ad-supported (primary rewarded ads, no/minimal IAP) — simpler, lower revenue, wider audience
- Option B: IAP-supported (gems, passes, cosmetics) — higher revenue potential, needs more design
- Option C: Hybrid (rewarded ads + cosmetic IAP) — recommended. Ads for progression, IAP for cosmetics/decorations

### 4.3 No Battle Pass / Subscription Revenue (Severity: MEDIUM)

The most successful mobile games in 2025-2026 use Battle Pass or subscription models for predictable revenue. Ranch Legends's v1.0 has neither.

**Recommendation**: Design a "Breeding Pass" for v1.0:
- Free tier: daily rewards, breeding hints
- Premium tier ($4.99/month): extra breeding slot, exclusive color variants, reduced cooldowns, ad-free option

---

## 5. Market Risks

### 5.1 Competitor Analysis is Superficial (Severity: HIGH)

The market research compares Ranch Legends to:
- Tamagotchi (2023) — different genre (pet sim, not breeding)
- Axie Infinity (2018) — blockchain game, now dead
- Pokemon — billion-dollar IP, incomparable
- Stardew Valley — farming sim, not breeding
- Neko Atsume — collection game, no breeding
- Tiny Pixel Farm — closest competitor, dismissed in one paragraph

**Missing competitors that are actually relevant**:
- **Merge Dragons / Merge Magic** (Gram Games/Zynga) — merge-to-discover, collection, 100M+ downloads
- **My Singing Monsters** (BBB) — breeding monsters, bestiary, huge revenue
- **Dragon City / Monster Legends** (Socialpoint) — breeding + collection + battle, direct competitor model
- **Disco Zoo** (NimbleBit) — pixel art animal collection

**My Singing Monsters** alone proves the breeding+collection+bestiary model works at scale. It should be the PRIMARY benchmark, not Pokemon.

**Recommendation**: Deep-dive analysis on My Singing Monsters, Dragon City, and Merge Dragons. Study their:
- First-time user experience
- Breeding timers and probabilities
- Monetization touchpoints
- Content cadence and retention strategies

### 5.2 SOM Target is Disconnected (Severity: MEDIUM)

The market research claims SOM = $1.2M/year ($100K/month). With 10,000 DAU and $0.50 ARPU:
- Monthly revenue = 10,000 × $0.50 × 30 = $150,000

This math roughly works, but getting to 10,000 DAU with zero marketing budget, no IP recognition, and no viral mechanic is extremely optimistic. For context:
- Tiny Pixel Farm (established studio, similar genre): ~50K total downloads
- Neko Atsume (viral hit): took 2 years to go viral

**Recommendation**: Plan for 1,000-3,000 DAU in the first 3 months. Adjust revenue expectations to $15K-45K/month. Ensure server costs (if any) and art costs are covered at this scale.

### 5.3 No Viral/Social Mechanic (Severity: HIGH)

The PRD has **zero sharing features** at MVP:
- No screenshot sharing of rare animals
- No "I discovered X" social posts
- No friend system
- No farm visiting

For a collection game, social sharing is the #1 organic growth driver. When someone hatches a Legendary Dragon, they should want to show it off.

**Recommendation**: Add minimal social features to MVP:
- Share button on hatch results (generate a pretty pixel art card → share to Instagram/Twitter)
- Game Center achievements integration
- This is low-effort, high-impact

---

## 6. Scope Risks

### 6.1 MVP is Overloaded (Severity: HIGH)

The MVP includes:
- Animal nurturing system (4 growth stages, 3 stats, 3 interaction types)
- Breeding system (probability tables, special conditions, pity system)
- Egg hatching (with elaborate animations per grade)
- Bestiary (categories, hints, milestone rewards)
- Auction house (time-based bidding, registration, bid tracking)
- Instant sell
- Shop (4 categories)
- Farm home (SpriteKit scene, time-of-day changes, animal AI movement)
- 25 animal species (125 sprite variants)
- Push notifications (7 types)
- Tutorial (7 steps)
- Settings
- Apple Sign In + Game Center

**For a solo developer or small team, this is 6-9 months of work minimum.**

**Recommendation — Cut for True MVP (3 months)**:
- Remove: Auction house (redesign for v1.1)
- Remove: Time-of-day background changes (nice-to-have)
- Remove: Push notifications for non-critical events
- Simplify: 15 species instead of 25 (reduces art by 40%)
- Simplify: 3 growth stages instead of 4 (remove "Young" stage)
- Simplify: 2 stats instead of 3 (remove Bond, fold its effects into Happiness)
- Simplify: Farm expansion to 12 max instead of 20

### 6.2 Content Cliff Accelerated to ~1 Week (Severity: HIGH — upgraded from MEDIUM)

With only 12 surviving species (down from 25), an active player breeding 2-3 times per day will discover most species within **5-7 days**. The bestiary goes from "3-week journey" to "1-week sprint."

After that:
- Bestiary is 80%+ complete (only Nine-Tail Fox left as hard target)
- Gold is plentiful (nothing to spend on)
- No new mechanics unlock
- No social features to keep them engaged
- The single Legendary (Nine-Tail Fox) becomes the only remaining goal

**Recommendation**:
- The species count MUST be expanded before launch (see Category Removal Cascade section)
- Plan content updates BEFORE launch — v1.1 species must be READY at ship date
- Add weekly rotating "Featured Breeding" with bonus rates
- Add daily quests (even simple ones: "Feed 5 animals", "Breed once") for retention
- Color variants become MORE critical — they're the only content multiplier left

---

## 7. Missing Systems

### 7.1 Critical Missing (Must have for MVP)

| System | Why It's Needed |
|--------|----------------|
| **Ad Placement Design** | Primary monetization. Without this, no revenue. |
| **Offline Progress** | Players will leave for hours. What happens when they return? Do animals eat automatically? Do stats decay? |
| **Save/Backup (iCloud)** | Data loss = permanent uninstall. iOS users expect iCloud sync. |
| **Daily Login Reward** | Cheapest retention mechanic. Every competitor has it. |
| **Sharing/Screenshot** | Only organic growth channel at MVP. |
| **Onboarding Economy** | How much gold does the tutorial give? What's the first hour economy curve? |

### 7.2 Important Missing (Should have for v1.0)

| System | Why It's Needed |
|--------|----------------|
| **Energy/Action Points** | Currently only breeding has stamina cost. What limits playing 24/7? What creates return triggers? |
| **Achievement System** | "First Rare", "10 breeds", "All Poultry found" etc. = dopamine hits |
| **Animal Happiness Decay** | Without decay, Happiness only goes up. No reason to return to care for animals. |
| **Breeding Log/History** | "I bred Cat x Dog and got X" — essential for strategic players |
| **Item System Detail** | Shop lists "교배 촉진제, 체력 회복약, 쿨다운 감소권" but no item specs, costs, or drop rates |

### 7.3 Nice-to-Have Missing (v1.1 target)

| System | Why It's Needed |
|--------|----------------|
| **Seasonal Events Framework** | PRD promises seasonal content but no framework for how events work |
| **Analytics Event Spec** | PRD lists Firebase + Amplitude but no event taxonomy |
| **A/B Testing Framework** | Needed to optimize breeding probabilities and monetization |
| **Localization Plan** | "Global launch" mentioned but no L10n strategy. At minimum: EN, KO, JA, ZH |

---

## 8. Document Inconsistencies

| Issue | Location | Details |
|-------|----------|---------|
| Animal count | PRD vs Species | PRD says "20종 이상", Species doc has 25. Which is correct? |
| Aquatic animals | Brief vs Species | Brief says removed, Species doc still includes them |
| Server requirement | Brief vs PRD | Brief says local-only, PRD specifies full server stack |
| Bestiary categories | PRD vs Brief | PRD Section 4.3 lists "해양" category, Brief says removed |
| Uncommon count | Species Section 3 | Table says 6 but lists 7 (황금닭, 오리, 진돗개, 여우, 양, 거북, 해마) |
| Rare count | Species Section 3 | Table says 6 but lists 5 (공작, 달빛고양이, 눈토끼, 카멜레온, 거대문어) |
| Monetization model | Brief vs PRD | Brief: "AdMob", PRD: IAP gems + auction premium |
| PRD Section 4.3 bestiary | PRD | Lists 5 families including 해양, contradicts aquatic removal |

---

## 9. Summary

### Risk Severity Matrix (Updated with Reptile Removal)

| Severity | Count | Key Issues |
|----------|-------|-----------|
| **BLOCKER** | 2 | Server vs Local architecture; Category removal cascade (only 12 species survive, 1 Legendary, breeding tree collapsed) |
| **HIGH** | 9 | Early game funnel (Wild Cat is only gateway), breeding bottleneck, gold sink deficit, no ad design, ARPU disconnect, no viral mechanic, MVP scope, missing market analysis, content cliff accelerated to ~1 week |
| **MEDIUM** | 7 | Color/size variants undesigned, economy scaling, SpriteKit integration, data backup, deterministic recipes, SOM disconnect, no battle pass |
| **LOW** | 1 | iPhone compatibility target |

### Top 3 Actions Required

1. **REBUILD THE SPECIES & BREEDING TREE**: With Aquatic + Reptile removed, 52% of content is gone. Only 1 Legendary survives. The Poultry family is a dead-end (2 species). The breeding tree is a single linear path. **Strongly recommend restoring Reptile** (Option B in the cascade analysis above) — losing Dragons in a creature-collection game is unacceptable. If Reptile stays removed, need 8-12 new species designed across the 3 remaining families BEFORE any other work proceeds.

2. **RESOLVE THE ARCHITECTURE**: Local-only vs. server. This decision cascades to auction design, monetization, social features, and save system. Every day without this decision is wasted design work.

3. **DESIGN THE MONEY**: Where do ads go? What drives IAP? What are the gold sinks? The current economy design will either produce zero revenue (no ad placements) or collapse within weeks (gold hyperinflation).

---

*This review is intentionally harsh. Every risk identified here is a risk that could kill Ranch Legends before it finds its audience. The core concept — pixel breeding with a bestiary — is genuinely appealing. But the gap between the concept and the execution plan is significant. Fix the foundations before writing a single line of code.*
