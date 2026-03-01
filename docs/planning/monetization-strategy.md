# Ranch Legends - Ad Monetization Strategy

**Author**: Monetization Strategist
**Date**: 2026-02-22
**Version**: 1.0
**Revenue Model**: AdMob-primary, Free-to-Play (no backend)

---

## Executive Summary

Ranch Legends is a pixel art animal breeding/collection iOS game with **no backend server**. All monetization runs client-side via Google AdMob. This document defines the complete ad strategy: placement map, frequency rules, regional eCPM optimization, player experience safeguards, and revenue projections across three DAU scenarios.

**Core Monetization Principles**:
1. Rewarded ads are the primary revenue driver (~65% of ad revenue)
2. Ads never block core gameplay — always optional or at natural pauses
3. Every ad interaction must deliver clear, tangible value to the player
4. Regional ad load adapts to local eCPM tiers
5. No ad fatigue — strict frequency caps and cool-down periods

---

## 1. Ad Unit Strategy

### 1.1 Rewarded Video Ads (Primary Revenue — ~65% of total)

Rewarded ads are **player-initiated** and deliver the highest eCPM ($10-20 in Tier 1 regions). Every rewarded ad must pass the "fair trade" test: the player should feel they got a good deal.

| # | Placement | Trigger Location | Reward | Daily Cap | Priority |
|---|-----------|-----------------|--------|-----------|----------|
| R1 | Breeding Rare Boost | Breeding Lab — after selecting 2 animals, before tapping "Start Breed" | +10% chance for Rare+ result on this breed | 3/day | **HIGH** |
| R2 | Speed Up Breed Timer | Breeding Lab — active breed progress bar | Skip 30 min of breeding wait time | 4/day | **HIGH** |
| R3 | Instant Egg Hatch | Egg screen — after egg is generated | Instantly hatch the egg (skip 30min-2hr wait) | 2/day | **HIGH** |
| R4 | Extra Daily Item | Shop — daily free gift banner (top of shop screen) | 1x Premium Feed OR 1x Stamina Potion (random) | 1/day | **MEDIUM** |
| R5 | Auction Retry | NPC Auction result screen — when auction ends below expected price | Re-list same animal at NPC auction with +20% starting price (no cooldown) | 2/day | **MEDIUM** |
| R6 | Bestiary Hint Reveal | Bestiary — undiscovered animal entry (silhouette with "?" icon) | Reveal one breeding hint for the selected unknown species | 2/day | **MEDIUM** |
| R7 | Stamina Recovery | Animal Detail — when stamina < 50 (breeding-blocked) | Restore 30 stamina points instantly | 3/day | **MEDIUM** |
| R8 | Gold Bonus on Sale | Instant Sell confirmation popup | +50% gold bonus on this sale | 3/day | **LOW** |
| R9 | Bonus Breed Slot (Temp) | Breeding Lab — when slot is occupied | Unlock a temporary 2nd breeding slot for 4 hours | 1/day | **LOW** |

**Rewarded Ad UX Flow** (standard for all placements):

```
[Player taps ad-enabled button]
    |
    v
[Confirmation Sheet]
"Watch a short video to [reward description]?"
[Watch Ad]  [No Thanks]
    |
    v
[AdMob Rewarded Video plays — 15-30 sec]
    |
    v
[Reward granted with celebratory particle effect]
[Toast: "Rare chance +10% applied!"]
```

**Key Rules**:
- "No Thanks" always works immediately — never nag or re-prompt
- If ad fails to load (no fill), silently hide the ad button for that placement. Never show an error.
- Reward is granted AFTER ad completes (not before). Use AdMob's server-side verification callback even though we're local — validate ad completion via the SDK callback before granting reward.
- Each placement tracks its own daily cap independently. Caps reset at 00:00 local time.

---

### 1.2 Interstitial Ads (Secondary Revenue — ~25% of total)

Interstitial ads play at **natural pause moments** when the player has completed an action and is waiting for the next thing to do. They must NEVER interrupt mid-action.

| # | Placement | Trigger Condition | Frequency Cap | Skip |
|---|-----------|------------------|---------------|------|
| I1 | Post-Breeding Result | After the hatching animation completes and the new animal is revealed (after "Confirm" tap) | Max 1 per 5 minutes global | 5-sec countdown, then skip |
| I2 | Post-Auction Completion | After NPC auction result is shown and player taps "OK" | Max 1 per 5 minutes global | 5-sec countdown, then skip |
| I3 | Session Resume (Cold) | App reopened after 4+ hours of inactivity | Max 1 per session resume | 5-sec countdown, then skip |
| I4 | Post-Tutorial | After tutorial step 7 completion (one-time) | Once ever | 5-sec countdown, then skip |

**Interstitial Rules**:
- **Global cap**: Maximum 1 interstitial per 5 minutes across ALL placements. If I1 fired 3 minutes ago, I2 is suppressed.
- **Session cap**: Maximum 4 interstitials per session (session = app foreground until backgrounded for 30+ seconds)
- **Daily cap**: Maximum 8 interstitials per day
- **Breeding animation protection**: NEVER show an interstitial during egg-cracking animation, grade reveal, or bestiary registration. Wait until the player taps "Confirm" or "OK" on the result screen.
- **First session exemption**: No interstitials during the player's first session (tutorial + first organic play). Let them fall in love with the game first.
- **Premium user exemption**: If "Remove Ads" IAP is purchased (see Section 5), all interstitials are disabled permanently.

**Interstitial UX Flow**:

```
[Natural pause moment reached]
    |
    v
[Check: Global 5-min cooldown passed?]
    |--- No --> Skip, do nothing
    |--- Yes
    v
[Check: Session cap < 4? Daily cap < 8?]
    |--- No --> Skip
    |--- Yes
    v
[Interstitial displays with 5-sec countdown]
[X] button appears after 5 seconds
    |
    v
[Player closes or ad finishes]
[Return to previous screen]
```

---

### 1.3 Banner Ads (Passive Revenue — ~10% of total)

Banner ads run continuously in specific low-friction locations. They generate the lowest eCPM but require zero player action.

| # | Placement | Location | Size | Visibility Rules |
|---|-----------|----------|------|-----------------|
| B1 | Farm Screen | Bottom of farm view, above tab bar | Adaptive Banner (320x50 base) | Always visible on farm |
| B2 | Bestiary List | Bottom of bestiary grid, above tab bar | Adaptive Banner | Visible while browsing bestiary |

**Banner Rules**:
- **Hide during**: Breeding animation, egg hatching animation, NPC auction bidding, any modal/popup, tutorial overlay
- **Show only on**: Farm home screen (idle state), Bestiary list view
- **Never show on**: Breeding Lab (player is making decisions), Shop (conflicts with purchase UI), Animal Detail (player is reading stats), Auction Detail, Settings
- **Adaptive sizing**: Use AdMob Adaptive Banner to auto-size for device width. Minimum 50pt height, maximum 90pt.
- **Tab bar clearance**: Banner sits directly above tab bar with 0pt gap. Farm content area scrolls behind banner.
- **Premium user exemption**: Remove all banners if "Remove Ads" purchased.

**Banner Implementation Notes**:
- Preload banner when entering farm screen. Fade in over 0.3 seconds.
- When transitioning from farm to another tab, banner fades out. Do not carry banner across screens.
- Refresh interval: Use AdMob's auto-refresh (minimum 30 seconds per Google policy).

---

## 2. Global eCPM Strategy

### 2.1 Regional Tier Classification

Ranch Legends targets 5 languages (EN, KO, JA, ZH, ES). Ad strategy adapts by region.

| Tier | Countries | Est. Rewarded eCPM | Est. Interstitial eCPM | Est. Banner eCPM | Strategy |
|------|-----------|-------------------|----------------------|-----------------|----------|
| **Tier 1** | US, JP, KR, AU, CA, UK | $12-20 | $6-12 | $0.50-1.50 | Maximize rewarded + interstitial. Banner as supplement. |
| **Tier 2** | CN (via AdMob CN), ES, DE, FR, BR, MX | $5-10 | $2-5 | $0.20-0.60 | Balance rewarded + interstitial. Slightly more banner exposure. |
| **Tier 3** | SEA (TH, VN, PH, ID), IN, other LatAm | $2-5 | $0.50-2 | $0.05-0.20 | Banner-heavy. Rewarded still available but lower fill rate. |

### 2.2 Regional Ad Load Configuration

| Setting | Tier 1 | Tier 2 | Tier 3 |
|---------|--------|--------|--------|
| Rewarded daily cap (total) | 15/day | 12/day | 10/day |
| Interstitial session cap | 4/session | 3/session | 2/session |
| Interstitial daily cap | 8/day | 6/day | 4/day |
| Interstitial cooldown | 5 min | 7 min | 10 min |
| Banner screens | Farm only | Farm + Bestiary | Farm + Bestiary |
| Session resume interstitial threshold | 4+ hrs | 3+ hrs | 6+ hrs |

**Implementation**: Store tier config as a local JSON file in the app bundle. Determine tier by `Locale.current.region` at launch. No server needed — this is a static mapping.

```swift
// Pseudocode
enum AdTier: String {
    case tier1 // US, JP, KR, AU, CA, UK
    case tier2 // CN, ES, DE, FR, BR, MX
    case tier3 // SEA, IN, other
}

struct AdConfig {
    let rewardedDailyCap: Int
    let interstitialSessionCap: Int
    let interstitialDailyCap: Int
    let interstitialCooldownMinutes: Int
    let bannerScreens: [Screen]
    let sessionResumeThresholdHours: Int
}
```

### 2.3 Mediation Stack

Use **Google AdMob Mediation** as the primary SDK with the following waterfall:

| Priority | Network | Ad Types | Notes |
|----------|---------|----------|-------|
| 1 | **Google AdMob** | All | Primary. Highest fill rate globally. |
| 2 | **Unity Ads** | Rewarded, Interstitial | Strong gaming eCPM, especially JP/KR. |
| 3 | **AppLovin MAX** | Rewarded, Interstitial | Good US/EU eCPM. Bidding-capable. |
| 4 | **Meta Audience Network** | Banner, Interstitial | Good fill rate, decent banner eCPM. |
| 5 | **ironSource** | Rewarded | Strong rewarded ad inventory for games. |

**Bidding vs. Waterfall**: Use **hybrid bidding** (AdMob Open Bidding) where supported. This lets networks compete in real-time, often yielding 10-20% higher eCPM than static waterfall.

**SDK Integration Priority for MVP**: Start with AdMob-only. Add Unity Ads and AppLovin in v1.0.1 after validating baseline metrics. Fewer SDKs = smaller binary + faster launch.

---

## 3. Player Experience Balance

### 3.1 Ad Fatigue Prevention Rules

| Rule | Implementation |
|------|---------------|
| **First Session Shield** | Zero interstitials + zero forced ads for the entire first session (until app is backgrounded for 30+ min). Only rewarded ads are available (opt-in). |
| **Tutorial Shield** | No ads of any type during tutorial steps 1-7. Banner and rewarded become available after tutorial completion. |
| **Breeding Flow Protection** | No interstitials from "Start Breed" tap through hatching animation reveal. The moment from breed initiation to seeing the new animal must be uninterrupted. |
| **Emotional Moment Protection** | No interstitials immediately after Legendary/Epic reveal (let the player enjoy the dopamine hit for at least 30 seconds). Interstitial only fires after the player taps "Confirm". |
| **Rage Quit Prevention** | If a player watches 3 rewarded ads in 10 minutes, show a soft cooldown: "Take a break! More rewards available in [X] minutes." This prevents ad-grinding frustration. |
| **Session Length Guard** | If session < 2 minutes, suppress all interstitials. The player is likely just checking a timer — don't punish quick check-ins. |
| **Consecutive Interstitial Block** | Never show 2 interstitials within the same user flow (e.g., breed result → auction → back to farm should never have 2 interstitials even if both triggers fire). |

### 3.2 Rewarded Ad Philosophy

Every rewarded ad must follow the **"Gift, Not Gate"** principle:

| Principle | Description |
|-----------|-------------|
| **Always Optional** | The player can ALWAYS proceed without watching. No feature is locked behind ads. |
| **Clear Value Exchange** | Before watching, the player sees exactly what they'll get. No mystery rewards. |
| **Tangible Impact** | The reward must meaningfully affect gameplay. +10% rare chance or 30 min time skip — not 5 gold coins. |
| **No Punishment for Skipping** | Never penalize players who don't watch ads. No "you missed out!" messaging. |
| **Consistent Availability** | If the ad button is visible, it should work. Preload ads aggressively. If no fill, hide the button entirely. |

### 3.3 Soft Launch A/B Test Plan

Before global launch, run a **2-week soft launch** in a single Tier 1 market (recommended: Australia or Canada) with the following test matrix:

| Test | Variant A (Control) | Variant B | Metric |
|------|---------------------|-----------|--------|
| Interstitial frequency | 5-min cooldown | 8-min cooldown | D7 retention, sessions/day, revenue/DAU |
| Rewarded ad cap | 15/day total | 20/day total | Rewarded completion rate, session length |
| Banner presence | Farm only | Farm + Bestiary | Banner eCPM, session length impact |
| Post-breed interstitial | Enabled | Disabled | D1 retention, breeding frequency |
| Breed boost value | +10% rare chance | +15% rare chance | Rewarded ad engagement rate |

**Success Criteria for Global Launch**:
- D1 retention >= 35% (both variants)
- Rewarded ad completion rate >= 70%
- Average session length impact from ads: < -5% vs no-ads baseline
- Daily ARPDAU >= $0.04 (Tier 1 market)

---

## 4. Revenue Projections

### 4.1 Assumptions

| Metric | Conservative | Moderate | Aggressive |
|--------|-------------|----------|------------|
| DAU | 10,000 | 100,000 | 1,000,000 |
| Rewarded ads/user/day | 2.5 | 3.0 | 3.5 |
| Rewarded completion rate | 70% | 75% | 80% |
| Interstitials/user/day | 1.5 | 2.0 | 2.5 |
| Banner impressions/user/day | 8 | 10 | 12 |
| Avg rewarded eCPM (blended) | $10 | $12 | $14 |
| Avg interstitial eCPM (blended) | $5 | $7 | $9 |
| Avg banner eCPM (blended) | $0.40 | $0.60 | $0.80 |

### 4.2 Monthly Revenue Estimates

#### Scenario 1: 10K DAU (Launch Phase — Month 1-3)

| Ad Type | Impressions/Day | eCPM | Daily Revenue | Monthly Revenue |
|---------|----------------|------|---------------|-----------------|
| Rewarded | 10K x 2.5 x 0.7 = 17,500 | $10 | $175 | **$5,250** |
| Interstitial | 10K x 1.5 = 15,000 | $5 | $75 | **$2,250** |
| Banner | 10K x 8 = 80,000 | $0.40 | $32 | **$960** |
| **Total** | | | **$282/day** | **$8,460/month** |

**ARPDAU**: $0.028

#### Scenario 2: 100K DAU (Growth Phase — Month 4-8)

| Ad Type | Impressions/Day | eCPM | Daily Revenue | Monthly Revenue |
|---------|----------------|------|---------------|-----------------|
| Rewarded | 100K x 3.0 x 0.75 = 225,000 | $12 | $2,700 | **$81,000** |
| Interstitial | 100K x 2.0 = 200,000 | $7 | $1,400 | **$42,000** |
| Banner | 100K x 10 = 1,000,000 | $0.60 | $600 | **$18,000** |
| **Total** | | | **$4,700/day** | **$141,000/month** |

**ARPDAU**: $0.047

#### Scenario 3: 1M DAU (Scale Phase — Month 9-12+)

| Ad Type | Impressions/Day | eCPM | Daily Revenue | Monthly Revenue |
|---------|----------------|------|---------------|-----------------|
| Rewarded | 1M x 3.5 x 0.8 = 2,800,000 | $14 | $39,200 | **$1,176,000** |
| Interstitial | 1M x 2.5 = 2,500,000 | $9 | $22,500 | **$675,000** |
| Banner | 1M x 12 = 12,000,000 | $0.80 | $9,600 | **$288,000** |
| **Total** | | | **$71,300/day** | **$2,139,000/month** |

**ARPDAU**: $0.071

### 4.3 Revenue by Regional Tier (100K DAU scenario)

| Tier | DAU Split | Est. ARPDAU | Daily Revenue | Monthly Revenue |
|------|-----------|-------------|---------------|-----------------|
| Tier 1 (US, JP, KR) | 40% (40K) | $0.07 | $2,800 | $84,000 |
| Tier 2 (CN, ES, BR) | 35% (35K) | $0.04 | $1,400 | $42,000 |
| Tier 3 (SEA, other) | 25% (25K) | $0.02 | $500 | $15,000 |
| **Blended Total** | 100K | **$0.047** | **$4,700** | **$141,000** |

### 4.4 Key Metrics Dashboard

Track these metrics daily via Firebase Analytics + AdMob reporting:

| Metric | Target | Red Flag |
|--------|--------|----------|
| **ARPDAU** | >= $0.04 (Tier 1) | < $0.02 |
| **Rewarded eCPM** | >= $10 (Tier 1) | < $6 |
| **Rewarded Completion Rate** | >= 70% | < 55% |
| **Rewarded Ads / User / Day** | >= 2.5 | < 1.5 |
| **Interstitial eCPM** | >= $5 (Tier 1) | < $3 |
| **Ad Fill Rate** | >= 95% | < 85% |
| **D1 Retention (ad vs no-ad cohort)** | Delta < 3% | Delta > 5% |
| **Session Length** | >= 12 min | < 8 min (may indicate ad fatigue) |
| **Sessions / Day** | >= 3 | < 2 |
| **Breed-to-Ad Conversion** | >= 40% of breeds trigger R1 | < 25% |

---

## 5. Future IAP Expansion (v2.0)

While v1.0 is AdMob-only, design the following IAP hooks for v2.0. These must NOT break the free-to-play economy — ads remain viable for all players.

### 5.1 Remove Ads ($4.99 — One-Time Purchase)

| Feature | Detail |
|---------|--------|
| What it removes | All interstitial ads + all banner ads. Permanently. |
| What it keeps | Rewarded ads remain available (opt-in). Players WANT to watch these for rewards. |
| Revenue impact | ~15% of interstitial + banner revenue lost per purchaser, but LTV of IAP purchasers is typically 5-10x ad-only users. |
| Placement | Settings screen + occasional soft prompt after 20th interstitial ("Tired of interruptions? Remove ads forever for $4.99") |

### 5.2 Cosmetic-Only IAP (No Pay-to-Win)

| Item | Price | Description |
|------|-------|-------------|
| **Color Variants** | $1.99 each | Alternate color palettes for owned species (Albino, Golden, Shiny). Purely visual. |
| **Farm Themes** | $2.99 each | Seasonal farm backgrounds (Cherry Blossom, Snowy, Spooky, Tropical). |
| **Breeding Lab Skins** | $1.99 each | Custom lab visual themes. |
| **Name Tags** | $0.99 | Custom colored name tags for animals. |
| **Egg Cosmetics** | $1.99 | Fancy egg designs (does not affect hatch result). |

### 5.3 Breeding Pass (Monthly Subscription — $4.99/month)

| Free Tier | Premium Tier ($4.99/month) |
|-----------|---------------------------|
| Daily login reward (50G) | Daily login reward (200G + random item) |
| 1 free bestiary hint/week | 1 free bestiary hint/day |
| Standard breeding speeds | -25% breeding time reduction |
| Standard ad experience | All interstitials + banners removed |
| — | Exclusive monthly color variant |
| — | +1 permanent breeding slot |
| — | Priority: season event early access |

**Cancellation**: Reverts to free tier immediately. No "leftover days" — month must be completed.

### 5.4 Economy Safeguards

| Rule | Reason |
|------|--------|
| No IAP currency (no gems/diamonds in v1.0) | Prevents inflation, keeps economy simple |
| No "buy gold" option | Gold must be earned through gameplay. IAP = cosmetics + convenience only. |
| Rewarded ads always available | Even if a player buys Remove Ads, they can still watch rewarded ads for gameplay benefits. No player is disadvantaged. |
| All species obtainable without spending | Collection completion must be achievable F2P. IAP accelerates but never gates. |
| Breeding Pass does NOT increase rare chances | Pay-to-win would destroy the breeding excitement. Time savings only. |

---

## 6. AdMob Technical Implementation Notes

### 6.1 SDK Integration Checklist

| Component | Detail |
|-----------|--------|
| SDK | Google Mobile Ads SDK (latest, iOS 16+) |
| App ID | Register in AdMob console per app |
| Ad Unit IDs | Separate ID per placement (R1-R9, I1-I4, B1-B2) |
| ATT Prompt | Present App Tracking Transparency prompt after tutorial completion (not on first launch — let player engage first) |
| SKAdNetwork | Configure all mediation network SKAdNetwork IDs in Info.plist |
| GDPR/CCPA | Use Google UMP SDK for consent. Show consent form for EU/CA users on first launch. |
| COPPA | Not applicable — target age 18+. No COPPA flag needed. |

### 6.2 Ad Preloading Strategy

```
App Launch
    |
    v
[Preload 1 Rewarded Ad + 1 Interstitial Ad]
    |
    v
[On Farm Screen Load]
    |
    v
[Load Banner Ad for farm]
[Preload next Rewarded Ad in background]
    |
    v
[After any ad display]
    |
    v
[Immediately preload replacement ad of same type]
```

- Keep 1 rewarded and 1 interstitial ad preloaded at all times.
- If preload fails (no fill), retry after 60 seconds with exponential backoff (60s → 120s → 240s → max 600s).
- On screen transition, do NOT dismiss preloaded ads — they persist in memory.

### 6.3 Offline / No-Network Handling

Since Ranch Legends is fully local:
- If no network → all ad buttons hidden. Game functions normally without ads.
- When network restores → preload ads and show buttons again.
- Never show "watch ad" buttons that lead to errors. Check ad availability before showing UI.

### 6.4 Analytics Events to Log

| Event | Parameters | Purpose |
|-------|-----------|---------|
| `ad_rewarded_offered` | placement_id, screen | Track how often we show the option |
| `ad_rewarded_started` | placement_id | Player tapped "Watch Ad" |
| `ad_rewarded_completed` | placement_id, reward_type | Player finished watching |
| `ad_rewarded_skipped` | placement_id | Player tapped "No Thanks" |
| `ad_interstitial_shown` | placement_id, trigger | Interstitial displayed |
| `ad_interstitial_closed` | placement_id, watch_duration_sec | Player closed interstitial |
| `ad_banner_impression` | placement_id, screen | Banner visible |
| `ad_banner_clicked` | placement_id | Banner tapped |
| `ad_no_fill` | ad_type, placement_id | No ad available |
| `ad_revenue` | ad_type, value_usd, network | AdMob impression-level revenue (ILRD) |

---

## 7. Ad Placement Visual Map

### 7.1 Farm Screen (Home)

```
+---------------------------------------+
| [Settings]          Gold: 1,250G  D:12|
|                                       |
|     [Animals roaming - pixel art]     |
|                                       |
|   NO ADS IN THIS AREA                |
|   (pure gameplay zone)                |
|                                       |
|                                       |
+---------------------------------------+
| [B1: Adaptive Banner Ad]             |  <-- Banner (always visible on farm)
+---------------------------------------+
| Farm | Breed | Book | Auction | Shop  |
+---------------------------------------+
```

### 7.2 Breeding Lab

```
+---------------------------------------+
|  [Back]        Breeding Lab           |
|                                       |
|  [Slot 1]    <3    [Slot 2]          |
|                                       |
|  Expected Results:                    |
|  Common 50% | Uncommon 25% | ...      |
|                                       |
|  [R1: Watch Ad for +10% Rare Boost]  |  <-- Rewarded (optional)
|                                       |
|  [Start Breed!]                       |
|                                       |
|  Active Breed:                        |
|  Coco x Luna [====75%] 30 min left   |
|  [R2: Watch Ad to Skip 30 min]       |  <-- Rewarded (optional)
+---------------------------------------+
```

### 7.3 Egg / Hatching Screen

```
+---------------------------------------+
|        An egg appeared!               |
|                                       |
|            [Egg sprite]               |
|                                       |
|     Hatching in: 1h 23min             |
|     [========------] 62%             |
|                                       |
|  [Set Alarm]  [R3: Watch Ad to Hatch]|  <-- Rewarded (optional)
+---------------------------------------+

--- After hatching animation completes ---

+---------------------------------------+
|     Rare! Moonlight Cat               |
|     [New animal sprite]               |
|     Registered in Bestiary!           |
|                                       |
|     [OK]  [View Bestiary]             |
+---------------------------------------+
         |
         v  (Player taps OK)
+---------------------------------------+
|  [I1: Interstitial Ad]               |  <-- Natural pause moment
+---------------------------------------+
```

### 7.4 Bestiary

```
+---------------------------------------+
|  Bestiary     Progress: 24%           |
|  [All][Poultry][Mammal][Mythical]     |
|                                       |
|  [Chicken] [MoonCat] [???]  [???]    |
|  [JindoDog] [???]   [Fox]  [???]    |
|                                       |
|  Tap on [???] silhouette:             |
|  +-------------------------------+   |
|  | Unknown Species  Grade: ***   |   |
|  | [R6: Watch Ad for Hint]       |   |  <-- Rewarded
|  +-------------------------------+   |
|                                       |
+---------------------------------------+
| [B2: Adaptive Banner Ad]             |  <-- Banner
+---------------------------------------+
```

### 7.5 NPC Auction Result

```
+---------------------------------------+
|  Auction Complete!                    |
|                                       |
|  Moonlight Cat sold for 3,500G       |
|  Commission: -175G                    |
|  You received: 3,325G                |
|                                       |
|  [R5: Watch Ad to Re-list +20%]     |  <-- Rewarded (if price was low)
|  [OK]                                 |
+---------------------------------------+
         |
         v  (Player taps OK)
+---------------------------------------+
|  [I2: Interstitial Ad]               |  <-- Natural pause
+---------------------------------------+
```

---

## 8. Summary: Revenue Optimization Roadmap

| Phase | Timeline | Action | Expected Impact |
|-------|----------|--------|-----------------|
| **MVP Launch** | Month 0 | AdMob only (rewarded + interstitial + banner). 9 rewarded placements, 4 interstitial triggers, 2 banner spots. | Baseline ARPDAU: $0.02-0.04 |
| **Mediation Add** | Month 1 | Add Unity Ads + AppLovin as mediation partners. Enable Open Bidding. | eCPM +15-25% |
| **A/B Optimize** | Month 1-2 | Soft launch A/B tests on frequency caps, reward values, interstitial cooldowns. | ARPDAU +10-20% from optimized config |
| **Full Mediation** | Month 3 | Add Meta Audience Network + ironSource. Full 5-network waterfall. | Fill rate 98%+, eCPM +10% |
| **Remove Ads IAP** | Month 3 (v1.1) | Introduce $4.99 one-time "Remove Ads" purchase. | New revenue stream, ~5-8% of paying users convert |
| **Cosmetic IAP** | Month 4 (v1.2) | Color variants, farm themes, egg cosmetics. | LTV increase for engaged players |
| **Breeding Pass** | Month 6 (v2.0) | Monthly subscription with ad removal + convenience perks. | Predictable recurring revenue |

---

*This monetization strategy is designed to maximize revenue while preserving the cozy, low-pressure feel that makes Ranch Legends appealing. Ads should feel like a helpful part of the experience — never a punishment for playing free.*
