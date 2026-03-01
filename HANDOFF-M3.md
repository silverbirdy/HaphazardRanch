# M3 Handoff: BreedingLab

## Created Files

| File | Path | Description |
|------|------|-------------|
| BreedingCooldownManager | `Core/Managers/BreedingCooldownManager.swift` | Singleton managing per-animal breeding cooldowns via UserDefaults |
| BreedingViewModel | `Core/ViewModels/BreedingViewModel.swift` | @MainActor ObservableObject driving the entire breeding flow |
| BreedingLabView | `Features/Breeding/BreedingLabView.swift` | Main breeding screen with parent slots, item slot, probability preview, progress states |
| AnimalPickerView | `Features/Breeding/AnimalPickerView.swift` | Sheet for selecting a parent animal with search & family filter |
| ItemPickerView | `Features/Breeding/ItemPickerView.swift` | Sheet for selecting a breeding slot item |
| ProbabilityPreviewView | `Features/Breeding/ProbabilityPreviewView.swift` | Shows top-5 outcome probabilities with color-coded bars |
| HatchResultView | `Features/Breeding/HatchResultView.swift` | Full-screen reveal animation with grade-colored background |

## Modified Files

| File | Change |
|------|--------|
| `App/ContentView.swift` | Replaced `BreedingPlaceholderView` with `BreedingLabView`, added `@StateObject breedingViewModel`, injected both environmentObjects |
| `en.lproj/Localizable.strings` | Added 13 `breed_*` keys |
| `ko.lproj/Localizable.strings` | Added 13 `breed_*` keys (Korean) |
| `ja.lproj/Localizable.strings` | Added 13 `breed_*` keys (English fallback) |
| `zh-Hans.lproj/Localizable.strings` | Added 13 `breed_*` keys (English fallback) |
| `es.lproj/Localizable.strings` | Added 13 `breed_*` keys (English fallback) |

## BreedingViewModel State Machine

```
idle ──[startBreeding()]──> breeding ──[timer expires]──> hatching ──[timer expires]──> done
                                                                                         │
                                                                    [collectResult()] <──┘
                                                                         │
                                                                         └──> idle (reset)
```

- **idle**: Parent/item selection, fee display, probability preview
- **breeding**: Timer running for `higherGrade.breedingTime` seconds, BreedingEngine.breed() already called, result stored
- **hatching**: Timer running for `result.grade.hatchTime` seconds, egg bouncing animation
- **done**: Triggers fullScreenCover with HatchResultView
- **collectResult()**: Saves Animal to CoreData, sets cooldowns, marks discovery, resets to idle

## BreedingCooldownManager UserDefaults Keys

- Key pattern: `cooldown_{animal.id.uuidString}`
- Value: `endDate.timeIntervalSince1970` (Double)
- Gold balance key (shared with FarmViewModel): `com.ranchlegends.goldBalance`

## Architecture Decisions

- BreedingViewModel reads/writes goldBalance directly via UserDefaults (same key as FarmViewModel) to avoid circular dependency
- After breeding completes, `farmViewModel.fetchAnimals()` is called to refresh the farm list
- `farmViewModel.goldBalance` is synced after fee deduction
- Cooldown uses UserDefaults instead of CoreData for simplicity (no entity needed)
- Timer interval is 0.5s for smooth progress bar updates

## Known Issues / Deferred to M4+

- **SourceKit diagnostics**: Cross-file type resolution warnings are expected without a full Xcode build; they resolve when compiled
- **Stamina deduction**: Currently checks stamina >= 20 but does not deduct stamina on breed (M4: add stamina cost)
- **Breeding slot item consumption**: Item quantity is not deducted (ItemEntity has no quantity field yet; M4: add inventory quantity tracking)
- **ja/zh-Hans/es localization**: Using English fallback strings; proper translations deferred
- **Ad boost**: `bonusRareChance` parameter is passed as 0; ad reward integration is M5
- **Pity counter persistence**: BreedingEngine.pityCounter resets on app restart (in-memory only)

## M4 Starting Point: Bestiary

The Bestiary screen (`BestiaryPlaceholderView` in ContentView.swift tag 2) should:
1. Read discovered species from BreedingEngine.discoveredSpecies
2. Show all species from SpeciesRegistry grouped by family
3. Undiscovered species shown as silhouettes
4. Tap discovered species to see detail (stats, breeding recipe hints)
