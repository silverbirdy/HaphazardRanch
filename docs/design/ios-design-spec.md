# Ranch Legends — iOS Design Specification

## 1. Pixel Art Style Guide

### 1.1 Art Direction

**Concept**: "Warm, cozy retro pixel farm — cute characters, gentle colors."

- Soft, warm overall tone with high saturation
- Rounded silhouettes with exaggerated proportions (2–3 head-to-body ratio)
- Dawn → Day → Dusk → Night atmospheric shifts via palette swaps
- All pixel art uses **nearest-neighbor (point) filtering** — no anti-aliasing, sharp pixel edges
- Sprites must be legible and distinguishable even at Tiny (8×8) size

### 1.2 Sprite Size Tiers

Each animal has 5 size tiers, each requiring separate sprite assets:

| Size Tier | Farm Sprite | Detail View | Book Thumbnail | Hatch Reveal | Price Mult |
|-----------|------------|-------------|----------------|--------------|------------|
| Tiny | 8×8 px | 32×32 px | 8×8 px | 48×48 px | ×1.0 |
| Small | 16×16 px | 48×48 px | 16×16 px | 64×64 px | ×1.5 |
| Medium | 32×32 px | 64×64 px | 24×24 px | 96×96 px | ×2.5 |
| Large | 48×48 px | 96×96 px | 32×32 px | 128×128 px | ×5.0 |
| Giant | 64×64 px | 128×128 px | 48×48 px | 160×160 px | ×12.0 |

> **Rendering**: All sprites scaled using `SKTextureFilteringMode.nearest` (SpriteKit). Never use linear filtering on pixel art.

### 1.3 Animation Frame Specs

| Animation | Frames | FPS | Usage |
|-----------|--------|-----|-------|
| Idle | 2–4 | 4 | Default state on farm |
| Walk | 4 | 8 | Farm roaming |
| Eat | 3 | 6 | Feed interaction |
| Happy | 3 | 6 | Pet/Play reaction |
| Sleep | 2 | 2 | Night time |
| Breed | 4 | 4 | Breeding Lab placement |
| Hatch | 6 | 8 | Egg crack → reveal |
| Sparkle | 4 | 6 | Epic/Legendary idle overlay |
| Shimmer | 6 | 8 | Shiny variant color cycle |

### 1.4 Sprite Sheet Layout

Each animal species has ONE sprite sheet per size tier:

```
Row 0: [Idle1][Idle2][Idle3][Idle4]
Row 1: [Walk1][Walk2][Walk3][Walk4]
Row 2: [Eat1 ][Eat2 ][Eat3 ][    ]
Row 3: [Happy1][Happy2][Happy3][  ]
Row 4: [Sleep1][Sleep2][     ][    ]
```

**File naming**: `{speciesId}_{sizeTier}.png`
- Example: `chicken_medium.png`, `mooncat_large.png`
- Color variants use palette swaps at runtime (not separate sprite files)

### 1.5 Palette Swap System (Color Variants)

Instead of separate sprite files per color variant, the game uses a **palette swap shader**. Each species defines a base palette (8–12 colors) that maps to variant palettes at runtime.

**Base Palette Structure (per species):**
```
Color Slot 0: Primary body color
Color Slot 1: Secondary body color
Color Slot 2: Accent color (eyes, markings)
Color Slot 3: Highlight color
Color Slot 4: Shadow color
Color Slot 5: Detail color (nose, paws, etc.)
Color Slot 6–7: Reserved for special features
```

**Variant Palette Mappings:**

| Variant | Palette Transformation | Visual Effect |
|---------|----------------------|---------------|
| Normal | Base palette (no change) | Standard species colors |
| Spotted | Base + spotted overlay pattern | Random spots in accent color on body |
| Melanistic | All body slots → dark/black tones; eyes remain vivid | Pure black/dark body with bright eyes |
| Albino | All body slots → white/cream; eyes → pink/red | Pure white with pink accents |
| Golden | All body slots → gold/amber tones; highlight → bright gold | Gold shimmer, warm glow |
| Shiny | Animated color cycle across all slots (6-frame loop) | Rainbow shimmer, constantly shifting colors |

**Example — Chicken Palettes:**

| Slot | Normal | Spotted | Melanistic | Albino | Golden | Shiny |
|------|--------|---------|-----------|--------|--------|-------|
| Primary | `#F5D442` | `#F5D442` | `#2C2C2C` | `#FAFAFA` | `#FFD700` | cycle |
| Secondary | `#E8C83A` | `#E8C83A` | `#1A1A1A` | `#F0F0F0` | `#DAA520` | cycle |
| Accent | `#FF6B35` | `#FF6B35` | `#FF4444` | `#FF9999` | `#FF8C00` | cycle |
| Highlight | `#FFFDE7` | `#FFFDE7` | `#444444` | `#FFFFFF` | `#FFEC8B` | cycle |
| Shadow | `#C4A030` | `#C4A030` | `#0D0D0D` | `#D0D0D0` | `#B8860B` | cycle |
| Detail | `#E55A2B` | `#E55A2B` | `#CC3333` | `#FFB6C1` | `#CD853F` | cycle |
| Spot Pattern | — | `#8B4513` (brown spots) | — | — | — | — |

---

## 2. Color System

### 2.1 Grade Colors

| Grade | Main | HEX | Text | Glow BG | Usage |
|-------|------|-----|------|---------|-------|
| Common | Gray | `#A0A0A0` | `#666666` | none | Name border, star icons |
| Uncommon | Green | `#4CAF50` | `#2E7D32` | `#4CAF5020` | Name border, stars |
| Rare | Blue | `#2196F3` | `#1565C0` | `#2196F320` | Name border, stars, particles |
| Epic | Purple | `#9C27B0` | `#6A1B9A` | `#9C27B020` | Name border, stars, aura |
| Legendary | Gold | `#FFD700` | `#F57F17` | `#FFD70030` | Name border, stars, gold particles |

### 2.2 Color Variant Badge Colors

| Variant | Badge Color | Badge BG | Border Glow |
|---------|------------|----------|-------------|
| Normal | (no badge) | — | none |
| Spotted | `#8B4513` (brown) | `#8B451320` | subtle brown |
| Melanistic | `#1A1A1A` (black) | `#1A1A1A20` | dark shadow |
| Albino | `#FAFAFA` (white) | `#FF999920` | soft pink |
| Golden | `#FFD700` (gold) | `#FFD70030` | gold shimmer |
| Shiny | rainbow cycle | `#FF00FF20` | rainbow glow |

### 2.3 UI Color Palette

```
── Primary ──
Primary:        #FF6B35  (warm orange — main CTA)
Primary Dark:   #E55A2B  (pressed state)
Primary Light:  #FF8F65  (hover/disabled)

── Secondary ──
Secondary:      #4ECDC4  (mint — secondary actions)
Secondary Dark: #3BA99F

── Background ──
BG Main:        #FFF8E7  (warm cream)
BG Card:        #FFFFFF  (cards/popups)
BG Dark:        #2C1810  (night mode background)

── Text ──
Text Primary:   #3C2415  (dark brown)
Text Secondary: #8B7355  (light brown)
Text Disabled:  #C4B5A0  (disabled)
Text On Primary:#FFFFFF  (white on buttons)

── Status ──
Success:        #4CAF50
Warning:        #FF9800
Error:          #F44336
Info:           #2196F3

── Game Specific ──
Gold:           #FFD700  (gold currency)
Gem:            #E040FB  (gem currency)
Stamina:        #FF5722
Happiness:      #FFEB3B
Bond:           #E91E63
```

### 2.4 Farm Background Colors (Time-of-Day)

| Time | Sky Gradient | Grass | Atmosphere |
|------|-------------|-------|-----------|
| Dawn (06–10) | `#87CEEB` → `#E0F7FA` | `#66BB6A` | Fresh, dewy |
| Day (10–16) | `#42A5F5` → `#90CAF9` | `#4CAF50` | Bright, lively |
| Dusk (16–20) | `#FF8A65` → `#FFB74D` | `#558B2F` | Warm sunset |
| Night (20–06) | `#1A237E` → `#283593` | `#2E7D32` | Stars twinkle |

---

## 3. Typography

### 3.1 Pixel Font (In-Game)

**Primary**: Custom "Ranch Legends Sans" pixel font
- Latin/numbers: 8×8 pixel bitmap
- Rendering: nearest-neighbor, no smoothing

**Fallback**: "Galmuri11" (open-source pixel font, SIL OFL license)

**IMPORTANT — Font Usage Policy:**
- Pixel font used for **decorative headers and game UI labels ONLY** (animal names, grade text, currency, timers, buttons)
- **SF Pro (system font)** used for ALL body text, descriptions, notifications, settings, and CJK text
- Reason: CJK characters (JP/KR/CN) require system font for proper rendering and readability at small sizes
- Pixel font does NOT support CJK — all CJK text falls through to SF Pro automatically

### 3.2 System Font (OS-Level UI)

Settings, notifications, popups, and system dialogs use iOS system font:

| Style | Font | Size | Weight | Usage |
|-------|------|------|--------|-------|
| Large Title | SF Pro Display | 34pt | Bold | Screen titles |
| Title | SF Pro Display | 28pt | Bold | Section headers |
| Headline | SF Pro Text | 17pt | Semibold | Card titles |
| Body | SF Pro Text | 17pt | Regular | Body text |
| Subhead | SF Pro Text | 15pt | Regular | Subtitles, descriptions |
| Caption | SF Pro Text | 12pt | Regular | Timestamps, small labels |

### 3.3 Pixel Font Size Guide

| Usage | Size | Example |
|-------|------|---------|
| Animal name | 11px | "Clucky", "Mooncat" |
| Grade text | 9px | "★★★ Rare" |
| Currency value | 14px Bold | "1,250G" |
| Stat value | 11px | "Happiness: 82" |
| Timer | 14px | "1:23:45" |
| Button label | 14px Bold | "Start Breed!" |
| Notification | 11px | "Breeding complete!" |

### 3.4 Localization Text Length Guidelines

Auto-layout must handle variable text lengths across languages:

**Supported Languages (5):** English (default), Korean, Japanese, Chinese (Simplified), Spanish

| Language | Avg Length vs English | Notes |
|----------|---------------------|-------|
| English | Baseline (1.0×) | Default |
| Spanish | +15% longer | Test all labels in Spanish for overflow |
| Korean | Similar or shorter | Requires SF Pro for body text |
| Japanese | Similar (taller line height) | Requires SF Pro for body text |
| Chinese (Simplified) | Shorter (wider characters) | Requires SF Pro for body text |

**Rules:**
- Never use fixed-width text containers — always use auto-layout
- Test all strings in German (longest) during development
- Use `minimumScaleFactor` for labels that might overflow
- Animal names: max 20 characters (English), localized names can vary

---

## 4. Icon System

### 4.1 Tab Bar Icons

All tab bar icons are pixel-style, 16×16px source, displayed at 25×25pt.

| Tab | Icon | Inactive | Active |
|-----|------|----------|--------|
| Farm | Pixel house | `#8B7355` | `#FF6B35` |
| Breed | DNA helix / heart | `#8B7355` | `#FF6B35` |
| Book | Open book | `#8B7355` | `#FF6B35` |
| Market | Building / gavel | `#8B7355` | `#FF6B35` |
| Shop | Shopping bag | `#8B7355` | `#FF6B35` |

### 4.2 Stat Icons

| Stat | Icon | Color |
|------|------|-------|
| Happiness | 😊 Smiley | `#FFEB3B` |
| Stamina | ⚡ Lightning | `#FF5722` |
| Bond | 💕 Hearts | `#E91E63` |
| Gold | 🪙 Coin | `#FFD700` |
| Gems | 💎 Diamond | `#E040FB` |
| Level | ⭐ Star | `#FF9800` |

### 4.3 Grade Stars

```
Common:    ★         (gray)
Uncommon:  ★★        (green)
Rare:      ★★★       (blue)
Epic:      ★★★★      (purple)
Legendary: ★★★★★     (gold, sparkle animation)
```

### 4.4 Size Tier Badges

Displayed as small indicator on animal cards:

| Size | Badge | Visual |
|------|-------|--------|
| Tiny | `T` | 6px circle, gray |
| Small | `S` | 6px circle, green |
| Medium | `M` | 6px circle, blue |
| Large | `L` | 6px circle, purple |
| Giant | `G` | 6px circle, gold, pulse animation |

### 4.5 Variant Badges

Displayed as colored dot or border on animal cards:

| Variant | Badge Style |
|---------|------------|
| Normal | No badge |
| Spotted | Brown dot + "Spotted" text label |
| Melanistic | Dark dot + subtle dark border |
| Albino | White dot with pink outline |
| Golden | Gold dot with shimmer animation |
| Shiny | Rainbow dot with color cycling |

---

## 5. Layout Standards

### 5.1 Safe Area & Spacing

| Property | Value |
|----------|-------|
| Safe Area | iOS standard (Dynamic Island, Home Indicator) |
| Screen horizontal padding | 16pt |
| Card gap | 12pt |
| Card internal padding | 16pt |
| Section gap | 24pt |
| Tab bar height | 49pt + Safe Area bottom |

### 5.2 Farm Screen Layout

```
┌─ Safe Area Top ────────────────────────────────┐
│ [Status Bar: 48pt]                              │
│   Settings (left 16pt)    Currency (right 16pt) │
├─────────────────────────────────────────────────┤
│                                                 │
│  [Farm Area: full height - statusbar - tabbar]  │
│  SpriteKit SKView                               │
│  Renders: animals, background, effects          │
│                                                 │
│  Tile grid: 16×16pt base tiles                  │
│  Animal placement: free coordinates (no snap)   │
│  Animals scale by Size tier within farm view    │
│                                                 │
├─────────────────────────────────────────────────┤
│ [Tab Bar: 49pt + Safe Area Bottom]              │
└─────────────────────────────────────────────────┘
```

### 5.3 Card Component

**Marketplace / Collection List Cards:**
```
┌──────────────────────────────────────┐
│ Height: auto (content-driven)        │
│ Corner radius: 12pt                  │
│ Shadow: 0 2pt 8pt rgba(0,0,0,0.1)  │
│ Background: #FFFFFF                  │
│ Border: 1pt #E0E0E0                 │
│ (Epic/Legendary: grade-colored border)│
│ Internal padding: 16pt              │
│ Sprite: left-aligned, 48×48pt       │
│ Text: 12pt right of sprite          │
│ Variant badge: top-right of sprite  │
│ Size badge: bottom-right of sprite  │
└──────────────────────────────────────┘
```

### 5.4 Button Styles

| Type | Height | Radius | Background | Text |
|------|--------|--------|------------|------|
| Primary CTA | 52pt | 12pt | `#FF6B35` | White, 16pt Bold |
| Secondary | 44pt | 10pt | `#4ECDC4` | White, 15pt Semibold |
| Text | 36pt | none | Transparent | `#FF6B35`, 15pt |
| Destructive | 44pt | 10pt | `#F44336` | White, 15pt Semibold |
| Disabled | (original) | (original) | `#E0E0E0` | `#A0A0A0` |
| Rewarded Ad | 48pt | 10pt | `#4CAF50` | White, 14pt Bold + 📺 icon |

### 5.5 Popup / Modal

```
┌──────────────────────────────────┐
│ Overlay: #00000060               │
│                                  │
│   ┌──────────────────────┐       │
│   │ Modal card            │       │
│   │ BG: #FFFFFF           │       │
│   │ Radius: 16pt          │       │
│   │ Padding: 24pt         │       │
│   │ Max width: screen-48pt│       │
│   │ Animation: slide up   │       │
│   └──────────────────────┘       │
│                                  │
└──────────────────────────────────┘
```

---

## 6. iOS HIG Compliance

### 6.1 Required

| Requirement | Implementation |
|------------|----------------|
| Safe Area | Respect Dynamic Island + Home Indicator |
| Dark Mode | v1.0: Light mode only (night is in-game time). v1.1: System dark mode |
| Dynamic Type | System UI text supports Dynamic Type. Pixel font uses fixed sizes |
| Accessibility | VoiceOver labels for all interactive elements (animal names, grades, stats, buttons) |
| Color Contrast | Minimum 4.5:1 ratio for all text |
| Touch Target | Minimum 44×44pt for all tappable elements |
| Back Gesture | Left-edge swipe → back (UINavigationController default) |
| In-App Purchase | StoreKit 2, price display, Restore Purchases button visible in Settings |
| Notification Permission | Pre-permission explanation popup before system prompt |
| App Tracking | ATT prompt before initializing AdMob (iOS 14.5+) |

### 6.2 App Store Review Compliance

| Concern | Mitigation |
|---------|-----------|
| Gacha / loot box rules | Breeding probabilities displayed transparently in Breeding Lab before starting |
| Minor protection | Parental controls via Ask to Buy support |
| Privacy | Minimal data collection, Privacy Nutrition Label completed |
| In-game economy | All marketplace transactions use in-game gold only, no real-money trading |
| Ad behavior | Rewarded ads are always opt-in; interstitials have clear close button and frequency caps |
| Localization | App fully functional in all supported languages |

---

## 7. Effects & Particles

### 7.1 Particle System (SpriteKit SKEmitterNode)

| Effect | Usage | Particle | Lifetime |
|--------|-------|----------|----------|
| Hearts | Pet interaction, breeding | ♥ pixel (4×4px, pink→red) | 1.5s |
| Stars | Legendary grade, rewards | ★ pixel (2×2px, gold) | 2s |
| XP Float | Level up | "+N" text (11px, yellow) | 1s, float up |
| Gold Coins | Sale, auction | Coin pixel (4×4px, gold) | 1s |
| Egg Burst | Hatching | Shell fragments (3×3px, white) | 0.5s radial |
| Grade Aura | Epic/Legendary idle | Circular glow (grade color) | Loop |
| Variant Shimmer | Golden variant idle | Gold sparkle dots (2×2px) | Loop |
| Rainbow Cycle | Shiny variant idle | Color-shifting outline | Loop, 2s cycle |

### 7.2 Screen Transitions

| Transition | Style | Duration |
|-----------|-------|----------|
| Tab switch | Cross-fade | 0.2s |
| Screen push | Right→left slide (iOS default) | 0.3s |
| Popup appear | Bottom→up slide + fade | 0.25s |
| Hatch reveal | Custom: screen shake → burst → fade in | 2s |
| Legendary hatch | Screen gold flash → explosion → gold rain | 3s |
| Variant reveal | Additional overlay animation after species reveal | 1s |

---

## 8. Asset Inventory (MVP)

### 8.1 Animal Sprites
- ~45 base species × 5 size tiers = 225 sprite sheets
- Each sheet: Idle(4) + Walk(4) + Eat(3) + Happy(3) + Sleep(2) = 16 frames
- Color variants handled via runtime palette swap (no extra sheets needed)
- @2x and @3x variants for Retina displays

### 8.2 Environment Tiles
- Grass: 4 variations
- Flowers: 6 types
- Trees: 3 types
- Fences: straight, corner, gate
- Water: 2-frame animated
- Buildings: Breeding Lab, Shop exterior

### 8.3 UI Assets
- Tab bar icons: 5 × active/inactive states
- Grade star icons: 5 grades
- Currency icons: Gold, Gem
- Stat icons: Happiness, Stamina, Bond
- Size badges: T, S, M, L, G
- Variant badges: Spotted, Melanistic, Albino, Golden, Shiny
- Button backgrounds: Primary, Secondary, pixel-border style
- Card backgrounds
- Egg sprites: 5 grade variations, 6-frame hatch animation each
- Item icons: ~30 unique items

### 8.4 Sound Assets
- BGM: Farm theme loop (8-bit style) — day and night variants
- SFX: Touch, feed, play, pet, breed start, egg appear, hatch crack, grade fanfares (5 grades), variant reveal chime, gold earned, purchase, bid, level up, milestone, ad reward claim
- Total estimated: ~25 unique SFX
