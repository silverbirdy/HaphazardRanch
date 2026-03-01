import SwiftUI

enum DesignTokens {
    enum Colors {
        // Grade colors — vivid rarity palette
        static let gradeCommon    = Color(hex: 0xA8A8A8)
        static let gradeUncommon  = Color(hex: 0x27AE60)
        static let gradeRare      = Color(hex: 0x2980B9)
        static let gradeEpic      = Color(hex: 0x8E44AD)
        static let gradeLegendary = Color(hex: 0xF39C12)

        // Background / UI surfaces
        static let farmBackground  = Color(hex: 0xFFF8E7)
        static let cardBackground  = Color(hex: 0xFFFDF5)
        static let textPrimary     = Color(hex: 0x3C2415)
        static let textSecondary   = Color(hex: 0x7B5B2A)
        static let accentGold      = Color(hex: 0xF39C12)
        static let accentBrown     = Color(hex: 0x8B4513)

        // Wood / parchment UI theme
        static let woodDark    = Color(hex: 0x3B2410)
        static let woodMid     = Color(hex: 0x6B3F1E)
        static let woodLight   = Color(hex: 0xA0693C)
        static let parchment   = Color(hex: 0xF5E6C8)
        static let parchmentDark = Color(hex: 0xE4CFA0)

        // Family colors — saturated
        static let familyPoultry = Color(hex: 0xE67E22)
        static let familyMammal  = Color(hex: 0xC0392B)
        static let familyReptile = Color(hex: 0x27AE60)
        static let familyMythical = Color(hex: 0x8E44AD)
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
    }

    enum Corner {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
    }
}

// MARK: - AnimalGrade Color Extension

extension AnimalGrade {
    var color: Color {
        switch self {
        case .common: return DesignTokens.Colors.gradeCommon
        case .uncommon: return DesignTokens.Colors.gradeUncommon
        case .rare: return DesignTokens.Colors.gradeRare
        case .epic: return DesignTokens.Colors.gradeEpic
        case .legendary: return DesignTokens.Colors.gradeLegendary
        }
    }
}

// MARK: - AnimalFamily Extensions

extension AnimalFamily {
    var color: Color {
        switch self {
        case .poultry: return DesignTokens.Colors.familyPoultry
        case .mammal: return DesignTokens.Colors.familyMammal
        case .reptile: return DesignTokens.Colors.familyReptile
        case .mythical: return DesignTokens.Colors.familyMythical
        case .avian: return DesignTokens.Colors.familyPoultry
        case .feline, .canine, .amphibian, .aquatic, .exotic, .insect, .prehistoric, .spirit:
            return DesignTokens.Colors.familyMythical
        }
    }

    /// SF Symbol name for contexts requiring Image(systemName:)
    var sfSymbol: String {
        switch self {
        case .poultry:  return "bird"
        case .mammal:   return "pawprint.fill"
        case .reptile:  return "lizard.fill"
        case .mythical: return "sparkles"
        case .avian: return "bird"
        case .feline: return "pawprint.fill"
        case .canine: return "pawprint.fill"
        case .aquatic: return "fish.fill"
        case .amphibian: return "drop.fill"
        case .insect: return "leaf.fill"
        case .prehistoric: return "tortoise.fill"
        case .spirit: return "sparkles"
        case .exotic: return "star.fill"
        }
    }

    var displayName: String {
        rawValue.capitalized
    }
}
