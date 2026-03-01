# Ranch Legends — Game Design Document (GDD)

**Version**: 2.1
**Date**: 2026-02-22
**Author**: Game Designer Agent
**v2.0 Changes**: Reptile family restored (4 families). Hybrid breeding & genetic inheritance systems added. 30 species.
**v2.1 Changes**: Genetics-first loop refined, cooldown acceleration formula clarified, pity system changed to per-combo tracking, authoritative price table added (Appendix C/D).

---

## Table of Contents

1. [Core Game Loop](#1-core-game-loop)
2. [Breeding System](#2-breeding-system)
3. [Genetics & Hybrid Breeding](#3-genetics--hybrid-breeding)
4. [Economy & Pricing](#4-economy--pricing)
5. [Progression System](#5-progression-system)
6. [Animal Economy Table](#6-animal-economy-table)
7. [Item Catalog & Economics](#7-item-catalog--economics)

---

## 1. Core Game Loop

### 1.1 Loop Summary

```
[ Breed ] → [ Hatch ] → [ Raise ] → [ Sell / Keep ] → [ Upgrade ] → repeat
     ↑           ↑                          |                |
     │       Genetics                       |                |
     │    (color/size                       |                |
     │     inherited)                       |                |
     └──────────── Gold ←─────────────────┘                |
     └──────────── Items ←─────────────────────────────────┘
```

Every session: **Breed → Discover species → Develop genetic lines → Sell surplus → Buy items/upgrades → Breed rarer animals.**

The genetics layer adds long-term depth: players breed for **lineage quality**, passing down rare color genes and accumulating generational value.

### 1.2 Player Journey

- Individual nickname rule (current runtime): nickname is optional and stored per animal instance ID.
  Renaming one Chicken does not rename any other Chicken.

#### Day 1 — Tutorial & Discovery (~20 min)

5 guaranteed breeds (Section 2.7). Post-tutorial state:

| # | Animal | Grade | Family | How |
|---|--------|-------|--------|-----|
| 1 | Chicken | Common | Poultry | Starter |
| 2 | Wild Cat | Common | Mammal | Tutorial 1 |
| 3 | Lizard | Common | Reptile | Tutorial 2 |
| 4 | Pigeon | Common | Poultry | Tutorial 3 |
| 5 | Golden Chicken | Uncommon | Poultry | Tutorial 4 |
| 6 | Rabbit | Common | Mammal | Tutorial 5 |

All 3 base families unlocked. 6/30 species. ~700G.

#### Day 1-3 — Exploration

- Uncommon species discovery (Duck, Parrot, Jindo Dog, Fox, Sheep, Turtle, Iguana).
- Cross-family breeds: Chicken × Lizard → Duck (Poultry-Reptile bridge).
- Expected bestiary by Day 3: 10-14 species.

#### Week 1-2 — Item-Gated + First Hybrids

- Moonstones unlock 7 Rares. Genetics awareness: color inheritance begins.
- Gen 2 animals appear. 2nd breeding slot at Level 5.
- Expected bestiary: 16-21 species.

#### Week 2-4 — Epic Ambitions & Lineage Building

- Sunstones unlock Epics. Multi-generation chains. Gen 3+ animals.
- Hybrid × Hybrid experiments yield mutations. Expected bestiary: 21-27.

#### Month 1-3 — Legendary Pursuit

- **Item path**: Starstone (10,000G) + recipe = 25-35% Legendary.
- **Genetic path**: Gen 4+ Epic parents = 5-9% Legendary without Starstone.
- Dragon/Phoenix/Kirin chain: ultimate multi-step quest.
- Expected bestiary: 27-30 species. Chasing color variants.

#### Month 3-6 — Endgame & Mastery

- 30 base species done. Goals: color bestiary (180 entries), Shiny Giant Gen 6 Legendaries, farm aesthetics, genetic breeding projects.

---

## 2. Breeding System

### 2.1 Species Roster (30 Species, 4 Families)

**Families**: Poultry, Mammal, Reptile, Mythical (Fantasy + Prehistoric).
**Aquatic only removed.** Dragon/Phoenix/Kirin chain fully intact.

#### Poultry Family (8 species)

| # | Name | Grade | Recipe | Notes |
|---|------|-------|--------|-------|
| 001 | Chicken | ★ Common | **Starter** | Every farm begins here |
| 002 | Pigeon | ★ Common | Chicken × Chicken (12% mutation) | Second Poultry branch |
| 003 | Golden Chicken | ★★ Uncommon | Chicken × Chicken (25%) | First upgrade |
| 004 | Duck | ★★ Uncommon | Chicken × Lizard | Poultry × Reptile cross |
| 005 | Parrot | ★★ Uncommon | Pigeon × Golden Chicken | Colorful |
| 006 | Peacock | ★★★ Rare | Golden Chicken × Duck + Moonstone | Magnificent plumage |
| 007 | Owl | ★★★ Rare | Pigeon × Moonlight Cat + Moonstone | Night bird (20:00-06:00 bonus) |
| 008 | Phoenix | ★★★★★ Legendary | Peacock × Baby Dragon + Starstone | Reborn from fire |

#### Mammal Family (10 species)

| # | Name | Grade | Recipe | Notes |
|---|------|-------|--------|-------|
| 009 | Wild Cat | ★ Common | Chicken × Chicken (15% mutation) | Opens Mammal tree |
| 010 | Rabbit | ★ Common | Chicken × Wild Cat | Cross-family bridge |
| 011 | Jindo Dog | ★★ Uncommon | Wild Cat × Wild Cat | Loyal guardian |
| 012 | Fox | ★★ Uncommon | Jindo Dog × Wild Cat | Cunning trickster |
| 013 | Sheep | ★★ Uncommon | Rabbit × Jindo Dog | Fluffy |
| 014 | Moonlight Cat | ★★★ Rare | Wild Cat × Pigeon + Moonstone | 2× at night (20:00-06:00) |
| 015 | Snow Rabbit | ★★★ Rare | Rabbit × Rabbit + Moonstone | Both parents Happiness 80+ |
| 016 | Wolf | ★★★ Rare | Fox × Jindo Dog + Moonstone | Pack hunter |
| 017 | Tiger | ★★★★ Epic | Wolf × Fox + Sunstone | Apex predator |
| 018 | Nine-Tail Fox | ★★★★★ Legendary | Fox × Moonlight Cat + Starstone | Night bonus |

#### Reptile Family (6 species)

| # | Name | Grade | Recipe | Notes |
|---|------|-------|--------|-------|
| 019 | Lizard | ★ Common | Chicken × Chicken (13% mutation) | Opens Reptile tree |
| 020 | Turtle | ★★ Uncommon | Lizard × Rabbit | Reptile × Mammal cross |
| 021 | Iguana | ★★ Uncommon | Lizard × Lizard | Pure Reptile line |
| 022 | Chameleon | ★★★ Rare | Lizard × Parrot + Moonstone | Reptile × Poultry |
| 023 | Cobra | ★★★ Rare | Iguana × Turtle + Moonstone | Pure Reptile Rare |
| 024 | Baby Dragon | ★★★★ Epic | Lizard × Golden Chicken + Sunstone | Bridge to Mythical |

#### Mythical Family (6 species) — Fantasy + Prehistoric

| # | Name | Grade | Recipe | Notes |
|---|------|-------|--------|-------|
| 025 | Unicorn | ★★★★ Epic | Sheep × Snow Rabbit + Sunstone | Pure and gentle |
| 026 | Spirit | ★★★★ Epic | Moonlight Cat × Snow Rabbit + Sunstone | Ethereal glow |
| 027 | Pegasus | ★★★★ Epic | Unicorn × Owl + Sunstone | Winged wonder |
| 028 | Dragon | ★★★★★ Legendary | Baby Dragon × Phoenix + Starstone | Sky sovereign |
| 029 | T-Rex | ★★★★★ Legendary | Tiger × Baby Dragon + Starstone | Prehistoric fury |
| 030 | Kirin | ★★★★★ Legendary | Unicorn × Dragon + Starstone | Supreme — bestiary 70%+ |

#### Grade Distribution

| Grade | Count | Species |
|-------|-------|---------|
| ★ Common | 5 | Chicken, Pigeon, Wild Cat, Rabbit, Lizard |
| ★★ Uncommon | 8 | Golden Chicken, Duck, Parrot, Jindo Dog, Fox, Sheep, Turtle, Iguana |
| ★★★ Rare | 7 | Peacock, Owl, Moonlight Cat, Snow Rabbit, Wolf, Chameleon, Cobra |
| ★★★★ Epic | 5 | Tiger, Baby Dragon, Unicorn, Spirit, Pegasus |
| ★★★★★ Legendary | 5 | Phoenix, Nine-Tail Fox, Dragon, T-Rex, Kirin |
| **Total** | **30** | **900 unique** (× 6 colors × 5 sizes) |

#### Family Summary

| Family | Com | Unc | Rare | Epic | Leg | Total |
|--------|-----|-----|------|------|-----|-------|
| Poultry | 2 | 3 | 2 | — | 1 | **8** |
| Mammal | 2 | 3 | 3 | 1 | 1 | **10** |
| Reptile | 1 | 2 | 2 | 1 | — | **6** |
| Mythical | — | — | — | 3 | 3 | **6** |

#### Breeding Tree

```
Chicken (★ Poultry, starter)
│
├─ Chicken × Chicken → Golden Chicken (★★, 25%)
│  ├─ Pigeon × G.Chicken → Parrot (★★)
│  │  └─ Lizard × Parrot + Moon → Chameleon (★★★ Reptile)
│  ├─ G.Chicken × Duck + Moon → Peacock (★★★)
│  │  └─ Peacock × Baby Dragon + Star → PHOENIX (★★★★★)
│  └─ Lizard × G.Chicken + Sun → Baby Dragon (★★★★ Mythical)
│     ├─ B.Dragon × Phoenix + Star → DRAGON (★★★★★)
│     │  └─ Unicorn × Dragon + Star → KIRIN (★★★★★)
│     └─ Tiger × B.Dragon + Star → T-REX (★★★★★)
│
├─ Chicken × Chicken → Wild Cat (★ Mammal, 15%)
│  ├─ W.Cat × W.Cat → Jindo Dog (★★)
│  │  ├─ Jindo × W.Cat → Fox (★★)
│  │  │  ├─ Fox × Jindo + Moon → Wolf (★★★)
│  │  │  │  └─ Wolf × Fox + Sun → Tiger (★★★★)
│  │  │  └─ Fox × M.Cat + Star → NINE-TAIL FOX (★★★★★)
│  │  └─ Rabbit × Jindo → Sheep (★★)
│  │     └─ Sheep × S.Rabbit + Sun → Unicorn (★★★★ Mythical)
│  │        ├─ Unicorn × Dragon + Star → KIRIN (★★★★★)
│  │        └─ Unicorn × Owl + Sun → Pegasus (★★★★)
│  └─ W.Cat × Pigeon + Moon → Moonlight Cat (★★★)
│     ├─ M.Cat × S.Rabbit + Sun → Spirit (★★★★ Mythical)
│     └─ Fox × M.Cat + Star → NINE-TAIL FOX (★★★★★)
│
├─ Chicken × Chicken → Lizard (★ Reptile, 13%)
│  ├─ Lizard × Lizard → Iguana (★★)
│  │  └─ Iguana × Turtle + Moon → Cobra (★★★)
│  ├─ Lizard × Rabbit → Turtle (★★)
│  ├─ Lizard × G.Chicken + Sun → Baby Dragon (★★★★)
│  └─ Lizard × Parrot + Moon → Chameleon (★★★)
│
├─ Chicken × Chicken → Pigeon (★ Poultry, 12%)
│  ├─ Pigeon × G.Chicken → Parrot (★★)
│  ├─ Pigeon × M.Cat + Moon → Owl (★★★)
│  └─ W.Cat × Pigeon + Moon → Moonlight Cat (★★★)
│
├─ Chicken × Wild Cat → Rabbit (★ Mammal)
│  ├─ Rabbit × Rabbit + Moon → Snow Rabbit (★★★)
│  ├─ Rabbit × Jindo → Sheep (★★)
│  └─ Lizard × Rabbit → Turtle (★★ Reptile)
│
└─ Chicken × Lizard → Duck (★★ Poultry)
   └─ G.Chicken × Duck + Moon → Peacock (★★★)
```

**4 mutation paths** from Chicken × Chicken. **5 Legendary routes.** All 4 families interconnect via cross-family breeding.

### 2.2 Breeding Time Curve

| Grade | Breed | Hatch | Cooldown | Total Cycle |
|-------|-------|-------|----------|-------------|
| ★ Common | 3 min | 2 min | 15 min | **20 min** |
| ★★ Uncommon | 10 min | 5 min | 30 min | **45 min** |
| ★★★ Rare | 30 min | 15 min | 1h | **1h 45m** |
| ★★★★ Epic | 1h | 30 min | 2h | **3h 30m** |
| ★★★★★ Legendary | 2h | 1h | 4h | **7h** |

**Cycle = HIGHEST-grade parent.** Common × Uncommon → Uncommon timers.

Exception (current runtime): Pure same-species breeding
(`A×A`, non-hybrid IDs only) uses fixed short timers:
- Breed: 10s
- Hatch: 10s

#### Early-Game Acceleration (Cooldown Multiplier)

Applies to **all breeding timers** (Breed + Hatch + Cooldown):

```
adjustedTime = baseTime × cooldownMultiplier(playerLevel)
```

| Player Level | Multiplier | Effect |
|-------------|-----------|--------|
| 1-5 | 0.5× | All timers halved |
| 6-10 | 0.75× | 25% reduction |
| 11+ | 1.0× | Standard (no reduction) |

Lv1 Common cycle: ~10 min total. 6+ breeds/hour during tutorial.
Lv1 Legendary cycle: ~3.5h (vs 7h standard).

### 2.3 Breeding Probability Tables

> **Implementation Policy (current build)**  
> Breeding outcomes are resolved at runtime from `animals.json` recipe fields  
> (`requiredParentAId`, `requiredParentBId`, `requiredItemId`, `mutationProbability`).
> `combinations.json` is not used.

#### Core: Runtime Resolver Rules

- Same-species hard rule: `A×A -> A` only (100% species lock).
- Parent pair match is order-independent (`A×B` = `B×A`).
- Pure-species cross policy: offspring species candidate is only
  `A / B / AB-hybrid` (no third pure-species outcomes).
- If at least one parent is synthetic hybrid (`H_*`), runtime uses **direct components only**
  (no ancestry recursion, no recipe expansion):
  - Parent IDs are always in pool.
  - Direct component singles are added.
  - Pairwise synthetic hybrids are added (`H_<X>_<Y>`).
- Runtime synthetic hybrid ID format: `H_<sortedParentA>_<sortedParentB>`.
- **Zero failure.** Every breed produces an egg.

#### Example: Chicken × Chicken

- Result species is fixed to Chicken (100%).

#### Runtime Note

Table-based fixed probabilities (legacy Table B-F) were removed.
Current behavior is fully driven by runtime resolver rules above.
`animals.json` is used for base species registry/grade metadata.
Synthetic hybrid (`H_*`) visuals are rendered at runtime by composing parent sprites;
dedicated per-hybrid dot asset files are not required.

#### Table G: Non-Recipe Default

| Condition | Outcome |
|-----------|---------|
| Same species | 100% same species only (`A×A -> A`) |
| Cross-species, both pure species | `A / B / AB-hybrid` only |
| Cross-species, at least one hybrid (`H_*`) | Direct-component mix only (parents + component singles + pair hybrids) |
| Cross-species with unknown IDs / empty candidate map | Fallback to 50% parent A, 50% parent B |

#### Probability Modifiers

| Modifier | Effect |
|----------|--------|
| Parent level sum 20+ | +5% to Rare+ outcomes |
| Pity: 5 same-result streak | +15% to Rare+ outcomes |
| Purebred average purity | +12% to Rare+ outcomes |
| Generation bonus | +3% per average generation above 1 |
| Rewarded ad boost | +5% to Rare+ outcomes |

### 2.4 Item Effect

| Item | Unlocks | Cost | Consumed? |
|------|---------|------|-----------|
| Moonstone | ★★★ Rare | 500G | On breed start (refunded if cancelled) |
| Sunstone | ★★★★ Epic | 2,500G | On breed start |
| Starstone | ★★★★★ Legendary | 10,000G | On breed start |

Items unlock access, not guarantee. Starstone = 25-35%, not 100%.

### 2.5 Color Variant System

| Variant | Base % | Price Mult | Visual |
|---------|--------|-----------|--------|
| Normal | 60% | 1.0× | Default palette |
| Spotted | 15% | 1.3× | Spotted overlay |
| Melanistic | 10% | 1.5× | Dark palette |
| Albino | 8% | 2.0× | White/pink |
| Golden | 5% | 3.0× | Gold + sparkle |
| Shiny | 2% | 5.0× | Iridescent + particle |

Non-genetic modifiers: Rainbow Feed (2× Golden/Shiny), night hatch (+5% Melanistic), Reroll Stone.

**Genetic color inheritance**: See Section 3.3.

Bestiary: 30 × 6 = **180 color entries**. Color Master badge per species.

### 2.6 Size Determination

| Size | Base % | Price Mult | Sprite Scale |
|------|--------|-----------|-------------|
| Tiny | 10% | 0.7× | 0.75× |
| Small | 20% | 0.85× | 0.875× |
| Normal | 40% | 1.0× | 1.0× |
| Large | 20% | 1.5× | 1.125× |
| Giant | 10% | 2.5× | 1.25× |

Modifiers: Giant parent (+10% Large/Giant), same-size parents (+15% match), Growth Feed (+1 tier).

Size NOT in bestiary — keeps completion at 180 entries.

### 2.7 Guaranteed Tutorial Sequence

| # | Parents | Result | Time (Lv1) |
|---|---------|--------|-----------|
| 1 | Chicken × Chicken | Wild Cat (★ Mammal) | ~2.5 min |
| 2 | Chicken × Chicken | Lizard (★ Reptile) | ~2.5 min |
| 3 | Chicken × Chicken | Pigeon (★ Poultry) | ~2.5 min |
| 4 | Chicken × Chicken | Golden Chicken (★★) | ~2.5 min |
| 5 | Chicken × Wild Cat | Rabbit (★ Mammal) | ~2.5 min |

~20 min total. 6 species, 3 families, ~700G. All tutorial animals are Gen 1.

---

## 3. Genetics & Hybrid Breeding

### 3.1 Genetic Data Model

Every animal stores:

```swift
struct AnimalGenetics {
    let parentA: AnimalID?       // nil for starter
    let parentB: AnimalID?       // nil for starter/mutation
    let generation: Int          // 0-6 (capped)
    let familyGenes: [Family]    // [primary, secondary] for hybrids
    let colorGene: ColorVariant  // inherited from parents
    let purityScore: Float       // 0.0 - 1.0
    let itemUsed: Item?          // breeding item used
}
```

### 3.2 Generation System

```
offspring.generation = min(6, max(parentA.gen, parentB.gen) + 1)
```

| Gen | Definition | Stat Bonus | Value Bonus | Tag |
|-----|-----------|-----------|-------------|-----|
| 0 | Starter / mutation-born | +0% | +0% | — |
| 1 | Direct children of Gen 0 | +0% | +2% | — |
| 2 | ≥1 Gen 1 parent | +2% | +5% | "Bred" |
| 3 | ≥1 Gen 2 parent | +3% | +8% | "Seasoned" |
| 4 | ≥1 Gen 3 parent | +5% | +12% | "Veteran" |
| 5 | ≥1 Gen 4 parent | +7% | +15% | "Elite" |
| 6 | Cap. Gen 6×Gen 6 = Gen 6 | +10% | +20% | "Apex" |

**Stat Bonus**: applies to initial Happiness, Stamina, Bond at hatch.
**Value Bonus**: multiplier in price formula.

### 3.3 Color Variant Inheritance

Parental colors influence offspring color. This creates long-term "color breeding" projects.

#### Inheritance Rules

1. Start with base probability table (Section 2.5).
2. Apply parental modifier:

| Parent Condition | Modifier |
|-----------------|----------|
| ONE parent non-Normal color X | +15% chance of color X |
| BOTH parents SAME non-Normal X | +30% chance of color X |
| Parents DIFFERENT non-Normal X, Y | +10% to X, +10% to Y |

3. Reduce other colors proportionally so total = 100%.

#### Worked Examples

**Both parents Albino**:
| Color | Base | Inheritance | Final |
|-------|------|-----------|-------|
| Normal | 60% | −18% | 42% |
| Spotted | 15% | −4.5% | 10.5% |
| Melanistic | 10% | −3% | 7% |
| **Albino** | **8%** | **+30%** | **38%** |
| Golden | 5% | −1.5% | 3.5% |
| Shiny | 2% | −0.6% | 1.4% |

**Parent A Golden, Parent B Shiny**:
| Color | Base | Inheritance | Final |
|-------|------|-----------|-------|
| Normal | 60% | −12% | 48% |
| Spotted | 15% | −3% | 12% |
| Melanistic | 10% | −2% | 8% |
| Albino | 8% | −1.6% | 6.4% |
| **Golden** | **5%** | **+10%** | **15%** |
| **Shiny** | **2%** | **+10%** | **12%** |

**One Golden parent, one Normal**:
| Color | Base | Inheritance | Final |
|-------|------|-----------|-------|
| Normal | 60% | −9% | 51% |
| Spotted | 15% | −2.25% | 12.75% |
| Melanistic | 10% | −1.5% | 8.5% |
| Albino | 8% | −1.2% | 6.8% |
| **Golden** | **5%** | **+15%** | **20%** |
| Shiny | 2% | −0.3% | 1.7% |

#### Color Line Strategy

- **Shiny line**: Shiny × Shiny → 32% Shiny offspring. Three gens of selective breeding → consistent Shiny.
- **Golden farm**: Golden × Golden → 35% Golden. 3× price mult makes this economically efficient.
- Players develop "color farms" — keeping pairs specifically for color genes.

### 3.4 Genetic Purity

Purity measures single-family lineage concentration.

#### Calculation

```
Same family parents: purity = avg(parentA.purity, parentB.purity) × 1.0
Diff family parents: purity = avg(parentA.purity, parentB.purity) × 0.7

Starter: 1.0    Mutation-born: 0.9
```

**Examples**:

| Breeding | Offspring Purity |
|----------|-----------------|
| Chicken(1.0) × Chicken(1.0) → G.Chicken | 1.0 (same family) |
| Chicken × Chicken → Wild Cat (mutation) | 0.9 (mutation-born) |
| W.Cat(0.9) × W.Cat(0.9) → Jindo Dog | 0.9 (same family) |
| Chicken(1.0) × W.Cat(0.9) → Rabbit | 0.665 (cross: avg 0.95 × 0.7) |
| Chicken(1.0) × Lizard(0.9) → Duck | 0.665 (cross) |
| Rabbit(0.665) × Jindo(0.9) → Sheep | 0.783 (same family: Mammal) |

#### Purity Effects

| Range | Tag | Effect |
|-------|-----|--------|
| 0.8-1.0 | **Purebred** | Item effectiveness +10% (e.g., Moon Rare% 30→33%) |
| 0.5-0.79 | **Standard** | No modifier |
| 0.3-0.49 | **Hybrid** | +5% base stats, +5% Market Board price |
| < 0.3 | **Deep Hybrid** | +10% base stats, +10% Market Board price, shimmer VFX |

Neither is strictly "better": Purebred = faster progression (item efficiency). Hybrid = better raw value (stats + price). Player chooses strategy.

### 3.5 Hybrid Breeding Rules

**Rule 1**: Any adult can breed with any other adult (except parent, offspring, self).

**Rule 2**: Runtime resolver uses species-ID DNA policy (no random any-family pool).

| Parent Case | Runtime Candidate Pool |
|-------------|------------------------|
| `A×A` | `A` only (100%) |
| Pure × Pure | `A / B / AB-hybrid` only |
| Hybrid involved (`H_*`) | Parents + direct component singles + pairwise synthetic hybrids |

No ancestry-recursive expansion and no unrelated pure-species mutation pool.

**Rule 5**: Generation cap at Gen 6. Gen 6 × Gen 6 → Gen 6 offspring. Bonuses still apply.

### 3.6 Alternate Legendary Path (Generation-Based)

Legendaries WITHOUT Starstones if parents meet requirements.

#### Requirements

Both parents must be: (1) Epic grade (★★★★), (2) Generation 3+, (3) Matching a valid Legendary recipe.

#### Probability (No Starstone)

```
Legendary% = 3% + (avg_parent_gen - 3) × 2%
```

| Avg Parent Gen | No-Starstone % | vs. Starstone (25-35%) |
|---------------|---------------|----------------------|
| Gen 3 | 3% | ~10× worse |
| Gen 4 | 5% | ~6× worse |
| Gen 5 | 7% | ~4× worse |
| Gen 6 | 9% | ~3× worse |

#### Starstone + Generation Stacking

High-gen parents also improve Starstone odds:

```
Legendary% = base_starstone + (avg_parent_gen - 1) × 1%
```

| Avg Gen | Phoenix (base 35%) | Kirin (base 25%) |
|---------|-------------------|-----------------|
| Gen 1 | 35% | 25% |
| Gen 3 | 37% | 27% |
| Gen 6 | 40% | 30% |

#### Two Paths Compared

| | Item Path | Genetic Path |
|-|-----------|-------------|
| Cost/attempt | 15,000G (fee + Starstone) | 1,500G (Epic fee only) |
| Success rate | 25-35% | 5-9% |
| Expected cost | ~45,000G | ~25,000G in fees |
| Time investment | Weeks | Months of lineage building |
| When viable | Any time (buy Starstone) | After building Gen 4+ Epic lines |

Gold path = faster. Genetic path = cheaper but needs patience. Both valid endgame strategies.

### 3.7 Genetics Summary

| System | Stored | Effect | Strategy |
|--------|--------|--------|----------|
| Generation (0-6) | max parent gen + 1 | Stats +0-10%, value +0-20% | Breed high-gen lines |
| Color Inheritance | Parent color genes | +15-30% offspring color match | Selective color breeding |
| Purity (0.0-1.0) | Family ratio | Purebred: +10% items. Hybrid: +10% stats/value | Choose specialization |
| Alt Legendary | Gen + grade check | 3-9% Legendary without Starstone | Long-term investment |

---

## 4. Economy & Pricing

### 4.1 Base Prices

| Grade | Instant Sell | Market Base | Breed Fee |
|-------|-------------|-------------|-----------|
| ★ Common | 60G | 100G | 50G |
| ★★ Uncommon | 300G | 500G | 150G |
| ★★★ Rare | 1,200G | 2,000G | 500G |
| ★★★★ Epic | 5,000G | 8,000G | 1,500G |
| ★★★★★ Legendary | 20,000G | 35,000G | 5,000G |

### 4.2 Full Price Formula

```
Final = Base × Size × Color × Condition × Generation × Hybrid
```

| Factor | Range |
|--------|-------|
| Base | 60-35,000G |
| Size | 0.7-2.5× |
| Color | 1.0-5.0× |
| Condition (Happiness) | 0.7× (<50) to 1.15× (90+) |
| Generation | 1.0-1.2× |
| Hybrid (purity <0.5) | 1.05-1.1× |

**Extreme example**: Shiny Giant Gen 6 Deep-Hybrid Kirin (Happy):
20,000 × 2.5 × 5.0 × 1.15 × 1.20 × 1.10 = **380,100G instant sell**.
Market Board: ~600,000-800,000G.

### 4.3 NPC Market Board

1. Player lists animal (min 50% base price). Duration: 6h/12h/24h.
2. System generates NPC bidders. NPCs bid over time. Highest bid wins minus 5% commission.

**Bidder Count** = Base(grade) + color bonus + size bonus + gen bonus + random(0,1)

| Grade base | Common 1, Uncommon 2, Rare 3, Epic 4, Legendary 5 |
|-----------|-----|
| Color bonus | Normal/Spotted +0, Mel/Albino +1, Golden/Shiny +2 |
| Size bonus | Tiny-Normal +0, Large/Giant +1 |
| Gen bonus | Gen 0-2: +0, Gen 3-4: +1, Gen 5-6: +2 |

**NPC Max Bid** = Market Base × (0.8 + random(0,0.6)) × Demand Mult

| Demand | Mult | Trigger |
|--------|------|---------|
| Hot | 1.3-1.5× | Not sold in 3+ days |
| Normal | 0.9-1.1× | Default |
| Cold | 0.5-0.7× | Same species sold 3+/24h |

### 4.4 Gold Sinks

#### Source vs Sink (Week 2, ~10 animals)

| Sources ~1,350G/day | Sinks ~1,200G/day |
|---------------------|-------------------|
| Instant sell: ~600G | Feed: ~200G |
| Market Board: ~400G | Breed fees: ~300G |
| Quests: ~200G | Items: ~500G |
| Ads: ~150G | Farm saving: ~200G |

**Net: +150G/day.** Tight.

#### Feed & Play Costs (Mandatory)

> **This is the authoritative cost table.** PRD values are superseded.

| Grade | Feed (/interaction) | Play (/interaction) |
|-------|---------------------|---------------------|
| ★ Common | 10G | 5G |
| ★★ Uncommon | 25G | 12G |
| ★★★ Rare | 60G | 30G |
| ★★★★ Epic | 150G | 75G |
| ★★★★★ Legendary | 400G | 200G |

- **Feed**: +15 Happiness, +10 Stamina
- **Play**: +10 Happiness, +10 Bond
- **Unfed**: −10 Happiness/day

Full farm (20 mixed): 500-2,000G/day estimated.

#### Farm Expansion

| Level | Slots | Cost | Cumulative |
|-------|-------|------|-----------|
| 1 | 6 | Free | 0G |
| 2 | 8 | 500G | 500G |
| 3 | 10 | 1,500G | 2,000G |
| 4 | 12 | 3,000G | 5,000G |
| 5 | 14 | 6,000G | 11,000G |
| 6 | 16 | 10,000G | 21,000G |
| 7 | 18 | 18,000G | 39,000G |
| 8 | 20 | 30,000G | 69,000G |

#### Other Sinks

- **Commission**: 5% Market Board (3% at bestiary 50%+)
- **Breeding slots**: 2nd = 3,000G (or Lv5 free), 3rd = 20,000G (or Lv20 free)
- **Cosmetics**: 100-5,000G each
- **Dynamic NPC pricing**: −10% per same-species sell after 3rd/day (floor 50%)
- **Legendary Instant Sell limit**: 1/week per species

### 4.5 Inflation Prevention

| Layer | Mechanism |
|-------|-----------|
| 1 | Mandatory feed: 10-250G/animal/day |
| 2 | Escalating items: Moon 500G → Sun 2,500G → Star 10,000G |
| 3 | Dynamic NPC pricing: oversupply penalty |
| 4 | Legendary sale limit: 1/week |
| 5 | Commission: 5% of Market Board |

Expected Legendary cost: 15,000G/attempt × ~3 attempts = **~50,000G per Legendary**.

---

## 5. Progression System

### 5.1 Player Level

XP curve: `100 × Level^1.4`

| Action | XP |
|--------|---|
| Breed | 30-200 (by grade) |
| Discover species | 100-500 |
| Discover color variant | 50 |
| Gen milestone (3,4,5,6) | 100 |
| Daily quest | 50 |
| Weekly quest | 200 |

| Level | Reward |
|-------|--------|
| 2 | Unlock Market Board |
| 5 | 2nd Breeding Slot (free) |
| 7 | Weekly Quests |
| 10 | Moonstone × 3 |
| 15 | Sunstone × 2 |
| 20 | 3rd Breeding Slot (free) |
| 25 | Starstone × 1 |
| 50 | Golden farm + "Master Breeder" |

### 5.2 Bestiary Milestones

| Milestone | Trigger | Reward |
|-----------|---------|--------|
| First Hatch | 1 egg | 100G |
| New Family (×3) | 1st Mammal/Reptile/Mythical | Moonstone × 1 each |
| Uncommon Complete | All 8 | 500G + Moonstone × 2 |
| Bestiary 25% | 8 species | Cooldown −10% permanent |
| Bestiary 33% | 10 species | Sunstone × 1 |
| Epic Moment | 1st Epic | 3,000G + celebration |
| Bestiary 50% | 15 species | Commission → 3% |
| Rare Complete | All 7 Rares | Sunstone × 2 |
| Bestiary 70% | 21 species | Starstone × 1 + Kirin unlocked |
| 1st Legendary | Any Legendary | 10,000G + fireworks |
| Bestiary 100% | All 30 | 50,000G + "Bestiary Master" + Golden Farm |
| Gen 3 Milestone | 1st Gen 3 | 500G + "Breeder" title |
| Gen 6 Apex | 1st Gen 6 | 5,000G + "Apex Breeder" |
| Color Master (×30) | All 6 colors of 1 species | Base price × 3 gold |
| True Collector | 180/180 colors | Diamond Farm + "Living Legend" |

### 5.3 Quests

**Daily (3/day)**: Feed all, Breed 1-2×, Sell, Hatch, Pet, Play. Bonus: 100G + Moonstone.
**Weekly (3/week)**: Breed 10×, Discover species, Sell 5 via Market, Hatch Gen 3+. Bonus: 500G + Sunstone.

### 5.4 Rewarded Ads (6/day max)

| Placement | Reward |
|-----------|--------|
| Speed Hatch | Skip hatch time |
| Cooldown Skip | Remove cooldown |
| Bonus Gold | 2× sale price |
| Daily Gift Box | 50-200G, Moon frag, or Tonic |
| Lucky Hatch | +5% color upgrade |
| Hint Reveal | Show breeding hint |

Projected: $1.50/user/month.

---

## 6. Animal Economy Table

### 6.1 Full Grade Economy

| Grade | Breed | Hatch | Cool | Fee | IS | MB | Bidders | Range | Feed |
|-------|-------|-------|------|-----|----|----|---------|-------|------|
| ★ | 3m | 2m | 15m | 50 | 60 | 100 | 1-2 | 80-130 | 10 |
| ★★ | 10m | 5m | 30m | 150 | 300 | 500 | 2-3 | 400-650 | 25 |
| ★★★ | 30m | 15m | 1h | 500 | 1.2k | 2k | 3-5 | 1.6-2.6k | 60 |
| ★★★★ | 1h | 30m | 2h | 1.5k | 5k | 8k | 4-7 | 6.4-10.4k | 120 |
| ★★★★★ | 2h | 1h | 4h | 5k | 20k | 35k | 5-11 | 28-45.5k | 250 |

### 6.2 Color × Size Multiplier Matrix

|  | Tiny (0.7×) | Small (0.85×) | Normal (1.0×) | Large (1.5×) | Giant (2.5×) |
|--|------------|--------------|--------------|-------------|-------------|
| Normal (1.0×) | 0.70 | 0.85 | 1.00 | 1.50 | 2.50 |
| Spotted (1.3×) | 0.91 | 1.11 | 1.30 | 1.95 | 3.25 |
| Melanistic (1.5×) | 1.05 | 1.28 | 1.50 | 2.25 | 3.75 |
| Albino (2.0×) | 1.40 | 1.70 | 2.00 | 3.00 | 5.00 |
| Golden (3.0×) | 2.10 | 2.55 | 3.00 | 4.50 | 7.50 |
| Shiny (5.0×) | 3.50 | 4.25 | 5.00 | 7.50 | 12.50 |

With Gen 6 (1.2×) + Deep Hybrid (1.1×): multiply above by 1.32×.

### 6.3 Per-Species Reference (IS, Normal/Normal, Gen 0)

| # | Species | Grade | Family | IS | Shiny Giant IS |
|---|---------|-------|--------|-----|---------------|
| 001-002 | Chicken, Pigeon | ★ | Poultry | 60 | 750 |
| 009-010 | W.Cat, Rabbit | ★ | Mammal | 60 | 750 |
| 019 | Lizard | ★ | Reptile | 60 | 750 |
| 003-005 | G.Chicken, Duck, Parrot | ★★ | Poultry | 300 | 3,750 |
| 011-013 | Jindo, Fox, Sheep | ★★ | Mammal | 300 | 3,750 |
| 020-021 | Turtle, Iguana | ★★ | Reptile | 300 | 3,750 |
| 006-007 | Peacock, Owl | ★★★ | Poultry | 1,200 | 15,000 |
| 014-016 | M.Cat, S.Rabbit, Wolf | ★★★ | Mammal | 1,200 | 15,000 |
| 022-023 | Chameleon, Cobra | ★★★ | Reptile | 1,200 | 15,000 |
| 017 | Tiger | ★★★★ | Mammal | 5,000 | 62,500 |
| 024-027 | B.Dragon, Unicorn, Spirit, Pegasus | ★★★★ | Mythical | 5,000 | 62,500 |
| 008 | Phoenix | ★★★★★ | Poultry | 20,000 | 250,000 |
| 018 | Nine-Tail Fox | ★★★★★ | Mammal | 20,000 | 250,000 |
| 028-030 | Dragon, T-Rex, Kirin | ★★★★★ | Mythical | 20,000 | 250,000 |

**Max possible** (Shiny Giant Gen 6 Deep Hybrid, Happy): ~380,000G IS / ~800,000G MB.

---

## 7. Item Catalog & Economics

### 7.1 Breeding Items

| Item | Price | F2P Source |
|------|-------|-----------|
| Moonstone | 500G | Daily bonus (1/day), bestiary, ad frag (3→1) |
| Sunstone | 2,500G | Weekly bonus (1/wk), bestiary, frag (3→1) |
| Starstone | 10,000G | Bestiary 70%/90%, monthly Day 28 |

### 7.2 Consumables

| Item | Price | Effect |
|------|-------|--------|
| Speed Potion | 200G | Halve breed timer |
| Stamina Tonic | 150G | +50 Stamina |
| Cooldown Skip | 300G | Remove cooldown |
| Premium Feed | 100G | Halve growth stage |
| Rainbow Feed | 1,000G | 2× Golden/Shiny on hatch |
| Reroll Stone | 1,500G | Re-randomize color (5 min) |
| Growth Feed | 800G | Size +1 tier on hatch |
| Lucky Charm | 500G | +5% target species |
| Lineage Tome | 2,000G | View full ancestry tree |

### 7.3 Farm Items

| Item | Price | Effect |
|------|-------|--------|
| Farm Expansion | 500-30,000G | +2 slots |
| Auto-Feeder (7d) | 6× daily feed | Auto-feed all |
| Rename Scroll | 100G | Rename 1 animal |

---

## Appendix A: Devil Review Response Matrix

| Concern | Resolution |
|---------|-----------|
| 7.5h Common breed | 20 min cycle (10 min at Lv1) |
| 75h to Wild Cat | Tutorial guarantees 1st breed |
| 1 Legendary | **5 Legendaries** |
| 2 Rares | **7 Rares** (incl Chameleon, Cobra) |
| Poultry dead-end | **8 Poultry** incl Phoenix |
| Single path | 4 mutations, 5 Legendary routes, cross-family hybrids |
| No gold sinks | 6 sinks + generation/hybrid cost scaling |
| No milestones | Levels, bestiary, gen milestones, quests |
| Color/size undesigned | Full systems + genetic inheritance |
| Auction = instant sell | Market Board + demand + gen bonuses |
| No ad design | 6 rewarded placements |
| No retention | Daily/weekly quests + feed urgency |
| Deterministic recipes | Hybrid mutations, color inheritance, genetic path |
| Breed failure | **Zero failure. Always an egg.** |
| Reptile/Dragon broken | **Reptile RESTORED. Dragon chain intact.** |

## Appendix B: Key Numbers

| Metric | Value |
|--------|-------|
| Base species | 30 |
| Families | 4 (Poultry 8, Mammal 10, Reptile 6, Mythical 6) |
| Bestiary entries (species × colors) | 180 |
| Unique animals (× sizes) | 900 |
| Generation cap | 6 |
| Tutorial breeds | 5 (guaranteed) |
| Tutorial duration | ~20 min |
| Species after tutorial | 6 |
| Time to 1st Rare | Day 2-3 |
| Time to 1st Epic | Week 2-3 |
| Time to 1st Legendary (item) | Month 1-2 |
| Time to 1st Legendary (genetic) | Month 2-4 |
| Starting gold | 500G |
| Daily income (Week 2) | ~1,350G |
| Daily burn (Week 2) | ~1,200G |
| Legendary attempt (item) | ~15,000G |
| Expected gold/Legendary | ~50,000G |
| Alt Legendary % (Gen 6) | 9% |
| Max farm slots | 20 |
| Farm total cost | 69,000G |
| Breeding slots | 3 |
| Ads/day | 6 |
| Max animal IS | ~380,000G |
| Max animal MB | ~800,000G |

---

## Appendix C: Authoritative Price Table (v2.0 Final)

> **This GDD is the single source of truth.** PRD values are superseded where they conflict.

### Base Prices

| Grade | Market Base | Instant Sell | Breed Fee |
|-------|-------------|-------------|-----------|
| ★ Common | 100G | 60G | 50G |
| ★★ Uncommon | 500G | 300G | 150G |
| ★★★ Rare | 2,000G | 1,200G | 500G |
| ★★★★ Epic | 8,000G | 5,000G | 1,500G |
| ★★★★★ Legendary | 35,000G | 20,000G | 5,000G |

### Size Multipliers

| Size | Price Mult | Sprite Scale |
|------|-----------|-------------|
| Tiny | 0.7× | 0.75× |
| Small | 0.85× | 0.875× |
| Normal | 1.0× | 1.0× |
| Large | 1.5× | 1.125× |
| Giant | 2.5× | 1.25× |

### Known PRD Discrepancies (Resolved)

| Field | PRD Value | GDD Value (Authoritative) |
|-------|-----------|---------------------------|
| Legendary market price | 50,000G | **35,000G** |
| Size Tiny multiplier | 1.0× | **0.7×** |
| Size Giant multiplier | 12.0× | **2.5×** |

---

## Appendix D: Pity System Specification

### Per-Combo Tracking

Pity counters are tracked **per parent combination**, not globally.

```
Key = sorted(parentA.speciesId, parentB.speciesId) + itemId
```

| Metric | Value |
|--------|-------|
| Threshold | 5 consecutive same-result breeds |
| Bonus | +15% to highest-grade outcome |
| Reset | When a different species is produced for that combo |
| Scope | Independent per combo (breeding Chicken×Cat doesn't affect Chicken×Chicken pity) |

### Rationale

Global pity counter allowed players to manipulate the system by switching combos to reset the counter. Per-combo tracking ensures the safety net works as intended: repeated same-result breeds on a specific pair gradually improve odds.
