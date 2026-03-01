# Ranch Legends — Item Catalog

## 1. Overview

Items are consumable catalysts used during breeding to unlock Rare+ outcomes, produce color variants, influence size, or provide utility benefits. Items are placed in the **Item Slot** of the Breeding Lab before starting a breed.

**Key Rules:**
- One item per breeding session (consumed on use)
- Without an item, only Common/Uncommon hybrids are possible; Rare/Epic/Legendary outcomes are **locked**
- Recipe entries with `requiredItemId` require an exact item ID match at runtime
- Rare+ non-item recipes are item-gated at runtime
- Items are acquired from: Shop (gold/gems), collection milestones, daily rewards, rewarded ads

---

## 2. Element Stones (9)

Unlock Rare+ outcomes matching the stone's element type.

| ID | Name | Element | Shop Price | Gem Price | Ad Drop |
|----|------|---------|-----------|-----------|---------|
| ES01 | Flame Stone | Fire | 800G | 3💎 | Yes |
| ES02 | Frost Crystal | Ice | 800G | 3💎 | Yes |
| ES03 | Thunder Orb | Electric | 800G | 3💎 | Yes |
| ES04 | Nature Seed | Nature | 800G | 3💎 | Yes |
| ES05 | Shadow Gem | Dark | 1,000G | 4💎 | Yes |
| ES06 | Light Prism | Light | 1,000G | 4💎 | Yes |
| ES07 | Earth Core | Earth | 800G | 3💎 | Yes |
| ES08 | Sky Feather | Wind/Sky | 800G | 3💎 | Yes |
| ES09 | Spirit Essence | Spirit | 1,200G | 5💎 | No |

---

## 3. Fantasy Mythical Catalysts (8)

Unlock specific Fantasy Mythical breeding outcomes (Epic/Legendary tier).

| ID | Name | Unlocks | Typical Breeding Pair | Shop Price | Gem Price |
|----|------|---------|----------------------|-----------|-----------|
| FC01 | Dragon Scale | Dragon-type | Lizard × Eagle | 5,000G | 15💎 |
| FC02 | Phoenix Feather | Phoenix-type | Flamingo × Crow | 5,000G | 15💎 |
| FC03 | Unicorn Horn | Unicorn-type | Horse × Sheep | 5,000G | 15💎 |
| FC04 | Griffin Talon | Griffin-type | Eagle × Bear | 5,000G | 15💎 |
| FC05 | Pegasus Plume | Pegasus-type | Horse × Eagle | 5,000G | 15💎 |
| FC06 | Cerberus Fang | Cerberus-type | Wolf × Dog | 5,000G | 15💎 |
| FC07 | Kirin Scale | Kirin-type | Deer × Horse | 5,000G | 15💎 |
| FC08 | Hydra Venom | Hydra-type | Lizard × Turtle | 5,000G | 15💎 |

---

## 4. Prehistoric Catalysts (3)

Unlock Prehistoric "lost species" — among the hardest-to-obtain animals in the game.

| ID | Name | Effect | Shop Price | Gem Price |
|----|------|--------|-----------|-----------|
| PC01 | Fossil Shard | Unlocks large prehistoric (T-Rex, Mammoth, Brachiosaurus, Triceratops) | 8,000G | 25💎 |
| PC02 | Ancient Amber | Unlocks medium prehistoric (Velociraptor, Saber-tooth, Pterodactyl) | 6,000G | 20💎 |
| PC03 | Primordial Egg | Universal — small chance for ANY prehistoric outcome | 12,000G | 35💎 |

### Prehistoric Unlock Rules

Each requires a **specific parent type** + correct catalyst:

| Prehistoric | Required Parent (one of pair) | Item | Grade | Prob |
|-------------|------------------------------|------|-------|------|
| T-Rex Hatchling | Any Poultry (Bird→Dino link) | Fossil Shard | Epic | 3% |
| Triceratops Calf | Turtle (shield) | Fossil Shard | Epic | 3% |
| Mammoth Calf | Bear or Horse | Fossil Shard | Epic | 3% |
| Brachiosaurus Baby | Horse or Deer (tall) | Fossil Shard | Epic | 2% |
| Velociraptor Kit | Any Reptile | Ancient Amber | Epic | 4% |
| Saber-tooth Cub | Cat or Fox | Ancient Amber | Epic | 4% |
| Pterodactyl Chick | Eagle or Parrot (sky) | Ancient Amber | Epic | 3% |
| Megalodon Pup | Wolf or Bear (apex) | Primordial Egg | Epic | 2% |

**Primordial Egg** adds flat 1% for ANY prehistoric regardless of parent types, stacking with parent-type match.

---

## 5. Color Variant Items (6)

| ID | Name | Target | Base → With Item | Shop Price | Gem Price |
|----|------|--------|------------------|-----------|-----------|
| CV01 | Spotted Dye | Spotted | 5% → 35% | 500G | 2💎 |
| CV02 | Midnight Ink | Melanistic | 1% → 15% | 2,000G | 8💎 |
| CV03 | Albino Essence | Albino | 0.3% → 10% | 5,000G | 15💎 |
| CV04 | Gilded Dust | Golden | 0.2% → 8% | 8,000G | 20💎 |
| CV05 | Prismatic Shard | Shiny | 0.1% → 5% | 15,000G | 40💎 |
| CV06 | Rainbow Essence | Any rare variant | All chances ×5 | 3,000G | 10💎 |

**Note:** Variant items occupy the item slot. Cannot combine with catalysts in v1.0.
**Variant Inheritance:** Using variant item on parents with variant genes stacks probabilities (additive, cap 50%).

---

## 6. Size Items (4)

| ID | Name | Effect | Shop Price | Gem Price |
|----|------|--------|-----------|-----------|
| SI01 | Tiny Mushroom | 60% Tiny | 300G | 1💎 |
| SI02 | Growth Serum | 60% Large | 1,500G | 5💎 |
| SI03 | Giant's Nectar | 30% Giant | 5,000G | 15💎 |
| SI04 | Size Stabilizer | 100% Medium | 500G | 2💎 |

---

## 7. Utility Items (13)

Used from inventory (NOT in breeding item slot).

| ID | Name | Effect | Shop Price | Gem Price |
|----|------|--------|-----------|-----------|
| UT01 | Breeding Accelerator | -50% breeding time | 500G | 2💎 |
| UT02 | Stamina Potion | +50 Stamina | 300G | 1💎 |
| UT03 | Full Stamina Elixir | +100 Stamina | 800G | 3💎 |
| UT04 | Cooldown Skip | Skip cooldown | 1,000G | 4💎 |
| UT05 | Luck Charm | +3% Rare+ | 1,500G | 5💎 |
| UT06 | Super Luck Charm | +8% Rare+ | 5,000G | 15💎 |
| UT07 | Growth Hormone | Advance 1 stage | 2,000G | 8💎 |
| UT08 | Instant Hatch | Hatch immediately | 1,000G | 4💎 |
| UT09 | Basic Feed | Happy +5, Stam +10 | 50G | — |
| UT10 | Premium Feed | Happy +15, Stam +25 | 200G | 1💎 |
| UT11 | Grade Feed | +3% grade breed chance | 500G | 2💎 |
| UT12 | Bond Treat | Bond +20 | 300G | 1💎 |
| UT13 | Farm Expansion Deed | +1 slot (max 20) | 2,000G+ | 8💎 |

---

## 8. Premium Items (5)

| ID | Name | Effect | Gem Price |
|----|------|--------|-----------|
| PR01 | Universal Stone | Any Element Stone | 20💎 |
| PR02 | Mythical Wildcard | Any Fantasy Catalyst | 30💎 |
| PR03 | Prehistoric Wildcard | Any Prehistoric Catalyst | 35💎 |
| PR04 | Stardust | +5% ALL outcomes | 25💎 |
| PR05 | Double Egg Charm | 2 eggs per breed | 50💎 |

---

## 9. Acquisition Methods

### Gem Packs (IAP)
💎10→$0.99 | 💎55→$4.99 | 💎120→$9.99 | 💎650→$49.99

### Rewarded Ad (1/day)
50% Utility | 35% Element Stone | 10% Variant Item | 5% Size Item

### Collection Milestones

| Milestone | Reward |
|-----------|--------|
| 5% | 3× Flame Stone + 3× Frost Crystal |
| 10% | 1× Universal Stone |
| 20% | 1× Mythical Wildcard |
| 25% | 3× Albino Essence |
| 35% | 1× Double Egg Charm |
| 50% | 1× each Fantasy Catalyst |
| 65% | 1× each Prehistoric Catalyst |
| 75% | 3× Prismatic Shard |
| 100% | Unlimited Universal Stone (permanent) |

### Daily Login (7-day cycle)
Day 1: 200G | Day 2: 2× Feed | Day 3: Element Stone | Day 4: 500G | Day 5: Potion+Accel | Day 6: Spotted Dye | Day 7: Luck Charm + 2💎
