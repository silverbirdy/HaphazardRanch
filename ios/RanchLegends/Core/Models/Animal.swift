import Foundation

// MARK: - Enums

enum AnimalGrade: String, Codable, CaseIterable, Comparable {
    case common
    case uncommon
    case rare
    case epic
    case legendary

    var displayName: String {
        rawValue.capitalized
    }

    var stars: Int {
        switch self {
        case .common: return 1
        case .uncommon: return 2
        case .rare: return 3
        case .epic: return 4
        case .legendary: return 5
        }
    }

    var basePrice: Int {
        switch self {
        case .common: return 100
        case .uncommon: return 500
        case .rare: return 2000
        case .epic: return 8000
        case .legendary: return 35000
        }
    }

    var instantSellPrice: Int {
        switch self {
        case .common: return 60
        case .uncommon: return 300
        case .rare: return 1200
        case .epic: return 5000
        case .legendary: return 20000
        }
    }

    var breedFee: Int {
        switch self {
        case .common: return 50
        case .uncommon: return 150
        case .rare: return 500
        case .epic: return 1500
        case .legendary: return 5000
        }
    }

    /// Breeding time in seconds
    var breedingTime: TimeInterval {
        switch self {
        case .common: return 180
        case .uncommon: return 600
        case .rare: return 1800
        case .epic: return 3600
        case .legendary: return 7200
        }
    }

    /// Hatch time in seconds
    var hatchTime: TimeInterval {
        switch self {
        case .common: return 120
        case .uncommon: return 300
        case .rare: return 900
        case .epic: return 1800
        case .legendary: return 3600
        }
    }

    /// Cooldown time in seconds
    var cooldownTime: TimeInterval {
        switch self {
        case .common: return 900
        case .uncommon: return 1800
        case .rare: return 3600
        case .epic: return 7200
        case .legendary: return 14400
        }
    }

    private var sortOrder: Int {
        switch self {
        case .common: return 0
        case .uncommon: return 1
        case .rare: return 2
        case .epic: return 3
        case .legendary: return 4
        }
    }

    static func < (lhs: AnimalGrade, rhs: AnimalGrade) -> Bool {
        lhs.sortOrder < rhs.sortOrder
    }
}

enum ColorVariant: String, Codable, CaseIterable {
    case normal
    case spotted
    case melanistic
    case albino
    case golden
    case shiny

    var priceMultiplier: Double {
        switch self {
        case .normal: return 1.0
        case .spotted: return 1.3
        case .melanistic: return 1.5
        case .albino: return 2.0
        case .golden: return 3.0
        case .shiny: return 5.0
        }
    }

    /// Base probability without any modifiers
    var baseProbability: Double {
        switch self {
        case .normal: return 0.60
        case .spotted: return 0.15
        case .melanistic: return 0.10
        case .albino: return 0.08
        case .golden: return 0.05
        case .shiny: return 0.02
        }
    }
}

enum SizeTier: String, Codable, CaseIterable {
    case tiny
    case small
    case normal
    case large
    case giant

    var priceMultiplier: Double {
        switch self {
        case .tiny: return 0.7
        case .small: return 0.85
        case .normal: return 1.0
        case .large: return 1.5
        case .giant: return 2.5
        }
    }

    var baseProbability: Double {
        switch self {
        case .tiny: return 0.10
        case .small: return 0.20
        case .normal: return 0.40
        case .large: return 0.20
        case .giant: return 0.10
        }
    }

    var spriteScale: Double {
        switch self {
        case .tiny: return 0.75
        case .small: return 0.875
        case .normal: return 1.0
        case .large: return 1.125
        case .giant: return 1.25
        }
    }
}

enum GrowthStage: String, Codable, CaseIterable {
    case egg
    case baby
    case young
    case adult

    var canBreed: Bool {
        self == .adult
    }
}

enum GeneticPurity: String, Codable {
    case purebred      // 0.8 - 1.0
    case standard      // 0.5 - 0.79
    case hybrid        // 0.3 - 0.49
    case deepHybrid    // < 0.3

    var displayName: String {
        switch self {
        case .purebred: return "Purebred"
        case .standard: return "Standard"
        case .hybrid: return "Hybrid"
        case .deepHybrid: return "Deep Hybrid"
        }
    }

    var itemEffectivenessBonus: Double {
        switch self {
        case .purebred: return 0.10
        case .standard: return 0.0
        case .hybrid: return 0.0
        case .deepHybrid: return 0.0
        }
    }

    var baseStatBonus: Double {
        switch self {
        case .purebred: return 0.0
        case .standard: return 0.0
        case .hybrid: return 0.05
        case .deepHybrid: return 0.10
        }
    }

    var marketPriceBonus: Double {
        switch self {
        case .purebred: return 0.0
        case .standard: return 0.0
        case .hybrid: return 0.05
        case .deepHybrid: return 0.10
        }
    }

    static func from(score: Double) -> GeneticPurity {
        if score >= 0.8 { return .purebred }
        if score >= 0.5 { return .standard }
        if score >= 0.3 { return .hybrid }
        return .deepHybrid
    }
}

enum AnimalFamily: String, Codable, CaseIterable {
    case poultry
    case mammal
    case reptile
    case mythical
    case amphibian
    case aquatic
    case avian
    case canine
    case exotic
    case feline
    case insect
    case prehistoric
    case spirit
}

// MARK: - Animal Struct

struct Animal: Identifiable, Codable, Equatable {
    let id: UUID
    let speciesId: String
    var name: String
    var nickname: String? = nil
    let grade: AnimalGrade
    let size: SizeTier
    let colorVariant: ColorVariant
    var level: Int
    var happiness: Double
    var stamina: Double
    var bond: Double
    var growthStage: GrowthStage
    let parentAId: UUID?
    let parentBId: UUID?
    let itemUsedId: String?
    let generation: Int
    let lineageDepth: Int
    let variantGene: String?
    let purityScore: Double
    var discoveredAt: Date
    var isOnMarketplace: Bool
    var hybridSpriteDef: HybridSpriteDef?

    var geneticPurity: GeneticPurity {
        GeneticPurity.from(score: purityScore)
    }

    var generationTag: String? {
        switch generation {
        case 0: return nil
        case 1: return nil
        case 2: return "Bred"
        case 3: return "Seasoned"
        case 4: return "Veteran"
        case 5: return "Elite"
        case 6: return "Apex"
        default: return nil
        }
    }

    var generationStatBonus: Double {
        switch generation {
        case 0...1: return 0.0
        case 2: return 0.02
        case 3: return 0.03
        case 4: return 0.05
        case 5: return 0.07
        case 6: return 0.10
        default: return 0.10
        }
    }

    var generationValueBonus: Double {
        switch generation {
        case 0: return 0.0
        case 1: return 0.02
        case 2: return 0.05
        case 3: return 0.08
        case 4: return 0.12
        case 5: return 0.15
        case 6: return 0.20
        default: return 0.20
        }
    }

    /// Calculate the sell price using the full price formula
    var sellPrice: Int {
        let base = Double(grade.instantSellPrice)
        let sizeM = size.priceMultiplier
        let colorM = colorVariant.priceMultiplier
        let genM = 1.0 + generationValueBonus
        let hybridM = 1.0 + geneticPurity.marketPriceBonus
        return Int(base * sizeM * colorM * genM * hybridM)
    }

    /// Calculate the market board base price
    var marketPrice: Int {
        let base = Double(grade.basePrice)
        let sizeM = size.priceMultiplier
        let colorM = colorVariant.priceMultiplier
        let genM = 1.0 + generationValueBonus
        let hybridM = 1.0 + geneticPurity.marketPriceBonus
        return Int(base * sizeM * colorM * genM * hybridM)
    }

    static func == (lhs: Animal, rhs: Animal) -> Bool {
        lhs.id == rhs.id
    }
}
