# Milestone 1 Complete — Foundation & Core Engine

## What was built

### Project Structure
```
ios/RanchLegends/
├── App/
│   ├── RanchLegendsApp.swift          — @main entry, CoreData + seed init
│   └── ContentView.swift              — 5-tab TabView shell (Farm/Breed/Bestiary/Auction/Shop)
├── Core/
│   ├── Models/
│   │   ├── Animal.swift               — Animal struct + AnimalGrade, ColorVariant, SizeTier, GrowthStage, GeneticPurity, AnimalFamily enums
│   │   ├── AnimalSpecies.swift        — AnimalSpecies struct + SpeciesRegistry singleton
│   │   ├── Item.swift                 — Item struct + ItemType enum + ItemRegistry singleton
│   │   └── GeneticRecord.swift        — AncestorNode class + GeneticRecord struct
│   ├── Engine/
│   │   ├── BreedingEngine.swift       — Core breeding probability engine with pity system
│   │   └── GeneticsEngine.swift       — Lineage, inheritance, purity, alternate legendary path
│   ├── Persistence/
│   │   ├── CoreDataStack.swift        — Programmatic NSManagedObjectModel (no .xcdatamodeld)
│   │   ├── AnimalEntity+CoreData.swift — AnimalEntity NSManagedObject subclass
│   │   ├── OtherEntities+CoreData.swift — ItemEntity, BreedingRecordEntity, BestiaryEntryEntity
│   │   ├── AnimalRepository.swift     — CRUD for animals
│   │   ├── ItemRepository.swift       — CRUD for items
│   │   └── SeedDataLoader.swift       — First-launch JSON→CoreData loader + starter animal
│   ├── LocalizationManager.swift      — iOS locale detection, 5-language support, EN fallback
│   └── Extensions/                    — (empty, ready for M2)
├── Features/
│   ├── Farm/                          — placeholder
│   ├── Breeding/                      — placeholder
│   ├── Bestiary/                      — placeholder
│   ├── Auction/                       — placeholder
│   ├── Shop/                          — placeholder
│   ├── AnimalDetail/                  — placeholder
│   └── Settings/                      — placeholder
├── Resources/
│   ├── Data/
│   │   ├── animals.json               — 45 base species (Bird 8, Mammal 10, Reptile 6, Aquatic 6, Insect 5, Mythical 10)
│   │   ├── items.json                 — 48 items (Element 9, Fantasy 10, Prehistoric 3, Color 6, Size 4, Utility 13, Premium 5)
│   │   └── combinations.json          — 58 breeding combinations with probability tables
│   └── Localizable/                   — (ready for M2 .strings files)
└── Tests/
    └── EngineTests/
        └── BreedingEngineTests.swift  — 16 test cases for breeding engine
```

### Data Schema (CoreData Entities)

**AnimalEntity**: id(UUID), speciesId(String), name(String), grade(String), size(String), colorVariant(String), level(Int16), happiness(Double), stamina(Double), bond(Double), growthStage(String), parentAId(UUID?), parentBId(UUID?), itemUsedId(String?), generation(Int16), lineageDepth(Int16), variantGene(String?), purityScore(Double), discoveredAt(Date), isOnMarketplace(Bool)

**ItemEntity**: id(String), name(String), itemType(String), element(String?), shopPriceGold(Int32), gemPrice(Int16), isAdDrop(Bool), itemDescription(String), effect(String), quantity(Int32)

**BreedingRecordEntity**: id(UUID), parentAId(UUID), parentBId(UUID), itemUsedId(String?), resultAnimalId(UUID), resultSpeciesId(String), breedingDate(Date)

**BestiaryEntryEntity**: id(UUID), speciesId(String), firstDiscoveredAt(Date?), isUnlocked(Bool)

CoreData uses **programmatic NSManagedObjectModel** (no .xcdatamodeld file required).

### Engine API

**BreedingEngine** (singleton):
```swift
func breed(parentA: Animal, parentB: Animal, item: Item?, bonusRareChance: Double = 0) -> BreedingResult
func getOutcomeTable(parentAId: String, parentBId: String, item: Item?) -> [BreedingOutcome]
func getPossibleOutcomes(parentAId:parentBId:item:) -> [(speciesId, probability, grade)]
func rollColorVariant(parentA: Animal, parentB: Animal, variantItem: Item?) -> ColorVariant
func rollSize(sizeItem: Item?) -> SizeTier
func calculateGeneration(parentA: Animal, parentB: Animal) -> Int
func applyPityModifier(baseChance: Double) -> Double
var pityCounter: Int
```

**GeneticsEngine** (singleton):
```swift
func calculateInheritance(parentA: Animal, parentB: Animal, result: Animal) -> GeneticRecord
func calculatePurityScore(animal: Animal) -> GeneticPurity
func calculateOffspringPurity(parentA: Animal, parentB: Animal, isMutation: Bool) -> Double
func getLineageDepth(animal: Animal) -> Int
func calculateVariantInheritanceProbability(parentA: Animal, parentB: Animal) -> [ColorVariant: Double]
func calculateLineageBonus(animal: Animal) -> Double
func qualifiesForAlternateLegendary(parentA: Animal, parentB: Animal) -> Bool
func alternateLegendaryProbability(parentA: Animal, parentB: Animal) -> Double
func starstoneGenerationBonus(parentA: Animal, parentB: Animal, baseLegendaryChance: Double) -> Double
```

### Key Design Decisions

1. **CoreData (not SwiftData)**: iOS 16.0+ requirement mandates CoreData. Programmatic model avoids .xcdatamodeld dependency.
2. **45 species (not 30)**: Used animal-species.md as canonical source with 6 families (Bird, Mammal, Reptile, Aquatic, Insect, Mythical).
3. **Singleton pattern**: BreedingEngine, GeneticsEngine, SpeciesRegistry, ItemRegistry are singletons for simple global access.
4. **Pity system**: Tracks consecutive same-result breeds. After 5+, +15% bonus to highest grade available.
5. **Color inheritance**: Follows GDD Section 3.3 exactly — one parent non-normal +15%, both same +30%, both different +10% each.
6. **Purity calculation**: Same family = maintain avg, cross family = avg × 0.7, mutation-born = 0.9.

### Known Issues / Deferred

- combinations.json has 58 entries; full 1000-outcome catalog deferred to future expansion
- Enhanced variant species (E01-E45) not yet in animals.json — add in M2 if needed
- Hybrid outcome species (BB01, BM01, etc.) referenced in combinations but not in animals.json as separate species entries — need hybrid species entries for full bestiary
- No .xcodeproj file — must be created in Xcode manually
- Unit tests reference types across files — need Xcode project target configuration to compile

### Next: Milestone 2 Starting Point

- Start with `FarmView.swift` in `Features/Farm/`
- Sprite sheet format: to be confirmed (PNG sprite sheets expected)
- Wire `SeedDataLoader.giveStarterAnimal()` to tutorial flow
- Create hybrid species entries for animals.json (BB01-BB28, BM01-BM80, etc.)
- Add `en.lproj/Localizable.strings` with all UI text keys
