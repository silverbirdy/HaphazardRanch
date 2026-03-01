# Ranch Legends — Animal Species & Breeding System

> Runtime source of truth is `ios/RanchLegends/Resources/Data/animals.json`.
> Any species not present there is treated as unregistered and excluded from runtime assets.

## 1. Base Animal Types (45 Species)

All animals are reachable from the starter animal (Chicken) through breeding chains. Base animals are the foundational species; hybrids are discovered by combining them.

### 1.1 Birds (8)

| ID | Name | Type Tags | Grade | Base Price | Unlock Method |
|----|------|-----------|-------|-----------|---------------|
| B01 | Chicken | Bird, Farm | Common | 100G | **STARTER** (given at game start) |
| B02 | Duck | Bird, Water | Common | 100G | Chicken × Chicken (15% mutation) |
| B03 | Owl | Bird, Water | Common | 100G | Chicken × Duck (12% mutation) |
| B04 | Eagle | Bird, Sky | Common | 100G | Owl × Duck (10% mutation) |
| B05 | Parrot | Bird, Nature | Common | 100G | Chicken × Eagle (10% mutation) |
| B06 | Penguin | Bird, Ice | Common | 100G | Duck × Duck (8% mutation) |
| B07 | Flamingo | Bird, Fire | Common | 100G | Duck × Parrot (8% mutation) |
| B08 | Crow | Bird, Shadow | Common | 100G | Owl × Owl (10% mutation) |

### 1.2 Mammals (10)

| ID | Name | Type Tags | Grade | Base Price | Unlock Method |
|----|------|-----------|-------|-----------|---------------|
| B09 | Cat | Mammal, Shadow | Common | 100G | Chicken × Chicken (5% mutation) |
| B10 | Dog | Mammal, Light | Common | 100G | Cat × Chicken (10% mutation) |
| B11 | Rabbit | Mammal, Nature | Common | 100G | Chicken × Cat (10% mutation) |
| B12 | Horse | Mammal, Sky | Common | 100G | Dog × Dog (8% mutation) |
| B13 | Fox | Mammal, Fire | Common | 100G | Cat × Dog (10% mutation) |
| B14 | Deer | Mammal, Nature | Common | 100G | Rabbit × Horse (8% mutation) |
| B15 | Bear | Mammal, Earth | Common | 100G | Dog × Horse (8% mutation) |
| B16 | Wolf | Mammal, Shadow | Common | 100G | Dog × Fox (10% mutation) |
| B17 | Sheep | Mammal, Light | Common | 100G | Rabbit × Rabbit (8% mutation) |
| B18 | Pig | Mammal, Earth | Common | 100G | Chicken × Dog (5% mutation) |

### 1.3 Reptiles (6)

| ID | Name | Type Tags | Grade | Base Price | Unlock Method |
|----|------|-----------|-------|-----------|---------------|
| B19 | Lizard | Reptile, Fire | Common | 100G | Chicken × Chicken (3% mutation) |
| B20 | Turtle | Reptile, Earth | Common | 100G | Lizard × Rabbit (10% mutation) |
| B21 | Snake | Reptile, Shadow | Common | 100G | Lizard × Cat (10% mutation) |
| B22 | Chameleon | Reptile, Nature | Common | 100G | Lizard × Parrot (8% mutation) |
| B23 | Gecko | Reptile, Sky | Common | 100G | Lizard × Lizard (10% mutation) |
| B24 | Crocodile | Reptile, Water | Common | 100G | Turtle × Snake (8% mutation) |

### 1.4 Aquatic (6)

| ID | Name | Type Tags | Grade | Base Price | Unlock Method |
|----|------|-----------|-------|-----------|---------------|
| B25 | Goldfish | Aquatic, Light | Common | 100G | Chicken × Chicken (3% mutation) |
| B26 | Seahorse | Aquatic, Nature | Common | 100G | Goldfish × Lizard (10% mutation) |
| B27 | Octopus | Aquatic, Shadow | Common | 100G | Goldfish × Goldfish (8% mutation) |
| B28 | Dolphin | Aquatic, Light | Common | 100G | Goldfish × Dog (8% mutation) |
| B29 | Whale | Aquatic, Ice | Common | 100G | Dolphin × Penguin (8% mutation) |
| B30 | Jellyfish | Aquatic, Electric | Common | 100G | Goldfish × Octopus (10% mutation) |

### 1.5 Insects (5)

| ID | Name | Type Tags | Grade | Base Price | Unlock Method |
|----|------|-----------|-------|-----------|---------------|
| B31 | Butterfly | Insect, Light | Common | 100G | Chicken × Rabbit (3% mutation) |
| B32 | Bee | Insect, Nature | Common | 100G | Butterfly × Parrot (10% mutation) |
| B33 | Firefly | Insect, Fire | Common | 100G | Butterfly × Owl (10% mutation) |
| B34 | Beetle | Insect, Earth | Common | 100G | Butterfly × Turtle (10% mutation) |
| B35 | Dragonfly | Insect, Sky | Common | 100G | Butterfly × Eagle (8% mutation) |

### 1.6 Mythical (10)

Mythical base animals are Uncommon grade and cannot be found as mutations — they are always the hybrid result of specific breeding combos requiring items.

| ID | Name | Type Tags | Grade | Base Price | Required Breeding |
|----|------|-----------|-------|-----------|-------------------|
| B36 | Dragon Whelp | Mythical, Fire | Uncommon | 500G | Lizard × Eagle + Dragon Scale |
| B37 | Phoenix Chick | Mythical, Fire | Uncommon | 500G | Flamingo × Firefly + Phoenix Feather |
| B38 | Unicorn Foal | Mythical, Light | Uncommon | 500G | Horse × Sheep + Unicorn Horn |
| B39 | Griffin Cub | Mythical, Sky | Uncommon | 500G | Eagle × Bear + Griffin Talon |
| B40 | Pegasus Foal | Mythical, Sky | Uncommon | 500G | Horse × Eagle + Pegasus Plume |
| B41 | Kitsune Kit | Mythical, Shadow | Uncommon | 500G | Fox × Cat + Kitsune Bead |
| B42 | Kraken Spawn | Mythical, Water | Uncommon | 500G | Octopus × Whale + Kraken Ink |
| B43 | Fairy Wisp | Mythical, Light | Uncommon | 500G | Butterfly × Goldfish + Fairy Dust |
| B44 | Golem Core | Mythical, Earth | Uncommon | 500G | Turtle × Bear + Golem Heart |
| B45 | Chimera Pup | Mythical, Shadow | Uncommon | 500G | Wolf × Snake + Chimera Blood |

---

## 2. Breeding System Rules Engine

### 2.1 Core Breeding Formula

`Animal A × Animal B [+ Item] → Runtime DNA-like direct-component resolver`

Runtime source:
- Species registry from `animals.json` (ID, grade, metadata)
- Synthetic hybrid ID format: `H_<sortedParentA>_<sortedParentB>`
- Synthetic hybrid visuals (`H_*`) are runtime-composited from parent dot sprites (no fixed hybrid sprite files required)

`combinations.json` is not used.

### 2.2 Runtime Probability Rules

- Same-species rule: if `A == B`, offspring species is always `A` (100%).
- Pure-species cross policy:
  `A+B -> A / B / AB-hybrid` only.
- Hybrid-involved cross policy (`H_*` parent included):
  - Parent IDs always included
  - Direct component singles included
  - Pairwise synthetic hybrids included
  - No ancestry recursion, no unrelated species expansion

### 2.3 Same-Species Breeding

When A = B (e.g., Chicken × Chicken), offspring species is fixed to that same species only.

### 2.4 Probability Modifiers

| Modifier | Effect |
|----------|--------|
| Happiness ≥90 (both parents) | +5% to all Rare+ slots |
| Bond ≥80 (both parents) | +5% to all Rare+ slots |
| Level sum ≥30 | +3% to all Rare+ slots |
| Pity system (5+ same results) | +15% to highest-grade available slot |
| Rewarded ad boost | +5% to all Rare+ slots (stacks) |
| Purebred average purity | +10% to all Rare+ slots |
| Generation bonus | +2% per average generation above 1 |

---

## 3. Same-Species Runtime Policy

- Same-species breeding is fixed: `A×A -> A` (100% species lock).
- No extra species pool is added for same-species pairs in runtime.
- Variant progression from same-species breeding comes from non-species systems:
  color variant roll, size roll, generation, purity, and inherited grade logic.

---

## 4. Cross-Breed Outcome Catalog

This section catalogs all unique hybrid outcomes from cross-breeding. Organized by parent category pairing.

**Grade Distribution Target (across all 1000 outcomes):**
- Common: 40% (~400) — base animals + common hybrids
- Uncommon: 30% (~300) — uncommon hybrids
- Rare: 20% (~200) — requires items
- Epic: 8% (~80) — requires specific items + advanced combos
- Legendary: 2% (~20) — requires mythical catalysts + specific chains

---

### 4.1 Bird × Bird Hybrids (28 pairs)

| ID | Parents | Hybrid Name | Grade | Item for Rare+ | Base Price | Description |
|----|---------|-------------|-------|----------------|-----------|-------------|
| BB01 | Chicken × Duck | Quackhen | U | — | 500G | Clucks AND quacks. Confused but lovable. |
| BB02 | Chicken × Owl | Nightchick | U | — | 500G | A chicken that refuses to sleep at night. |
| BB03 | Chicken × Eagle | Hawkhen | U | — | 500G | Farm bird with the fierce gaze of a raptor. |
| BB04 | Chicken × Parrot | Peckadoo | U | — | 500G | Repeats "bawk" endlessly in different tones. |
| BB05 | Chicken × Penguin | Tuxbird | U | — | 500G | Dapper chicken in a natural tuxedo pattern. |
| BB06 | Chicken × Flamingo | Pinkhen | U | — | 500G | Pastel pink chicken that stands on one leg. |
| BB07 | Chicken × Crow | Darkfeather | U | — | 500G | Jet-black chicken with an ominous aura. |
| BB08 | Duck × Owl | Hootbill | U | — | 500G | Wide-eyed duck that hoots at the moon. |
| BB09 | Duck × Eagle | Talonduck | U | — | 500G | Duck with surprisingly sharp talons. |
| BB10 | Duck × Parrot | Chatterbill | U | — | 500G | Never stops talking. Quacks in full sentences. |
| BB11 | Duck × Penguin | Divebill | U | — | 500G | Expert diver that waddles on land. |
| BB12 | Duck × Flamingo | Rosebill | U | — | 500G | Pink-tinged duck with elegant long neck. |
| BB13 | Duck × Crow | Inkbill | U | — | 500G | Black duck whose feathers leave ink marks. |
| BB14 | Owl × Eagle | Skyhoots | U | — | 500G | Hunts by day AND night. No rest for prey. |
| BB15 | Owl × Parrot | Wisechatter | U | — | 500G | Speaks wisdom, but only between midnight and dawn. |
| BB16 | Owl × Penguin | Snowhoots | U | — | 500G | Arctic owl-penguin that glides on ice. |
| BB17 | Owl × Flamingo | Duskwing | U | — | 500G | Pink-tinged feathers that glow at twilight. |
| BB18 | Owl × Crow | Nightwing | U | Shadow Gem | 500G | Shadow bird visible only as a silhouette. |
| BB19 | Eagle × Parrot | Tropiclaw | U | — | 500G | Tropical raptor with rainbow-tipped wings. |
| BB20 | Eagle × Penguin | Frostclaw | U | Frost Crystal | 500G | Ice-armored eagle of the frozen peaks. |
| BB21 | Eagle × Flamingo | Sunwing | U | Flame Stone | 500G | Golden-red bird that soars toward the sun. |
| BB22 | Eagle × Crow | Stormclaw | U | Thunder Orb | 500G | Dark eagle that rides thunderclouds. |
| BB23 | Parrot × Penguin | Chatflipper | U | — | 500G | Talks underwater. Nobody knows how. |
| BB24 | Parrot × Flamingo | Neon Plume | U | — | 500G | Feathers cycle through neon colors. |
| BB25 | Parrot × Crow | Mimicshade | U | Shadow Gem | 500G | Copies voices from the darkness. |
| BB26 | Penguin × Flamingo | Twilight Waddle | U | — | 500G | Half pink, half black. Identity crisis incarnate. |
| BB27 | Penguin × Crow | Frost Shade | U | Frost Crystal | 500G | Shadow that glides across frozen lakes. |
| BB28 | Flamingo × Crow | Dusk Plume | U | — | 500G | Sunset-colored bird that only appears at dusk. |

**Bird × Bird Rare Outcomes** (require items):

| ID | Parents | Name | Grade | Required Item | Prob | Price | Description |
|----|---------|------|-------|--------------|------|-------|-------------|
| BBR01 | Owl × Crow | Shadow Owl | Rare | Shadow Gem | 15% | 2,000G | Invisible owl made of living darkness. |
| BBR02 | Eagle × Crow | Thunderhawk | Rare | Thunder Orb | 12% | 2,000G | Black eagle wreathed in lightning. |
| BBR03 | Eagle × Flamingo | Solar Eagle | Rare | Flame Stone | 12% | 2,000G | Fire-feathered eagle reborn from sunlight. |
| BBR04 | Penguin × Crow | Abyssal Penguin | Rare | Shadow Gem | 10% | 2,000G | Dwells in the deepest, darkest waters. |
| BBR05 | Eagle × Penguin | Glacier Hawk | Rare | Frost Crystal | 12% | 2,000G | Ice talons that freeze prey on contact. |
| BBR06 | Owl × Flamingo | Ember Owl | Rare | Flame Stone | 10% | 2,000G | Its eyes are tiny campfires. Cozy but unsettling. |
| BBR07 | Parrot × Crow | Trickster Bird | Rare | Shadow Gem | 10% | 2,000G | Mimics any sound to lure prey and confuse predators. |
| BBR08 | Chicken × Eagle | Cockatrice | Rare | Dragon Scale | 8% | 2,000G | Half-chicken, half-dragon. Gaze can petrify. |

---

### 4.2 Bird × Mammal Hybrids (80 pairs)

| ID | Parents | Hybrid Name | Grade | Price | Description |
|----|---------|-------------|-------|-------|-------------|
| BM01 | Chicken × Cat | Purrhatch | U | 500G | Clucks while purring. Chases its own tail feathers. |
| BM02 | Chicken × Dog | Barkhen | U | 500G | Loyal chicken that fetches eggs. |
| BM03 | Chicken × Rabbit | Hopchick | U | 500G | Bouncy bird that hops instead of walking. |
| BM04 | Chicken × Horse | Trothen | U | 500G | Gallops around the farm at surprising speed. |
| BM05 | Chicken × Fox | Slyhen | U | 500G | Sneaky chicken that hoards shiny objects. |
| BM06 | Chicken × Deer | Fawnhen | U | 500G | Gentle bird with tiny antler-like crests. |
| BM07 | Chicken × Bear | Grizzhen | U | 500G | Stocky, fierce-looking chicken. All bark, no bite. |
| BM08 | Chicken × Wolf | Howlhen | U | 500G | Crows at the moon instead of at dawn. |
| BM09 | Chicken × Sheep | Woolhen | U | 500G | Fluffy feathered bird, impossibly soft. |
| BM10 | Chicken × Pig | Oinkhen | U | 500G | Rolls in mud, then preens. Repeat. |
| BM11 | Duck × Cat | Whiskerquack | U | 500G | Has whiskers AND a bill. Adorably confused. |
| BM12 | Duck × Dog | Paddlepaw | U | 500G | Webbed paws make it the fastest swimmer. |
| BM13 | Duck × Rabbit | Diphop | U | 500G | Dives into water, hops on land. Master of both. |
| BM14 | Duck × Horse | Galloquack | U | 500G | Majestic bird that gallops across ponds. |
| BM15 | Duck × Fox | Slyquack | U | 500G | Sneaks into ponds to steal fish. Very crafty. |
| BM16 | Duck × Deer | Pondstag | U | 500G | Antlered waterfowl of serene forest lakes. |
| BM17 | Duck × Bear | Grizzquack | U | 500G | Catches fish with its bill AND its claws. |
| BM18 | Duck × Wolf | Howlquack | U | 500G | Leads duck-wolf packs across frozen rivers. |
| BM19 | Duck × Sheep | Woolquack | U | 500G | Waterproof wool makes it unsinkable. |
| BM20 | Duck × Pig | Mudquack | U | 500G | Happiest in the muddiest puddles. |
| BM21 | Owl × Cat | Hootwhisker | U | 500G | Silent stalker with night vision squared. |
| BM22 | Owl × Dog | Barkhoots | U | 500G | Guard-owl that barks at intruders. Very confusing. |
| BM23 | Owl × Rabbit | Moonhop | U | 500G | Hops silently under moonlight. |
| BM24 | Owl × Horse | Nightsteed | U | 500G | Dark horse with owl-like silent gallop. |
| BM25 | Owl × Fox | Shadowtail | U | 500G | Nine senses for hunting in pitch darkness. |
| BM26 | Owl × Deer | Nightstag | U | 500G | Ghost-like deer with enormous glowing eyes. |
| BM27 | Owl × Bear | Grizzhoots | U | 500G | Bear-sized owl. Terrifying and cuddly. |
| BM28 | Owl × Wolf | Nighthowl | U | 500G | Howls and hoots simultaneously. Eerie harmony. |
| BM29 | Owl × Sheep | Dreamwool | U | 500G | Its wool induces peaceful sleep in nearby animals. |
| BM30 | Owl × Pig | Moonsnout | U | 500G | Snuffles for truffles only under a full moon. |
| BM31 | Eagle × Cat | Skywhisker | U | 500G | Cat with tiny wings. Cannot fly but tries heroically. |
| BM32 | Eagle × Dog | Skypaw | U | 500G | Fetches things from the sky. Very good boy. |
| BM33 | Eagle × Rabbit | Swoophop | U | 500G | Leaps so high it's basically flying. |
| BM34 | Eagle × Horse | Hippogriff | U | 500G | Half-eagle, half-horse. Proud and untameable. |
| BM35 | Eagle × Fox | Skyfox | U | 500G | Cunning aerial predator with a bushy tail. |
| BM36 | Eagle × Deer | Skystag | U | 500G | Majestic antlered flyer of mountain peaks. |
| BM37 | Eagle × Bear | Thunderpaw | U | 500G | Massive eagle-bear. Apex of apex predators. |
| BM38 | Eagle × Wolf | Stormfang | U | 500G | Hunts in sky-wolf packs during storms. |
| BM39 | Eagle × Sheep | Cloudwool | U | 500G | Flies among clouds, collecting moisture in its fleece. |
| BM40 | Eagle × Pig | Skysnout | U | 500G | When pigs fly—literally. Still prefers mud. |
| BM41 | Parrot × Cat | Chatpurr | U | 500G | Purrs while repeating everything you say. |
| BM42 | Parrot × Dog | Chatbark | U | 500G | Barks your commands back at you. Helpful? Maybe. |
| BM43 | Parrot × Rabbit | Mimichop | U | 500G | Hops while chattering non-stop. |
| BM44 | Parrot × Horse | Tropisteed | U | 500G | Jungle horse with vibrant feathered mane. |
| BM45 | Parrot × Fox | Trickster | U | 500G | Uses voice mimicry to prank other animals. |
| BM46 | Parrot × Deer | Junglestag | U | 500G | Tropical deer with feathered antlers. |
| BM47 | Parrot × Bear | Jungleclaw | U | 500G | Rainbow-furred bear of the deep jungle. |
| BM48 | Parrot × Wolf | Jungleprowl | U | 500G | Tropical wolf that howls in musical tones. |
| BM49 | Parrot × Sheep | Rainbowwool | U | 500G | Wool naturally grows in rainbow stripes. |
| BM50 | Parrot × Pig | Chatsnout | U | 500G | Oinks in perfect pitch. Surprisingly musical. |
| BM51 | Penguin × Cat | Frostpurr | U | 500G | Waddles AND purrs. Maximum cuteness achieved. |
| BM52 | Penguin × Dog | Frostpaw | U | 500G | Slides on ice to fetch snowballs. |
| BM53 | Penguin × Rabbit | Snowhop | U | 500G | Bounces across snowfields like a ping-pong ball. |
| BM54 | Penguin × Horse | Frostmane | U | 500G | Ice crystals form in its flowing mane. |
| BM55 | Penguin × Fox | Chilltail | U | 500G | Arctic fox with penguin's love of diving. |
| BM56 | Penguin × Deer | Froststag | U | 500G | Ice-antlered deer of the tundra. |
| BM57 | Penguin × Bear | Polarclaw | U | 500G | White-furred bear-bird of the Arctic. |
| BM58 | Penguin × Wolf | Icefang | U | 500G | Wolf pack adapted to Antarctic winters. |
| BM59 | Penguin × Sheep | Icewool | U | 500G | Wool is actually compressed snow crystals. |
| BM60 | Penguin × Pig | Frostsnout | U | 500G | Makes snow angels in any weather. |
| BM61 | Flamingo × Cat | Rosepurr | U | 500G | Pink cat that strikes elegant poses. |
| BM62 | Flamingo × Dog | Rosepaw | U | 500G | Prances instead of walking. Fabulous. |
| BM63 | Flamingo × Rabbit | Pinkhop | U | 500G | Bright pink bunny that bounces gracefully. |
| BM64 | Flamingo × Horse | Flamesteed | U | 500G | Fiery mane, stands on one leg while sleeping. |
| BM65 | Flamingo × Fox | Blazetail | U | 500G | Sunset-orange fox with flamingo grace. |
| BM66 | Flamingo × Deer | Sunstag | U | 500G | Antlers glow warmly like a sunset. |
| BM67 | Flamingo × Bear | Emberclaw | U | 500G | Pink-furred bear. Surprisingly intimidating. |
| BM68 | Flamingo × Wolf | Blazefang | U | 500G | Orange-red wolf that hunts at sunset. |
| BM69 | Flamingo × Sheep | Sunwool | U | 500G | Fleece radiates warmth like a tiny sun. |
| BM70 | Flamingo × Pig | Pinksnout | U | 500G | Extra pink pig. Lives for aesthetics. |
| BM71 | Crow × Cat | Shadowpurr | U | 500G | Black cat with dark wing-like markings. |
| BM72 | Crow × Dog | Darkpaw | U | 500G | Dog that only appears at your shadow's edge. |
| BM73 | Crow × Rabbit | Duskhop | U | 500G | Hops through shadows, leaving no trace. |
| BM74 | Crow × Horse | Darkmane | U | 500G | Midnight-black stallion wreathed in shadow. |
| BM75 | Crow × Fox | Dusktail | U | 500G | Shadow fox that steals in complete silence. |
| BM76 | Crow × Deer | Darkstag | U | 500G | Phantom deer seen only at twilight. |
| BM77 | Crow × Bear | Shadowclaw | U | 500G | Bear made of living shadow. |
| BM78 | Crow × Wolf | Doomfang | U | 500G | Alpha of the shadow wolf pack. |
| BM79 | Crow × Sheep | Darkwool | U | 500G | Black wool absorbs all light around it. |
| BM80 | Crow × Pig | Gloomsnout | U | 500G | Pig that snuffles in the darkest corners. |

**Bird × Mammal Rare+ Outcomes** (require items):

| ID | Parents | Name | Grade | Item | Prob | Price | Description |
|----|---------|------|-------|------|------|-------|-------------|
| BMR01 | Eagle × Horse | Pegacolt | R | Sky Feather | 15% | 2,000G | Young winged horse galloping through clouds. |
| BMR02 | Owl × Cat | Night Panther | R | Shadow Gem | 12% | 2,000G | Sleek black cat with owl's silent hunting instinct. |
| BMR03 | Eagle × Wolf | Stormwolf | R | Thunder Orb | 12% | 2,000G | Thunder wolf that soars through storm clouds. |
| BMR04 | Crow × Wolf | Fenrir Pup | R | Shadow Gem | 10% | 2,000G | Offspring of the legendary shadow wolf. |
| BMR05 | Flamingo × Fox | Sunset Kitsune | R | Flame Stone | 10% | 2,000G | Fire-fox of the eternal sunset. |
| BMR06 | Penguin × Bear | Frost Giant | R | Frost Crystal | 10% | 2,000G | Towering ice creature of the far north. |
| BMR07 | Eagle × Bear | Sky Titan | R | Sky Feather | 8% | 2,000G | Winged bear lord of the mountain tops. |
| BMR08 | Owl × Wolf | Fenris Owl | R | Shadow Gem | 8% | 2,000G | Giant shadow owl with wolf's fangs. |
| BMR09 | Crow × Cat | Shadow Lynx | R | Shadow Gem | 10% | 2,000G | Phantom lynx of the midnight forest. |
| BMR10 | Parrot × Fox | Trickster Spirit | R | Spirit Essence | 8% | 2,000G | Shape-shifting spirit of laughter and mischief. |
| BMR11 | Flamingo × Horse | Ember Charger | R | Flame Stone | 10% | 2,000G | Flame-maned war horse of the blazing plains. |
| BMR12 | Eagle × Deer | Sky Elk | R | Sky Feather | 10% | 2,000G | Antlered sky beast that leaps between clouds. |

**Bird × Mammal Epic Outcomes** (require mythical catalysts):

| ID | Parents | Name | Grade | Item | Prob | Price | Description |
|----|---------|------|-------|------|------|-------|-------------|
| BME01 | Eagle × Horse | Pegasus Knight | E | Pegasus Plume | 3% | 10,000G | Armored winged steed of celestial warriors. |
| BME02 | Owl × Fox | Shadow Trickster | E | Kitsune Bead | 3% | 10,000G | Nine-tailed shadow being of cunning and night. |
| BME03 | Eagle × Bear | Thunder Titan | E | Griffin Talon | 3% | 10,000G | Mountain guardian wreathed in lightning. |
| BME04 | Crow × Horse | Nightmare | E | Chimera Blood | 3% | 10,000G | Black flame horse from the shadow realm. |

---

### 4.3 Bird × Reptile Hybrids (48 pairs)

| ID | Parents | Hybrid Name | Grade | Price | Description |
|----|---------|-------------|-------|-------|-------------|
| BR01 | Chicken × Lizard | Clizard | U | 500G | Scaly chicken that basks on warm rocks. |
| BR02 | Chicken × Turtle | Shellhen | U | 500G | Chicken with a tiny shell backpack. |
| BR03 | Chicken × Snake | Ssschicken | U | 500G | Hisses instead of clucking. Very dramatic. |
| BR04 | Chicken × Chameleon | Camochick | U | 500G | Invisible chicken. You can only find it by sound. |
| BR05 | Chicken × Gecko | Stickhen | U | 500G | Walks up walls. Nests on the ceiling. |
| BR06 | Chicken × Crocodile | Crocken | U | 500G | Armored chicken with a powerful jaw. |
| BR07 | Duck × Lizard | Drakebill | U | 500G | Fire-resistant duck with scaly patches. |
| BR08 | Duck × Turtle | Shellbill | U | 500G | Carries its nest on its back. Never homeless. |
| BR09 | Duck × Snake | Viperquack | U | 500G | Long-necked duck with a venomous bite. |
| BR10 | Duck × Chameleon | Blendquack | U | 500G | Duck that vanishes into any pond background. |
| BR11 | Duck × Gecko | Stickyquack | U | 500G | Clings to rocks in fast-flowing streams. |
| BR12 | Duck × Crocodile | Swampjaw | U | 500G | Ambush predator of marshlands. |
| BR13 | Owl × Lizard | Scalehoot | U | 500G | Cold-blooded owl. Surprisingly efficient hunter. |
| BR14 | Owl × Turtle | Shellhoots | U | 500G | Armored night guardian. Impenetrable defense. |
| BR15 | Owl × Snake | Coilhoot | U | 500G | Hypnotic owl-serpent with mesmerizing eyes. |
| BR16 | Owl × Chameleon | Phantomhoot | U | 500G | Invisible AND silent. The ultimate ambush predator. |
| BR17 | Owl × Gecko | Wallhoot | U | 500G | Perches on vertical surfaces. Unsettling. |
| BR18 | Owl × Crocodile | Nightjaw | U | 500G | Swamp predator that hunts after dark. |
| BR19 | Eagle × Lizard | Wyvernette | U | 500G | Tiny wyvern. Wings and scales in perfect harmony. |
| BR20 | Eagle × Turtle | Ironwing | U | 500G | Armored flyer. Slow but indestructible. |
| BR21 | Eagle × Snake | Quetzalette | U | 500G | Feathered serpent of ancient pixel legends. |
| BR22 | Eagle × Chameleon | Mistclaw | U | 500G | Invisible eagle that strikes from nowhere. |
| BR23 | Eagle × Gecko | Cliffclaw | U | 500G | Clings to cliff faces and launches aerial attacks. |
| BR24 | Eagle × Crocodile | Skygator | U | 500G | Armored eagle with crushing bite force. |
| BR25 | Parrot × Lizard | Tropiscale | U | 500G | Colorful scaled bird of tropical forests. |
| BR26 | Parrot × Turtle | Shellchatter | U | 500G | Talks from inside its shell. Echo chamber voice. |
| BR27 | Parrot × Snake | Hisstalker | U | 500G | Copies hissing sounds to confuse snakes. |
| BR28 | Parrot × Chameleon | Chromabird | U | 500G | Changes color to match its mood. Very emotional. |
| BR29 | Parrot × Gecko | Stickchatter | U | 500G | Walks on branches upside down while talking. |
| BR30 | Parrot × Crocodile | Tropijaw | U | 500G | Snapping parrot of the mangrove swamps. |
| BR31 | Penguin × Lizard | Frostsaur | U | 500G | Cold-blooded but loves ice. Evolutionary puzzle. |
| BR32 | Penguin × Turtle | Iceshell | U | 500G | Ice-coated shell that never melts. |
| BR33 | Penguin × Snake | Frostcoil | U | 500G | Slithers across ice at alarming speeds. |
| BR34 | Penguin × Chameleon | Glaciaghost | U | 500G | Perfectly invisible against snow and ice. |
| BR35 | Penguin × Gecko | Icecling | U | 500G | Clings to icebergs. Falls asleep standing up. |
| BR36 | Penguin × Crocodile | Glaciajaw | U | 500G | Arctic croc with penguin's cold resistance. |
| BR37 | Flamingo × Lizard | Flamescale | U | 500G | Warm-blooded lizard with pink feathered crest. |
| BR38 | Flamingo × Turtle | Shellblush | U | 500G | Pink-shelled turtle that stands elegantly. |
| BR39 | Flamingo × Snake | Flamecoil | U | 500G | Fire-colored serpent with feathered hood. |
| BR40 | Flamingo × Chameleon | Rosecamo | U | 500G | Only turns shades of pink. Not great camouflage. |
| BR41 | Flamingo × Gecko | Pinkstick | U | 500G | Bright pink gecko. Predators see it from miles away. |
| BR42 | Flamingo × Crocodile | Blazejaw | U | 500G | Fire-scaled crocodilian with elegant stride. |
| BR43 | Crow × Lizard | Darkscale | U | 500G | Shadow lizard with feathered tail. |
| BR44 | Crow × Turtle | Doomshell | U | 500G | Black-shelled turtle wreathed in dark mist. |
| BR45 | Crow × Snake | Nightcoil | U | 500G | Shadow serpent that moves through darkness itself. |
| BR46 | Crow × Chameleon | Voidshift | U | 500G | Turns not invisible, but into a void. Creepy. |
| BR47 | Crow × Gecko | Shadecling | U | 500G | Clings to shadows on walls. |
| BR48 | Crow × Crocodile | Abyssjaw | U | 500G | Swamp nightmare made of shadow and teeth. |

**Bird × Reptile Rare+ Outcomes:**

| ID | Parents | Name | Grade | Item | Prob | Price | Description |
|----|---------|------|-------|------|------|-------|-------------|
| BRR01 | Eagle × Lizard | Wyvern | R | Dragon Scale | 15% | 2,000G | True wyvern with venomous tail and razor wings. |
| BRR02 | Eagle × Snake | Quetzalcoatl | R | Sky Feather | 12% | 2,000G | Feathered serpent god of the winds. |
| BRR03 | Flamingo × Lizard | Salamander | R | Flame Stone | 15% | 2,000G | Fire lizard reborn from flames. |
| BRR04 | Crow × Snake | Shadow Naga | R | Shadow Gem | 12% | 2,000G | Dark serpent queen of the underworld. |
| BRR05 | Eagle × Crocodile | Sky Wyrm | R | Dragon Scale | 10% | 2,000G | Armored sky dragon of ancient times. |
| BRR06 | Owl × Snake | Basilisk | R | Shadow Gem | 8% | 2,000G | King of serpents. Its gaze freezes prey. |

**Bird × Reptile Epic:**

| ID | Parents | Name | Grade | Item | Prob | Price | Description |
|----|---------|------|-------|------|------|-------|-------------|
| BRE01 | Eagle × Lizard | Storm Wyvern | E | Dragon Scale | 3% | 10,000G | Lightning-wreathed wyvern of the tempest. |
| BRE02 | Eagle × Snake | Celestial Serpent | E | Phoenix Feather | 3% | 10,000G | Feathered serpent of divine origin. |

---

### 4.4 Bird × Aquatic Hybrids (48 pairs)

| ID | Parents | Hybrid Name | Grade | Price | Description |
|----|---------|-------------|-------|-------|-------------|
| BA01 | Chicken × Goldfish | Cluckfish | U | 500G | Fish with feathers. Or chicken with fins. Nobody's sure. |
| BA02 | Chicken × Seahorse | Seahen | U | 500G | Tiny equine chicken that paddles gracefully. |
| BA03 | Chicken × Octopus | Octochick | U | 500G | Eight-legged chicken. Lays eight eggs at once. |
| BA04 | Chicken × Dolphin | Fliphen | U | 500G | Cheerful bird that does tricks for fish. |
| BA05 | Chicken × Whale | Galehen | U | 500G | Enormous chicken. Technically the largest bird. |
| BA06 | Chicken × Jellyfish | Stinghen | U | 500G | Translucent chicken with glowing tentacle-tail. |
| BA07 | Duck × Goldfish | Gillduck | U | 500G | Can breathe underwater. Refuses to come out. |
| BA08 | Duck × Seahorse | Seahorse Duck | U | 500G | Tiny duck with curly seahorse tail. |
| BA09 | Duck × Octopus | Tentaquack | U | 500G | Eight webbed feet. Swims in all directions at once. |
| BA10 | Duck × Dolphin | Joydive | U | 500G | Does backflips in the water for fun. |
| BA11 | Duck × Whale | Megaquack | U | 500G | Quack echoes across the entire ocean. |
| BA12 | Duck × Jellyfish | Glowquack | U | 500G | Bioluminescent duck of the deep. |
| BA13 | Owl × Goldfish | Moonfish | U | 500G | Glows silver at night. Rises to surface under moonlight. |
| BA14 | Owl × Seahorse | Nightmarine | U | 500G | Deep-sea creature with enormous eyes. |
| BA15 | Owl × Octopus | Inkhoots | U | 500G | Sprays ink clouds and hoots in confusion. |
| BA16 | Owl × Dolphin | Echosonar | U | 500G | Perfect echolocation in water and air. |
| BA17 | Owl × Whale | Deephoots | U | 500G | Whale-sized owl that dives to the ocean floor. |
| BA18 | Owl × Jellyfish | Ghostjelly | U | 500G | Transparent floating creature of the midnight zone. |
| BA19 | Eagle × Goldfish | Skyfish | U | 500G | Flying fish that soars above the waves. |
| BA20 | Eagle × Seahorse | Windmarine | U | 500G | Seahorse that rides wind currents above water. |
| BA21 | Eagle × Octopus | Skykraken | U | 500G | Eight-winged aerial terror. |
| BA22 | Eagle × Dolphin | Skydolphin | U | 500G | Leaps from water into sustained flight. |
| BA23 | Eagle × Whale | Leviawing | U | 500G | Flying whale. Defies physics. Doesn't care. |
| BA24 | Eagle × Jellyfish | Stormjelly | U | 500G | Electric jellyfish that floats in thunderclouds. |
| BA25 | Parrot × Goldfish | Tropicfish | U | 500G | Rainbow-scaled fish of coral reefs. |
| BA26 | Parrot × Seahorse | Coralchatter | U | 500G | Chatters to coral. Coral doesn't respond. |
| BA27 | Parrot × Octopus | Inkchatter | U | 500G | Writes messages with ink while talking. |
| BA28 | Parrot × Dolphin | Joychatter | U | 500G | Happiest creature alive. Talks about it constantly. |
| BA29 | Parrot × Whale | Songsea | U | 500G | Whale song meets parrot speech. Haunting melodies. |
| BA30 | Parrot × Jellyfish | Neonjelly | U | 500G | Neon-colored jellyfish that pulses to a beat. |
| BA31 | Penguin × Goldfish | Subfish | U | 500G | Gold-scaled submarine bird. |
| BA32 | Penguin × Seahorse | Frostmarine | U | 500G | Arctic seahorse with ice crystal armor. |
| BA33 | Penguin × Octopus | Frostentacle | U | 500G | Eight ice arms that freeze surrounding water. |
| BA34 | Penguin × Dolphin | Iceflip | U | 500G | Acrobatic diver of the polar seas. |
| BA35 | Penguin × Whale | Glaciawhale | U | 500G | Massive ice-covered whale of the Arctic. |
| BA36 | Penguin × Jellyfish | Cryojelly | U | 500G | Frozen jellyfish that glows blue in deep water. |
| BA37 | Flamingo × Goldfish | Rosefish | U | 500G | Pink-scaled fish that swims on the surface. |
| BA38 | Flamingo × Seahorse | Coralpink | U | 500G | Pink seahorse of warm tropical waters. |
| BA39 | Flamingo × Octopus | Rosetentacle | U | 500G | Pink octopus with elegant, dance-like movements. |
| BA40 | Flamingo × Dolphin | Sunflip | U | 500G | Sunset-colored dolphin that leaps at dusk. |
| BA41 | Flamingo × Whale | Coralwhale | U | 500G | Pink whale surrounded by coral growth. |
| BA42 | Flamingo × Jellyfish | Emberjelly | U | 500G | Warm-glowing jellyfish, like underwater firelight. |
| BA43 | Crow × Goldfish | Abyssfish | U | 500G | Void-black fish of the deepest trenches. |
| BA44 | Crow × Seahorse | Darkmarine | U | 500G | Seahorse made of living shadow-water. |
| BA45 | Crow × Octopus | Voidtentacle | U | 500G | Shadow octopus that drags light into darkness. |
| BA46 | Crow × Dolphin | Deepecho | U | 500G | Dark dolphin whose clicks echo from the abyss. |
| BA47 | Crow × Whale | Abysswhale | U | 500G | Black whale that swallows darkness itself. |
| BA48 | Crow × Jellyfish | Phantomjelly | U | 500G | Invisible jellyfish. You only know it's there by the sting. |

**Bird × Aquatic Rare+:**

| ID | Parents | Name | Grade | Item | Prob | Price | Description |
|----|---------|------|-------|------|------|-------|-------------|
| BAR01 | Eagle × Dolphin | Sky Dolphin | R | Sky Feather | 12% | 2,000G | Dolphin that leaps into the stratosphere. |
| BAR02 | Penguin × Whale | Frost Leviathan | R | Frost Crystal | 10% | 2,000G | Ancient ice whale of the polar depths. |
| BAR03 | Crow × Octopus | Abyssal Kraken | R | Kraken Ink | 10% | 2,000G | Shadow kraken from the deepest void. |
| BAR04 | Eagle × Jellyfish | Storm Jelly | R | Thunder Orb | 10% | 2,000G | Lightning-charged aerial jellyfish. |
| BAR05 | Flamingo × Goldfish | Coral Spirit | R | Nature Seed | 10% | 2,000G | Living coral reef in fish form. |

---

### 4.5 Bird × Insect Hybrids (40 pairs)

| ID | Parents | Hybrid Name | Grade | Price | Description |
|----|---------|-------------|-------|-------|-------------|
| BI01 | Chicken × Butterfly | Flutterhen | U | 500G | Chicken with butterfly wing-patterns on feathers. |
| BI02 | Chicken × Bee | Buzzhen | U | 500G | Produces honey-flavored eggs. Farmers love it. |
| BI03 | Chicken × Firefly | Glowhen | U | 500G | Glows in the dark. Best nightlight ever. |
| BI04 | Chicken × Beetle | Shellhen | U | 500G | Hardened feather-shell. Tiny armored bird. |
| BI05 | Chicken × Dragonfly | Zoomhen | U | 500G | Fastest chicken alive. Impossible to catch. |
| BI06 | Duck × Butterfly | Pondflutter | U | 500G | Graceful duck-butterfly of lily ponds. |
| BI07 | Duck × Bee | Honeyquack | U | 500G | Builds tiny honeycombs in duck nests. |
| BI08 | Duck × Firefly | Glowquacker | U | 500G | Bioluminescent duck that lights up ponds. |
| BI09 | Duck × Beetle | Ironquack | U | 500G | Armored duck with metallic sheen. |
| BI10 | Duck × Dragonfly | Darterquack | U | 500G | Fastest duck in any direction. |
| BI11 | Owl × Butterfly | Mothhoots | U | 500G | Owl with moth-like antennae and dusty wings. |
| BI12 | Owl × Bee | Stinghoots | U | 500G | Guard-owl with a venomous talon-sting. |
| BI13 | Owl × Firefly | Lanternhoots | U | 500G | Glowing owl that lights the forest at night. |
| BI14 | Owl × Beetle | Armorhoots | U | 500G | Beetle-armored owl. Tank of the night sky. |
| BI15 | Owl × Dragonfly | Hoverhoots | U | 500G | Hovers in place with dragonfly-like wings. |
| BI16 | Eagle × Butterfly | Monarchwing | U | 500G | Eagle with massive butterfly-patterned wings. |
| BI17 | Eagle × Bee | Stingclaw | U | 500G | Raptor with bee-like barbed talons. |
| BI18 | Eagle × Firefly | Flashclaw | U | 500G | Blinds prey with brilliant light flashes. |
| BI19 | Eagle × Beetle | Irontalon | U | 500G | Metallic eagle with impenetrable armor. |
| BI20 | Eagle × Dragonfly | Swiftwing | U | 500G | Fastest flyer. Outpaces everything. |
| BI21 | Parrot × Butterfly | Pixiechatter | U | 500G | Tiny colorful fairy-bird hybrid. |
| BI22 | Parrot × Bee | Buzzchatter | U | 500G | Buzzes AND talks. Incredibly annoying, incredibly cute. |
| BI23 | Parrot × Firefly | Glowchatter | U | 500G | Neon-lit parrot of the night canopy. |
| BI24 | Parrot × Beetle | Chromabug | U | 500G | Iridescent shell-feathers in every color. |
| BI25 | Parrot × Dragonfly | Zoomchatter | U | 500G | Talks at supersonic speed while flying. |
| BI26 | Penguin × Butterfly | Frostflutter | U | 500G | Ice-crystal butterfly wings on a penguin body. |
| BI27 | Penguin × Bee | Icesting | U | 500G | Frost-sting that freezes on contact. |
| BI28 | Penguin × Firefly | Frostglow | U | 500G | Glows blue-white in the polar night. |
| BI29 | Penguin × Beetle | Icescarab | U | 500G | Crystal-armored arctic beetle-bird. |
| BI30 | Penguin × Dragonfly | Icedarter | U | 500G | Zips across frozen lakes at impossible speed. |
| BI31 | Flamingo × Butterfly | Ember Flutter | U | 500G | Wings look like they're on fire (they're not). |
| BI32 | Flamingo × Bee | Honeypink | U | 500G | Pink bee that produces rose-flavored honey. |
| BI33 | Flamingo × Firefly | Roseglow | U | 500G | Warm pink glow that attracts all nearby creatures. |
| BI34 | Flamingo × Beetle | Sunshell | U | 500G | Golden-pink armored insect-bird. |
| BI35 | Flamingo × Dragonfly | Firedarter | U | 500G | Blazing-fast pink flyer of the tropics. |
| BI36 | Crow × Butterfly | Duskmoth | U | 500G | Dark moth-bird that only appears at twilight. |
| BI37 | Crow × Bee | Shadowsting | U | 500G | Invisible sting from the darkness. |
| BI38 | Crow × Firefly | Grimglow | U | 500G | Eerie green glow in the foggy night. |
| BI39 | Crow × Beetle | Darkscarab | U | 500G | Black scarab of ill omen. |
| BI40 | Crow × Dragonfly | Phantomdart | U | 500G | Shadow dragonfly, impossible to track. |

---

### 4.6 Mammal × Mammal Hybrids (45 pairs)

| ID | Parents | Hybrid Name | Grade | Price | Description |
|----|---------|-------------|-------|-------|-------------|
| MM01 | Cat × Dog | Felihound | U | 500G | Chases itself. Catches itself. Confused. |
| MM02 | Cat × Rabbit | Bunnypurr | U | 500G | Hops AND purrs. Maximum floof. |
| MM03 | Cat × Horse | Felisteed | U | 500G | Graceful horse with cat-like agility. |
| MM04 | Cat × Fox | Shadowfox | U | 500G | Cunning cat-fox of the twilight. |
| MM05 | Cat × Deer | Fawhisker | U | 500G | Gentle deer with whiskers and cat eyes. |
| MM06 | Cat × Bear | Clawpurr | U | 500G | Bear-sized cat. Or cat-sized bear. Depends. |
| MM07 | Cat × Wolf | Prowlwhisker | U | 500G | Silent wolf with cat's stealth. |
| MM08 | Cat × Sheep | Purrmuffin | U | 500G | So fluffy it's basically a cloud with eyes. |
| MM09 | Cat × Pig | Purrsnout | U | 500G | Cat that loves rolling in mud. Self-cleans after. |
| MM10 | Dog × Rabbit | Boundhop | U | 500G | Fetches carrots instead of sticks. |
| MM11 | Dog × Horse | Gallopaw | U | 500G | Dog that runs as fast as a horse. Good luck walking it. |
| MM12 | Dog × Fox | Craftypaw | U | 500G | Dog with fox intelligence. Outsmarts its owner. |
| MM13 | Dog × Deer | Fawnpaw | U | 500G | Gentle dog-deer that prances through meadows. |
| MM14 | Dog × Bear | Beardog | U | 500G | Looks terrifying. Is actually the friendliest. |
| MM15 | Dog × Wolf | Wolfdog | U | 500G | Wild spirit with a loyal heart. |
| MM16 | Dog × Sheep | Sheepdog | U | 500G | Herds itself. Very efficient. |
| MM17 | Dog × Pig | Mudpaw | U | 500G | Best truffle-hunting partner in the game. |
| MM18 | Rabbit × Horse | Gallopbunny | U | 500G | Horse-speed rabbit. Blink and you'll miss it. |
| MM19 | Rabbit × Fox | Trickbunny | U | 500G | Sneaky rabbit that outfoxes the fox. |
| MM20 | Rabbit × Deer | Meadowleap | U | 500G | Deer-rabbit of the sunlit meadows. |
| MM21 | Rabbit × Bear | Bunnybear | U | 500G | Bear that hops. Earthquake with every landing. |
| MM22 | Rabbit × Wolf | Swiftwolf | U | 500G | Fastest canine. Chases its own echoes. |
| MM23 | Rabbit × Sheep | Cottontail | U | 500G | 200% cotton. Squeezing releases tiny clouds. |
| MM24 | Rabbit × Pig | Hoppork | U | 500G | Bouncy pig that can't stop jumping. |
| MM25 | Horse × Fox | Swiftsteed | U | 500G | Cunning horse that finds shortcuts everywhere. |
| MM26 | Horse × Deer | Elksteed | U | 500G | Majestic antlered horse of the highlands. |
| MM27 | Horse × Bear | Warhorse | U | 500G | Massive armored steed built for battle. |
| MM28 | Horse × Wolf | Nightrider | U | 500G | Wild stallion that leads wolf packs. |
| MM29 | Horse × Sheep | Cloudsteed | U | 500G | Fluffy-maned horse that seems to float. |
| MM30 | Horse × Pig | Ploughsteed | U | 500G | Working horse-pig hybrid. Surprisingly useful. |
| MM31 | Fox × Deer | Forestsprite | U | 500G | Dances between trees like a living flame. |
| MM32 | Fox × Bear | Craftybear | U | 500G | Bear with fox cunning. Hide your picnic baskets. |
| MM33 | Fox × Wolf | Fenrir Kit | U | 500G | Young wolf-fox of Norse legend. |
| MM34 | Fox × Sheep | Woolyfox | U | 500G | Fox in sheep's clothing. Literally. |
| MM35 | Fox × Pig | Snouttrick | U | 500G | Uses its snout to dig up buried treasures. |
| MM36 | Deer × Bear | Forestguard | U | 500G | Antlered bear that protects the deep woods. |
| MM37 | Deer × Wolf | Moonrunner | U | 500G | Runs under moonlight, antlers glowing. |
| MM38 | Deer × Sheep | Meadowstag | U | 500G | Wool-covered deer of peaceful valleys. |
| MM39 | Deer × Pig | Rootdigger | U | 500G | Uses antlers AND snout to forage. Double efficient. |
| MM40 | Bear × Wolf | Alphaclaw | U | 500G | Apex predator of predators. |
| MM41 | Bear × Sheep | Woolbear | U | 500G | Fluffy bear. Best hugs in the game. |
| MM42 | Bear × Pig | Gruntclaw | U | 500G | Rootin' tootin' bear-pig of the forest floor. |
| MM43 | Wolf × Sheep | Sheepwolf | U | 500G | Wolf that protects sheep. Character development. |
| MM44 | Wolf × Pig | Snarlsnout | U | 500G | Wild boar-wolf hybrid of the dark forest. |
| MM45 | Sheep × Pig | Fluffsnout | U | 500G | Fluffy pig. Or snouty sheep. Adorable either way. |

**Mammal × Mammal Rare+:**

| ID | Parents | Name | Grade | Item | Prob | Price | Description |
|----|---------|------|-------|------|------|-------|-------------|
| MMR01 | Fox × Wolf | Shadow Fenrir | R | Shadow Gem | 12% | 2,000G | Legendary dark wolf of the shadow realm. |
| MMR02 | Cat × Fox | Night Kitsune | R | Kitsune Bead | 10% | 2,000G | Spirit fox born from moonlight and shadow. |
| MMR03 | Horse × Deer | Forest Charger | R | Nature Seed | 12% | 2,000G | Antlered war horse of the enchanted forest. |
| MMR04 | Bear × Wolf | Berserker | R | Earth Core | 10% | 2,000G | Raging beast of unstoppable fury. |
| MMR05 | Dog × Horse | War Hound | R | Light Prism | 10% | 2,000G | Armored steed-hound of the royal guard. |
| MMR06 | Cat × Rabbit | Moon Hare | R | Light Prism | 10% | 2,000G | Celestial rabbit that jumps to the moon. |

---

### 4.7 Mammal × Reptile Hybrids (60 pairs, showing subset + pattern)

| ID | Parents | Hybrid Name | Grade | Price | Description |
|----|---------|-------------|-------|-------|-------------|
| MR01 | Cat × Lizard | Scalepurr | U | 500G | Purring lizard-cat hybrid that basks in the sun. |
| MR02 | Cat × Turtle | Shellpurr | U | 500G | Cat that retreats into its shell when startled. |
| MR03 | Cat × Snake | Coilwhisker | U | 500G | Serpentine cat that slithers and purrs. |
| MR04 | Cat × Chameleon | Vanishpurr | U | 500G | Invisible cat. You hear purring but see nothing. |
| MR05 | Cat × Gecko | Wallpurr | U | 500G | Cat that walks on ceilings. Physics gave up. |
| MR06 | Cat × Crocodile | Snapwhisker | U | 500G | Cat with armored scales and powerful jaws. |
| MR07 | Dog × Lizard | Scalepaw | U | 500G | Loyal lizard-dog that fetches warm rocks. |
| MR08 | Dog × Turtle | Shellpaw | U | 500G | Dog with a shell. Can't do zoomies anymore. Sad. |
| MR09 | Dog × Snake | Snarepaw | U | 500G | Long, stretchy dog-snake that wraps around its owner. |
| MR10 | Dog × Chameleon | Camodoggo | U | 500G | Invisible dog. Only its tail wagging gives it away. |
| MR11 | Dog × Gecko | Wallpaw | U | 500G | Fetches things off walls and ceilings. |
| MR12 | Dog × Crocodile | Snappaw | U | 500G | Very loyal. Very bitey. Proceed with caution. |
| MR13 | Rabbit × Lizard | Scalehop | U | 500G | Hopping lizard-bunny of the desert. |
| MR14 | Rabbit × Turtle | Shellhop | U | 500G | Slowest hopper. But totally protected. |
| MR15 | Rabbit × Snake | Coilhop | U | 500G | Springs like a coiled serpent. |
| MR16 | Rabbit × Chameleon | Vanishhop | U | 500G | Now you see it, now you don't. Hop. Gone. |
| MR17 | Rabbit × Gecko | Wallhop | U | 500G | Bounces off walls like a rubber ball. |
| MR18 | Rabbit × Crocodile | Snaphop | U | 500G | Armored rabbit with bite. Don't pet carelessly. |
| MR19 | Horse × Lizard | Drakesteed | U | 500G | Scaly horse with fire-resistant hide. |
| MR20 | Horse × Turtle | Ironmane | U | 500G | Armored stallion. Slow but unstoppable. |
| MR21 | Horse × Snake | Serpentride | U | 500G | Long, sinuous horse that slithers at speed. |
| MR22 | Horse × Chameleon | Miststeed | U | 500G | Horse that blends into any landscape. |
| MR23 | Horse × Gecko | Cliffsteed | U | 500G | Mountain horse that climbs vertical cliffs. |
| MR24 | Horse × Crocodile | Warjaw | U | 500G | Armored war-mount with crushing bite. |
| MR25 | Fox × Lizard | Scaletail | U | 500G | Fire-scaled fox of the desert. |
| MR26 | Fox × Turtle | Shelltrick | U | 500G | Fox that hides in a stolen shell. |
| MR27 | Fox × Snake | Viperfox | U | 500G | Venomous fox. Cunning AND dangerous. |
| MR28 | Fox × Chameleon | Phantomfox | U | 500G | Master of disguise. Ultimate trickster. |
| MR29 | Fox × Gecko | Stickyfoot | U | 500G | Fox that walks on any surface. Steals from high shelves. |
| MR30 | Fox × Crocodile | Snapfox | U | 500G | Swamp fox with armored hide. |
| MR31 | Deer × Lizard | Scalestaglet | U | 500G | Deer with iridescent lizard scales on antlers. |
| MR32 | Deer × Turtle | Mossback | U | 500G | Ancient turtle-deer with moss-covered shell-antlers. |
| MR33 | Deer × Snake | Vinecoil | U | 500G | Snake-deer with vine-like antlers. |
| MR34 | Deer × Chameleon | Mistwalker | U | 500G | Forest deer that vanishes into morning mist. |
| MR35 | Deer × Gecko | Cliffstag | U | 500G | Mountain-climbing deer of impossible terrain. |
| MR36 | Deer × Crocodile | Swampstag | U | 500G | Antlered swamp creature, lord of the marsh. |
| MR37 | Bear × Lizard | Blazeclaw | U | 500G | Fire-scaled bear. Warm hugs get dangerous. |
| MR38 | Bear × Turtle | Shellgrizzly | U | 500G | Bear in shell armor. Ultimate defense. |
| MR39 | Bear × Snake | Coilclaw | U | 500G | Constricting bear-snake. Don't get hugged. |
| MR40 | Bear × Chameleon | Phantombear | U | 500G | Invisible bear. Scariest thing in the forest. |
| MR41 | Bear × Gecko | Climbclaw | U | 500G | Bear that climbs any surface. Your attic isn't safe. |
| MR42 | Bear × Crocodile | Megajaw | U | 500G | Maximum bite force. Crunches anything. |
| MR43 | Wolf × Lizard | Drakewolf | U | 500G | Scaly wolf with fiery breath. |
| MR44 | Wolf × Turtle | Shellhowl | U | 500G | Armored wolf. Patient hunter. |
| MR45 | Wolf × Snake | Venomfang | U | 500G | Wolf with venomous bite. Pack hunting, upgraded. |
| MR46 | Wolf × Chameleon | Ghosthowl | U | 500G | Invisible wolf. You only hear the howl. |
| MR47 | Wolf × Gecko | Wallwolf | U | 500G | Wolf that stalks from walls. Vertical hunting. |
| MR48 | Wolf × Crocodile | Deathsnap | U | 500G | Swamp wolf with crocodile jaws. |
| MR49 | Sheep × Lizard | Scalefleece | U | 500G | Warm wool over cool scales. Temperature perfection. |
| MR50 | Sheep × Turtle | Woolshell | U | 500G | Fluffy turtle. Max defense, max comfort. |
| MR51 | Sheep × Snake | Woolcoil | U | 500G | Fluffy snake. Surprisingly huggable. |
| MR52 | Sheep × Chameleon | Cloudshift | U | 500G | Sheep that changes wool color with mood. |
| MR53 | Sheep × Gecko | Fluffcling | U | 500G | Sticks to walls and leaves tufts of wool behind. |
| MR54 | Sheep × Crocodile | Woolsnap | U | 500G | Don't be fooled by the fluff. It bites. |
| MR55 | Pig × Lizard | Mudscale | U | 500G | Mud-loving lizard-pig hybrid. |
| MR56 | Pig × Turtle | Mudshell | U | 500G | Pig with a shell that's always dirty. |
| MR57 | Pig × Snake | Mudcoil | U | 500G | Pig-snake that burrows through mud. |
| MR58 | Pig × Chameleon | Mudshift | U | 500G | Changes color to match whatever mud it's in. |
| MR59 | Pig × Gecko | Mudcling | U | 500G | Sticks to mud walls. Because why not. |
| MR60 | Pig × Crocodile | Swinejaw | U | 500G | Swamp pig with fearsome jaws. |

**Mammal × Reptile Rare+:**

| ID | Parents | Name | Grade | Item | Prob | Price | Description |
|----|---------|------|-------|------|------|-------|-------------|
| MRR01 | Horse × Lizard | Dragonhorse | R | Dragon Scale | 15% | 2,000G | Fire-breathing steed of ancient warriors. |
| MRR02 | Wolf × Snake | Jörmungandr Pup | R | Shadow Gem | 10% | 2,000G | World-serpent's child. Bites its own tail. |
| MRR03 | Bear × Crocodile | Mega Predator | R | Earth Core | 10% | 2,000G | Ultimate apex predator. Nothing hunts this. |
| MRR04 | Fox × Chameleon | Phantom Trickster | R | Spirit Essence | 12% | 2,000G | Invisible shapeshifter of legend. |
| MRR05 | Cat × Snake | Shadow Naga Cat | R | Shadow Gem | 10% | 2,000G | Serpentine feline guardian of dark temples. |
| MRR06 | Deer × Turtle | Ancient Guardian | R | Earth Core | 10% | 2,000G | Moss-covered guardian of the oldest forest. |

---

### 4.8 Remaining Category Pairs (Summary Format)

Due to the massive number of combinations, remaining pairs follow the same pattern. Below is a summary with representative hybrids and the full count.

#### Mammal × Aquatic (60 pairs, 60 hybrids)

Representative hybrids:
| ID | Parents | Hybrid Name | Grade | Description |
|----|---------|-------------|-------|-------------|
| MA01 | Cat × Goldfish | Catfish | U | Finally, a literal catfish. |
| MA07 | Dog × Dolphin | Seapaw | U | Happiest swimmer. Fetches seashells. |
| MA13 | Horse × Whale | Seamare | U | Majestic sea-horse (the big version). |
| MA19 | Fox × Jellyfish | Stingtail | U | Electric fox of the coastal tide pools. |
| MA25 | Bear × Octopus | Grizzarms | U | Eight-armed bear. Hugs are inescapable. |
| MA31 | Wolf × Dolphin | Seasong | U | Wolf that sings whale songs. |
| MA37 | Deer × Seahorse | Coralstag | U | Antlers made of living coral. |
| MA43 | Rabbit × Goldfish | Splashhop | U | Bounces across water like a skipping stone. |
| MA49 | Sheep × Whale | Oceanwool | U | Wool absorbs water. Grows to enormous size. |
| MA55 | Pig × Octopus | Inksnout | U | Sprays ink when scared. Always scared. |

Rare outcomes: Sea Dragon (Horse × Octopus + Kraken Ink), Frost Serpent (Wolf × Whale + Frost Crystal), Tide Spirit (Cat × Jellyfish + Spirit Essence)

#### Mammal × Insect (50 pairs, 50 hybrids)

Representative hybrids:
| ID | Parents | Hybrid Name | Grade | Description |
|----|---------|-------------|-------|-------------|
| MI01 | Cat × Butterfly | Flutterpurr | U | Cat with butterfly wings. Instagram famous. |
| MI06 | Dog × Bee | Barkbuzz | U | Guard dog with a sting. Mailmen beware. |
| MI11 | Horse × Dragonfly | Swiftsteed | U | Fastest land animal with hover capability. |
| MI16 | Fox × Firefly | Glowtail | U | Fox with a lantern-tail lighting the forest. |
| MI21 | Bear × Beetle | Ironbear | U | Beetle-armored bear. Living tank. |
| MI26 | Wolf × Dragonfly | Windwolf | U | Wolf that can hover and pounce from above. |
| MI31 | Rabbit × Butterfly | Meadowfairy | U | Tiny winged bunny of flower gardens. |
| MI36 | Deer × Firefly | Glowstag | U | Antlers glow like chandeliers at night. |
| MI41 | Sheep × Bee | Honeyfleece | U | Produces honey-infused wool. Smells amazing. |
| MI46 | Pig × Beetle | Ironsnout | U | Armored pig that digs through solid rock. |

Rare outcomes: Fairy Cat (Cat × Butterfly + Fairy Dust), Thunderwolf (Wolf × Dragonfly + Thunder Orb)

#### Mammal × Mythical (100 pairs, 100 hybrids)

These are the most valuable non-legendary hybrids. All are Rare grade since they involve Mythical parents.

Representative hybrids:
| ID | Parents | Hybrid Name | Grade | Description |
|----|---------|-------------|-------|-------------|
| MMY01 | Cat × Dragon Whelp | Drakecat | R | Cat with tiny dragon wings and fire breath. |
| MMY11 | Dog × Unicorn Foal | Sparkpaw | R | Dog with a glowing horn. Heals with licks. |
| MMY21 | Horse × Pegasus Foal | Skystallion | R | Winged horse of the clouds. |
| MMY31 | Fox × Kitsune Kit | Spirit Fox | R | Multi-tailed fox between worlds. |
| MMY41 | Bear × Golem Core | Stonebear | R | Bear made of living rock. |
| MMY51 | Wolf × Chimera Pup | Chaos Wolf | R | Three-headed wolf of legend. |
| MMY61 | Cat × Fairy Wisp | Pixiecat | R | Tiny flying cat that grants minor wishes. |
| MMY71 | Deer × Unicorn Foal | Forest Sage | R | Antlered unicorn of the deepest woods. |
| MMY81 | Rabbit × Fairy Wisp | Moonhare | R | Celestial rabbit from fairy tales. |
| MMY91 | Horse × Dragon Whelp | Dragonsteed | R | Dragon-horse that breathes embers. |

Epic outcomes: Dragon Knight (Horse × Dragon Whelp + Dragon Scale, 5%), Celestial Fox (Fox × Kitsune Kit + Kitsune Bead, 4%), Nature Titan (Bear × Golem Core + Golem Heart, 3%)

#### Reptile × Reptile (15 pairs, 15 hybrids)

| ID | Parents | Hybrid Name | Grade | Description |
|----|---------|-------------|-------|-------------|
| RR01 | Lizard × Turtle | Shieldscale | U | Armored lizard with unbreakable shell. |
| RR02 | Lizard × Snake | Basilette | U | Young basilisk with mesmerizing gaze. |
| RR03 | Lizard × Chameleon | Chromascale | U | Color-shifting lizard of many faces. |
| RR04 | Lizard × Gecko | Clingscale | U | Sticks to everything. Everywhere. Always. |
| RR05 | Lizard × Crocodile | Megascale | U | Enormous scaled predator. |
| RR06 | Turtle × Snake | Shellcoil | U | Coiled serpent in a protective shell. |
| RR07 | Turtle × Chameleon | Ghostshell | U | Invisible turtle. Steps on it: guaranteed. |
| RR08 | Turtle × Gecko | Cliffshell | U | Turtle on walls. Defies all logic. |
| RR09 | Turtle × Crocodile | Fortressjaw | U | Maximum armor + maximum bite. |
| RR10 | Snake × Chameleon | Phantomcoil | U | Invisible snake. Nightmare fuel. |
| RR11 | Snake × Gecko | Wallslither | U | Snake on walls. Even more nightmare. |
| RR12 | Snake × Crocodile | Megacoil | U | Constricting crocodile-snake. |
| RR13 | Chameleon × Gecko | Stickyshift | U | Invisible AND wall-climbing. Give up. |
| RR14 | Chameleon × Crocodile | Phantomjaw | U | Invisible croc. You won't see it coming. |
| RR15 | Gecko × Crocodile | Climbsnap | U | Wall-climbing crocodile. Nowhere is safe. |

Rare: Hydra (Snake × Crocodile + Dragon Scale, 12%), Chameleon Dragon (Chameleon × Lizard + Dragon Scale, 10%)

#### Reptile × Aquatic (36 hybrids), Reptile × Insect (30 hybrids), Reptile × Mythical (60 hybrids)

Follow identical pattern. Examples:
- Turtle × Whale → Leviashell (U)
- Snake × Jellyfish → Shockcoil (U)
- Lizard × Dragon Whelp → Firedrake (R) ← Requires Dragon Scale
- Crocodile × Kraken Spawn → Abyss Croc (R) ← Requires Kraken Ink
- Turtle × Golem Core → Living Fortress (R) ← Requires Golem Heart

#### Aquatic × Aquatic (15 hybrids)

| ID | Parents | Hybrid Name | Grade | Description |
|----|---------|-------------|-------|-------------|
| AA01 | Goldfish × Seahorse | Coralkoi | U | Ornamental fish of the coral palace. |
| AA02 | Goldfish × Octopus | Tentafin | U | Eight-finned fish. Swims in every direction. |
| AA03 | Goldfish × Dolphin | Joyfin | U | Happiest fish. Leaps and does tricks. |
| AA04 | Goldfish × Whale | Megafin | U | Gold-scaled whale calf. |
| AA05 | Goldfish × Jellyfish | Glowfin | U | Bioluminescent goldfish of the deep. |
| AA06 | Seahorse × Octopus | Tentamarine | U | Eight-tailed seahorse. Graceful chaos. |
| AA07 | Seahorse × Dolphin | Seasteed | U | Rides ocean currents at dolphin speed. |
| AA08 | Seahorse × Whale | Deepmarine | U | Horse-faced whale of the deep. |
| AA09 | Seahorse × Jellyfish | Driftmare | U | Floating seahorse-jelly of the currents. |
| AA10 | Octopus × Dolphin | Kraken Joy | U | Playful octopus-dolphin that loves games. |
| AA11 | Octopus × Whale | Titangrip | U | Whale-sized octopus. |
| AA12 | Octopus × Jellyfish | Shockgrip | U | Electric eight-armed horror. |
| AA13 | Dolphin × Whale | Seasprinter | U | Fastest whale. Races dolphins for fun. |
| AA14 | Dolphin × Jellyfish | Shockflip | U | Electric dolphin that stuns with each jump. |
| AA15 | Whale × Jellyfish | Stormwhale | U | Lightning-whale that creates sea storms. |

Rare: Leviathan Fin (Whale × Octopus + Kraken Ink), Storm Serpent (Dolphin × Jellyfish + Thunder Orb)

#### Aquatic × Insect (30 hybrids), Aquatic × Mythical (60 hybrids)

Examples:
- Goldfish × Butterfly → Pondfairy (U)
- Whale × Firefly → Deepglow (U)
- Seahorse × Fairy Wisp → Coral Fairy (R)
- Octopus × Kraken Spawn → Deep Kraken (R) + Deep Lord (E, with Kraken Ink)
- Dolphin × Unicorn Foal → Sea Unicorn (R)

#### Insect × Insect (10 hybrids)

| ID | Parents | Hybrid Name | Grade | Description |
|----|---------|-------------|-------|-------------|
| II01 | Butterfly × Bee | Honeywing | U | Collects nectar with maximum grace. |
| II02 | Butterfly × Firefly | Glitterfly | U | Sparkling butterfly of the night garden. |
| II03 | Butterfly × Beetle | Chromawing | U | Iridescent armored butterfly. |
| II04 | Butterfly × Dragonfly | Windwing | U | Fastest butterfly. Migrates at supersonic speed. |
| II05 | Bee × Firefly | Glowbee | U | Bioluminescent bee of the moonlit hive. |
| II06 | Bee × Beetle | Ironbee | U | Armored bee. Stinger goes through metal. |
| II07 | Bee × Dragonfly | Stingdart | U | Fastest stinging insect. |
| II08 | Firefly × Beetle | Glowshell | U | Glowing beetle of ancient tombs. |
| II09 | Firefly × Dragonfly | Sparkdart | U | Trail of sparks wherever it flies. |
| II10 | Beetle × Dragonfly | Ironwing | U | Armored dragonfly. Fighter jet of the insect world. |

#### Insect × Mythical (50 hybrids)

Examples:
- Butterfly × Fairy Wisp → Pixie Wing (R)
- Firefly × Phoenix Chick → Ember Sprite (R)
- Beetle × Golem Core → Iron Golem Bug (R)
- Dragonfly × Dragon Whelp → Dragonfly Dragon (R) — yes, the name is intentional
- Bee × Unicorn Foal → Honeycorn (R)

#### Mythical × Mythical (45 hybrids) — Epic/Legendary Tier

These are the most powerful and rarest outcomes, requiring two Mythical parents plus a Mythical Catalyst.

| ID | Parents | Hybrid Name | Grade | Item Required | Price | Description |
|----|---------|-------------|-------|--------------|-------|-------------|
| MY01 | Dragon Whelp × Phoenix Chick | Infernal Drake | E | Dragon Scale | 10,000G | Dragon wreathed in phoenix fire. Eternal flame. |
| MY02 | Dragon Whelp × Unicorn Foal | Prismatic Dragon | E | Unicorn Horn | 10,000G | Rainbow-scaled dragon of pure magic. |
| MY03 | Dragon Whelp × Griffin Cub | Dragonclaw | E | Griffin Talon | 10,000G | Four-legged winged dragon-lion. |
| MY04 | Dragon Whelp × Pegasus Foal | Sky Dragon | E | Pegasus Plume | 10,000G | Cloud-soaring dragon of the stratosphere. |
| MY05 | Dragon Whelp × Kitsune Kit | Spirit Dragon | E | Kitsune Bead | 10,000G | Ghost dragon that shifts between realms. |
| MY06 | Dragon Whelp × Kraken Spawn | Sea Dragon | E | Kraken Ink | 10,000G | Dragon lord of the deepest oceans. |
| MY07 | Dragon Whelp × Fairy Wisp | Fairy Dragon | E | Fairy Dust | 10,000G | Tiny dragon no bigger than a hand. Huge magic. |
| MY08 | Dragon Whelp × Golem Core | Iron Dragon | E | Golem Heart | 10,000G | Dragon of living metal. |
| MY09 | Dragon Whelp × Chimera Pup | Chaos Dragon | E | Chimera Blood | 10,000G | Multi-headed dragon of chaos. |
| MY10 | Phoenix Chick × Unicorn Foal | Dawn Phoenix | E | Phoenix Feather | 10,000G | Phoenix reborn in rainbow light. |
| MY11 | Phoenix Chick × Griffin Cub | Solar Griffin | E | Griffin Talon | 10,000G | Fire-wreathed lion-eagle of the sun. |
| MY12 | Phoenix Chick × Pegasus Foal | Blaze Pegasus | E | Pegasus Plume | 10,000G | Fire-winged horse streaking across the sky. |
| MY13 | Phoenix Chick × Kitsune Kit | Foxfire | E | Kitsune Bead | 10,000G | Fox of eternal ghostly flames. |
| MY14 | Phoenix Chick × Kraken Spawn | Steam Kraken | E | Kraken Ink | 10,000G | Where fire meets ocean: endless steam. |
| MY15 | Phoenix Chick × Fairy Wisp | Ember Fairy | E | Fairy Dust | 10,000G | Tiny fairy of living flame. |
| MY16 | Phoenix Chick × Golem Core | Magma Golem | E | Golem Heart | 10,000G | Living lava given form. |
| MY17 | Phoenix Chick × Chimera Pup | Inferno Beast | E | Chimera Blood | 10,000G | Three-headed fire beast. |
| MY18 | Unicorn Foal × Griffin Cub | Holy Griffin | E | Griffin Talon | 10,000G | Sacred guardian of the celestial realm. |
| MY19 | Unicorn Foal × Pegasus Foal | Alicorn | E | Unicorn Horn | 10,000G | Winged unicorn of absolute purity. |
| MY20 | Unicorn Foal × Kitsune Kit | Spirit Unicorn | E | Spirit Essence | 10,000G | Phase-shifting unicorn of the spirit realm. |
| MY21 | Unicorn Foal × Kraken Spawn | Ocean Unicorn | E | Aqua Pearl | 10,000G | Narwhal-like unicorn of the deep seas. |
| MY22 | Unicorn Foal × Fairy Wisp | Fairy Unicorn | E | Fairy Dust | 10,000G | Tiny unicorn that grants wishes. |
| MY23 | Unicorn Foal × Golem Core | Crystal Unicorn | E | Golem Heart | 10,000G | Unicorn of living crystal. |
| MY24 | Unicorn Foal × Chimera Pup | Chaos Unicorn | E | Chimera Blood | 10,000G | Dark unicorn with unstable magic. |
| MY25 | Griffin Cub × Pegasus Foal | Sky Lord | E | Sky Feather | 10,000G | Master of all aerial creatures. |
| MY26 | Griffin Cub × Kitsune Kit | Phantom Griffin | E | Kitsune Bead | 10,000G | Ghost griffin between worlds. |
| MY27 | Griffin Cub × Kraken Spawn | Storm Griffin | E | Thunder Orb | 10,000G | Griffin of thunder and sea storms. |
| MY28 | Griffin Cub × Fairy Wisp | Mini Griffin | E | Fairy Dust | 10,000G | Pocket-sized griffin. Loyal and fierce. |
| MY29 | Griffin Cub × Golem Core | Stone Griffin | E | Golem Heart | 10,000G | Griffin carved from mountain peaks. |
| MY30 | Griffin Cub × Chimera Pup | Chaos Griffin | E | Chimera Blood | 10,000G | Multi-headed winged beast of legend. |
| MY31 | Pegasus Foal × Kitsune Kit | Phantom Steed | E | Spirit Essence | 10,000G | Ghost horse that gallops between dimensions. |
| MY32 | Pegasus Foal × Kraken Spawn | Tidal Pegasus | E | Aqua Pearl | 10,000G | Pegasus that rides tidal waves. |
| MY33 | Pegasus Foal × Fairy Wisp | Pixie Rider | E | Fairy Dust | 10,000G | Fairy-sized pegasus for fairy transportation. |
| MY34 | Pegasus Foal × Golem Core | Iron Pegasus | E | Golem Heart | 10,000G | Mechanical winged horse of steampunk legend. |
| MY35 | Pegasus Foal × Chimera Pup | Night Mare | E | Chimera Blood | 10,000G | Dark flaming steed of nightmares. |
| MY36 | Kitsune Kit × Kraken Spawn | Abyss Fox | E | Shadow Gem | 10,000G | Deep sea fox-spirit of the ocean trenches. |
| MY37 | Kitsune Kit × Fairy Wisp | Spirit Fairy | E | Spirit Essence | 10,000G | Trickster spirit from the fairy realm. |
| MY38 | Kitsune Kit × Golem Core | Earth Spirit | E | Earth Core | 10,000G | Fox spirit dwelling within mountain stone. |
| MY39 | Kitsune Kit × Chimera Pup | Chaos Kitsune | E | Chimera Blood | 10,000G | Nine-tailed chaos fox of shifting form. |
| MY40 | Kraken Spawn × Fairy Wisp | Deep Fairy | E | Fairy Dust | 10,000G | Underwater fairy of the bioluminescent depths. |
| MY41 | Kraken Spawn × Golem Core | Coral Golem | E | Golem Heart | 10,000G | Living coral reef given form and purpose. |
| MY42 | Kraken Spawn × Chimera Pup | Abyss Beast | E | Chimera Blood | 10,000G | Multi-headed deep sea horror. |
| MY43 | Fairy Wisp × Golem Core | Garden Golem | E | Golem Heart | 10,000G | Flower-covered stone guardian of fairy gardens. |
| MY44 | Fairy Wisp × Chimera Pup | Chaos Fairy | E | Chimera Blood | 10,000G | Unpredictable fairy of wild magic. |
| MY45 | Golem Core × Chimera Pup | Chaos Golem | E | Chimera Blood | 10,000G | Three-headed stone titan of destruction. |

---

## 5. Legendary Animals (20 Ultimate Outcomes)

Legendaries require specific parent combos + Mythical Catalyst, and often additional conditions.

| ID | Name | Parents Required | Item | Probability | Price | Special Condition | Description |
|----|------|-----------------|------|-------------|-------|-------------------|-------------|
| L01 | Eternal Dragon | Elder Dragon × Blazing Phoenix | Dragon Scale | 2% | 50,000G | Both parents Lv 20+ | The dragon that will outlive the universe. |
| L02 | Cosmic Phoenix | Blazing Phoenix × Radiant Unicorn | Phoenix Feather | 2% | 50,000G | Night breeding | Reborn from starlight, not flame. |
| L03 | World Unicorn | Radiant Unicorn × Storm Pegasus | Unicorn Horn | 2% | 50,000G | Collection 50%+ | Unicorn whose horn contains a pocket universe. |
| L04 | God Griffin | Royal Griffin × Titan Golem | Griffin Talon | 2% | 50,000G | Bond 90+ both | Griffin carved from the mountain of gods. |
| L05 | Celestial Pegasus | Storm Pegasus × Fairy Queen | Pegasus Plume | 2% | 50,000G | Day breeding | Horse that gallops across the Milky Way. |
| L06 | Void Kitsune | Nine-Tail Kitsune × Apex Chimera | Kitsune Bead | 1.5% | 50,000G | Night + Bond 90+ | Fox with tails in every dimension. |
| L07 | World Serpent | Leviathan × Apex Chimera | Kraken Ink | 1.5% | 50,000G | Collection 60%+ | Serpent that encircles the world. |
| L08 | Oberon | Fairy Queen × Radiant Unicorn | Fairy Dust | 2% | 50,000G | Happiness 95+ both | King of all fairies. |
| L09 | Colossus | Titan Golem × Elder Dragon | Golem Heart | 2% | 50,000G | Both Lv 20+ | Mountain-sized stone titan. |
| L10 | Omega Chimera | Apex Chimera × Elder Dragon | Chimera Blood | 1.5% | 50,000G | Collection 70%+ | The ultimate chimera. All elements. |
| L11 | Bahamut | Eternal Dragon × Sky Lord | Dragon Scale | 1% | 50,000G | Collection 75%+ | Dragon god of the heavens. |
| L12 | Fenghuang | Cosmic Phoenix × Foxfire | Phoenix Feather | 1% | 50,000G | Collection 75%+ | Divine bird of harmony. |
| L13 | Sleipnir | Celestial Pegasus × Night Mare | Pegasus Plume | 1% | 50,000G | Collection 80%+ | Eight-legged divine horse. |
| L14 | Fenrir | Void Kitsune × Chaos Wolf | Chimera Blood | 1% | 50,000G | Collection 80%+ | Wolf destined to swallow the sun. |
| L15 | Tiamat | World Serpent × Infernal Drake | Dragon Scale | 1% | 50,000G | Collection 85%+ | Five-headed dragon goddess. |
| L16 | Yggdrasil | Colossus × Garden Golem | Nature Seed | 1% | 50,000G | Collection 85%+ | The World Tree given animal form. |
| L17 | Amaterasu | Fenghuang × Oberon | Light Prism | 0.5% | 50,000G | Collection 90%+ | Sun goddess incarnate. Blinding radiance. |
| L18 | Ragnarok Beast | Fenrir × Tiamat | Chimera Blood | 0.5% | 50,000G | Collection 90%+ | Herald of the end times. |
| L19 | Genesis | Amaterasu × Yggdrasil | Stardust (PR03) | 0.5% | 50,000G | Collection 95%+ | The creature that birthed all others. |
| L20 | Ranch Legends Prime | Genesis × Ragnarok Beast | Universal Catalyst | 0.1% | 100,000G | Collection 100% | The ultimate pixel animal. Contains ALL species within. |

---

## 6. Species Count Summary

| Category | Count |
|----------|-------|
| Base Animals | 45 |
| Same-species extra species outcomes (runtime) | 0 |
| Bird × Bird Hybrids | 28 + 8 rare + 4 epic = 40 |
| Bird × Mammal Hybrids | 80 + 12 rare + 4 epic = 96 |
| Bird × Reptile Hybrids | 48 + 6 rare + 2 epic = 56 |
| Bird × Aquatic Hybrids | 48 + 5 rare = 53 |
| Bird × Insect Hybrids | 40 |
| Mammal × Mammal Hybrids | 45 + 6 rare = 51 |
| Mammal × Reptile Hybrids | 60 + 6 rare = 66 |
| Mammal × Aquatic Hybrids | 60 + 3 rare = 63 |
| Mammal × Insect Hybrids | 50 + 2 rare = 52 |
| Mammal × Mythical Hybrids (Rare base) | 100 + 3 epic = 103 |
| Reptile × Reptile Hybrids | 15 + 2 rare = 17 |
| Reptile × Aquatic Hybrids | 36 + 3 rare = 39 |
| Reptile × Insect Hybrids | 30 + 2 rare = 32 |
| Reptile × Mythical Hybrids | 60 + 3 epic = 63 |
| Aquatic × Aquatic Hybrids | 15 + 2 rare = 17 |
| Aquatic × Insect Hybrids | 30 + 2 rare = 32 |
| Aquatic × Mythical Hybrids | 60 + 3 epic = 63 |
| Insect × Insect Hybrids | 10 |
| Insect × Mythical Hybrids | 50 + 2 epic = 52 |
| Mythical × Mythical Hybrids (Epic base) | 45 |
| Legendary Animals | 20 |
| **TOTAL** | **~1,040** |

**Grade Distribution:**
| Grade | Count | Percentage |
|-------|-------|-----------|
| Common | 45 (base) | ~4.3% |
| Uncommon | ~645 (enhanced + most hybrids) | ~62% |
| Rare | ~240 (item-gated hybrids) | ~23% |
| Epic | ~90 (mythical combos + advanced) | ~8.7% |
| Legendary | 20 | ~1.9% |

> **Note to Game Designer**: The Uncommon percentage is intentionally high for base hybrid outcomes. With the item system, effective discovery rate of Uncommon is low (most attempts without items return parents), making the perceived rarity higher than the raw distribution suggests. The game-designer agent should fine-tune probabilities during the balancing phase.

---

## 7. Breeding Unlock Chain from Chicken

```
Generation 0: Chicken (STARTER)
│
├─ Chicken × Chicken
│   ├─ 50% → Chicken
│   ├─ 20% → Golden Chicken (E01, Uncommon)
│   ├─ 15% → Duck (B02, new base unlock!)
│   ├─ 5% → Cat (B09, new base unlock!)
│   ├─ 3% → Lizard (B19, new base unlock!)
│   ├─ 3% → Goldfish (B25, new base unlock!)
│   └─ 3% → Rabbit (B11, via Chicken×Cat path) — alternative
│
Generation 1: Duck, Cat, Lizard, Goldfish discovered
│
├─ Chicken × Duck → Owl (B03, 12% mutation)
├─ Chicken × Cat → Rabbit (B11, 10%), Dog (B10, 10%)
├─ Duck × Duck → Penguin (B06, 8% mutation)
├─ Cat × Cat → Fox (B13, 10% mutation)
│
Generation 2: Owl, Rabbit, Dog, Penguin, Fox discovered
│
├─ Owl × Duck → Eagle (B04, 10%)
├─ Chicken × Eagle → Parrot (B05, 10%)
├─ Duck × Parrot → Flamingo (B07, 8%)
├─ Owl × Owl → Crow (B08, 10%)
├─ Dog × Dog → Horse (B12, 8%)
├─ Dog × Fox → Wolf (B16, 10%)
├─ Rabbit × Rabbit → Sheep (B17, 8%)
├─ Chicken × Dog → Pig (B18, 5%)
├─ Rabbit × Horse → Deer (B14, 8%)
├─ Dog × Horse → Bear (B15, 8%)
├─ Lizard × Rabbit → Turtle (B20, 10%)
├─ Lizard × Cat → Snake (B21, 10%)
├─ Lizard × Parrot → Chameleon (B22, 8%)
├─ Lizard × Lizard → Gecko (B23, 10%)
├─ Turtle × Snake → Crocodile (B24, 8%)
├─ Goldfish × Lizard → Seahorse (B26, 10%)
├─ Goldfish × Goldfish → Octopus (B27, 8%)
├─ Goldfish × Dog → Dolphin (B28, 8%)
├─ Dolphin × Penguin → Whale (B29, 8%)
├─ Goldfish × Octopus → Jellyfish (B30, 10%)
├─ Chicken × Rabbit → Butterfly (B31, 3%)
├─ Butterfly × Parrot → Bee (B32, 10%)
├─ Butterfly × Owl → Firefly (B33, 10%)
├─ Butterfly × Turtle → Beetle (B34, 10%)
├─ Butterfly × Eagle → Dragonfly (B35, 8%)
│
All 35 non-mythical base animals now discoverable!
│
Generation 3+: Mythical animals (require items)
├─ Lizard × Eagle + Dragon Scale → Dragon Whelp (B36)
├─ Flamingo × Firefly + Phoenix Feather → Phoenix Chick (B37)
├─ Horse × Sheep + Unicorn Horn → Unicorn Foal (B38)
├─ Eagle × Bear + Griffin Talon → Griffin Cub (B39)
├─ Horse × Eagle + Pegasus Plume → Pegasus Foal (B40)
├─ Fox × Cat + Kitsune Bead → Kitsune Kit (B41)
├─ Octopus × Whale + Kraken Ink → Kraken Spawn (B42)
├─ Butterfly × Goldfish + Fairy Dust → Fairy Wisp (B43)
├─ Turtle × Bear + Golem Heart → Golem Core (B44)
└─ Wolf × Snake + Chimera Blood → Chimera Pup (B45)

Generation 4+: Enhanced mythicals, advanced hybrids
Generation 5+: Epic outcomes, multi-chain breeding
Generation 6+: Legendary animals (chain requirements)
Generation 7+: Ultimate legendaries (L17-L20)
```

---

## 8. Color Variants per Species

Every species (all 1,040) can appear in any of the 6 color variants:

| Variant | Available For | Visual Change | Price Mult |
|---------|---------------|---------------|-----------|
| Normal | All | Base palette | ×1 |
| Spotted | All | Random spot pattern overlay | ×2 |
| Melanistic | All | Dark/black body, vivid eyes | ×8 |
| Albino | All | White body, pink/red eyes | ×20 |
| Golden | All | Gold/amber palette, shimmer | ×15 |
| Shiny | All | Animated rainbow color cycle | ×25 |

**Total collectible entries** (species × variants): 1,040 × 6 = **6,240**
**Collection book tracks**: Species only (1,040), with variant sub-entries per species.

---

## 9. Size Distribution per Species

| Size | Sprite | Farm Display | Price Mult | Natural Prob |
|------|--------|-------------|-----------|-------------|
| Tiny | 8×8 px | Very small | ×1.0 | 10% |
| Small | 16×16 px | Small | ×1.5 | 25% |
| Medium | 32×32 px | Standard | ×2.5 | 40% |
| Large | 48×48 px | Big | ×5.0 | 20% |
| Giant | 64×64 px | Very big | ×12.0 | 5% |

Size is determined at birth and cannot change. Size Items influence the probability distribution.

---

## 10. Auction Price Formula Reference

**Final Price = Base Grade Price × Size Multiplier × Color Variant Multiplier × Level Bonus**

Where Level Bonus = `1.0 + (level × 0.05)`

**Quick Reference Table (Level 1, Normal variant):**

| Grade / Size | Tiny (×1) | Small (×1.5) | Medium (×2.5) | Large (×5) | Giant (×12) |
|-------------|-----------|-------------|---------------|-----------|------------|
| Common (100G) | 100G | 150G | 250G | 500G | 1,200G |
| Uncommon (500G) | 500G | 750G | 1,250G | 2,500G | 6,000G |
| Rare (2,000G) | 2,000G | 3,000G | 5,000G | 10,000G | 24,000G |
| Epic (10,000G) | 10,000G | 15,000G | 25,000G | 50,000G | 120,000G |
| Legendary (50,000G) | 50,000G | 75,000G | 125,000G | 250,000G | 600,000G |

**Maximum possible price**: Legendary × Giant × Shiny × Lv20 = 50,000 × 12 × 25 × 2.0 = **30,000,000G**
