import SwiftUI

struct GeneticProfileView: View {
    let animal: Animal

    @Environment(\.dismiss) private var dismiss

    private let animalRepository = AnimalRepository()
    
    private struct GeneticTraitItem: Identifiable {
        let id = UUID()
        let icon: String
        let color: Color
        let title: String
        let detail: String
    }

    // MARK: - Computed parents for color inheritance

    private var parentA: Animal? {
        guard let id = animal.parentAId else { return nil }
        return animalRepository.fetchById(id: id)
    }

    private var parentB: Animal? {
        guard let id = animal.parentBId else { return nil }
        return animalRepository.fetchById(id: id)
    }

    // MARK: - Purity

    private var purityScore: Double {
        animal.purityScore
    }

    private var purityColor: Color {
        switch animal.geneticPurity {
        case .purebred:   return Color(hex: 0xFFD700)
        case .standard:   return Color(hex: 0x4CAF50)
        case .hybrid:     return Color(hex: 0xFF9800)
        case .deepHybrid: return Color(hex: 0xF44336)
        }
    }

    // MARK: - Grade multiplier for genetic value formula

    private var gradeMultiplier: Double {
        switch animal.grade {
        case .common:    return 1.0
        case .uncommon:  return 2.5
        case .rare:      return 6.0
        case .epic:      return 15.0
        case .legendary: return 40.0
        }
    }

    private var generationBonus: Double {
        1.0 + animal.generationValueBonus
    }

    private var geneticValue: Int {
        Int(gradeMultiplier * 100 * purityScore * generationBonus)
    }
    
    private var traitItems: [GeneticTraitItem] {
        let lm = LocalizationManager.shared
        var traits: [GeneticTraitItem] = []
        
        if animal.colorVariant != .normal {
            let variantName = lm.localized("variant_\(animal.colorVariant.rawValue)")
            traits.append(
                GeneticTraitItem(
                    icon: "paintpalette.fill",
                    color: variantDisplayColor(animal.colorVariant),
                    title: lm.localized("genetic_trait_color"),
                    detail: variantName
                )
            )
        }
        
        if let pA = parentA, pA.colorVariant == animal.colorVariant, animal.colorVariant != .normal {
            traits.append(
                GeneticTraitItem(
                    icon: "person.fill",
                    color: Color(hex: 0x42A5F5),
                    title: lm.localized("genetic_trait_inherited_a"),
                    detail: lm.localized("genetic_trait_inherited_a_desc")
                )
            )
        }
        
        if let pB = parentB, pB.colorVariant == animal.colorVariant, animal.colorVariant != .normal {
            traits.append(
                GeneticTraitItem(
                    icon: "person.fill",
                    color: Color(hex: 0x66BB6A),
                    title: lm.localized("genetic_trait_inherited_b"),
                    detail: lm.localized("genetic_trait_inherited_b_desc")
                )
            )
        }
        
        if animal.generation >= 2 {
            let detail: String
            if let tag = animal.generationTag {
                detail = String(format: lm.localized("genetic_trait_generation_value_tagged"), animal.generation, tag)
            } else {
                detail = String(format: lm.localized("genetic_trait_generation_value"), animal.generation)
            }
            traits.append(
                GeneticTraitItem(
                    icon: "arrow.triangle.branch",
                    color: Color(hex: 0x8E24AA),
                    title: lm.localized("genetic_trait_generation"),
                    detail: detail
                )
            )
        }
        
        switch animal.geneticPurity {
        case .purebred:
            traits.append(
                GeneticTraitItem(
                    icon: "sparkles",
                    color: Color(hex: 0xFFD700),
                    title: lm.localized("genetic_trait_purebred"),
                    detail: lm.localized("genetic_trait_purebred_desc")
                )
            )
        case .deepHybrid:
            traits.append(
                GeneticTraitItem(
                    icon: "atom",
                    color: Color(hex: 0xFF7043),
                    title: lm.localized("genetic_trait_deep_hybrid"),
                    detail: lm.localized("genetic_trait_deep_hybrid_desc")
                )
            )
        case .standard, .hybrid:
            break
        }
        
        return traits
    }

    // MARK: - Body

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Section 1: Family Tree
                    familyTreeSection

                    // Section 2: Genetic Purity
                    puritySection

                    // Section 3: Genetic Traits
                    traitsSection

                    // Section 4: Color Inheritance
                    colorInheritanceSection

                    // Section 5: Genetic Value
                    geneticValueSection

                    Spacer(minLength: 20)
                }
                .padding(.bottom, 20)
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(LocalizationManager.shared.localized("genetic_profile"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color(hex: 0x8B7355))
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Section 1: Family Tree

    private var familyTreeSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(
                title: LocalizationManager.shared.localized("genetic_tree"),
                icon: "tree.fill",
                color: Color(hex: 0x66BB6A)
            )
            .padding(.bottom, 12)

            LineageTreeView(animal: animal)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    // MARK: - Section 2: Genetic Purity

    private var puritySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: LocalizationManager.shared.localized("genetic_purity"),
                icon: "drop.fill",
                color: purityColor
            )

            HStack(spacing: 20) {
                // Circular progress
                ZStack {
                    Circle()
                        .stroke(Color(hex: 0xE0E0E0), lineWidth: 10)
                        .frame(width: 80, height: 80)

                    Circle()
                        .trim(from: 0, to: purityScore)
                        .stroke(purityColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))

                    Text("\(Int(purityScore * 100))%")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: 0x3C2415))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(animal.geneticPurity.displayName)
                        .font(.title3.bold())
                        .foregroundColor(purityColor)

                    Text(purityDescription(animal.geneticPurity))
                        .font(.caption)
                        .foregroundColor(Color(hex: 0x8B7355))
                        .fixedSize(horizontal: false, vertical: true)

                    // Purity score bar
                    ProgressView(value: purityScore)
                        .progressViewStyle(.linear)
                        .tint(purityColor)
                }
            }

            // Purity tiers legend
            let lm = LocalizationManager.shared
            HStack(spacing: 0) {
                purityTierIndicator(label: lm.localized("purity_deep_hybrid"), color: Color(hex: 0xF44336), range: lm.localized("purity_range_deep_hybrid"))
                purityTierIndicator(label: lm.localized("purity_hybrid"), color: Color(hex: 0xFF9800), range: lm.localized("purity_range_hybrid"))
                purityTierIndicator(label: lm.localized("purity_standard"), color: Color(hex: 0x4CAF50), range: lm.localized("purity_range_standard"))
                purityTierIndicator(label: lm.localized("purity_purebred"), color: Color(hex: 0xFFD700), range: lm.localized("purity_range_purebred"))
            }
            .padding(.top, 4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
    }

    private func purityDescription(_ purity: GeneticPurity) -> String {
        switch purity {
        case .purebred:   return LocalizationManager.shared.localized("purity_desc_purebred")
        case .standard:   return LocalizationManager.shared.localized("purity_desc_standard")
        case .hybrid:     return LocalizationManager.shared.localized("purity_desc_hybrid")
        case .deepHybrid: return LocalizationManager.shared.localized("purity_desc_deep_hybrid")
        }
    }

    private func purityTierIndicator(label: String, color: Color, range: String) -> some View {
        VStack(spacing: 2) {
            Rectangle()
                .fill(color)
                .frame(height: 4)
            Text(label)
                .font(.system(size: 8, weight: .medium))
                .foregroundColor(Color(hex: 0x8B7355))
            Text(range)
                .font(.system(size: 7))
                .foregroundColor(Color(hex: 0xA0A0A0))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Section 3: Genetic Traits
    
    private var traitsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(
                title: LocalizationManager.shared.localized("genetic_traits"),
                icon: "sparkles",
                color: Color(hex: 0xFF7043)
            )
            
            if traitItems.isEmpty {
                Text(LocalizationManager.shared.localized("genetic_trait_none"))
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
                    .italic()
            } else {
                ForEach(traitItems) { trait in
                    traitRow(trait: trait)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
    }
    
    private func traitRow(trait: GeneticTraitItem) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: trait.icon)
                .font(.caption.weight(.semibold))
                .foregroundColor(trait.color)
                .frame(width: 18, height: 18)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(trait.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                Text(trait.detail)
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }

    // MARK: - Section 4: Color Inheritance

    private var colorInheritanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: LocalizationManager.shared.localized("genetic_inheritance"),
                icon: "paintpalette.fill",
                color: Color(hex: 0x9C27B0)
            )

            let probs = inheritanceProbabilities()

            // Sorted by probability descending
            let sorted = probs.sorted { $0.value > $1.value }

            ForEach(sorted, id: \.key) { variant, probability in
                variantInheritanceRow(variant: variant, probability: probability)
            }

            // Context note
            if parentA == nil && parentB == nil {
                Text(LocalizationManager.shared.localized("genetic_g1_note"))
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
                    .italic()
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
    }

    private func inheritanceProbabilities() -> [ColorVariant: Double] {
        if let pA = parentA, let pB = parentB {
            // Use actual parents
            return GeneticsEngine.shared.calculateVariantInheritanceProbability(
                parentA: pA, parentB: pB
            )
        }
        // No parents: show base probabilities using this animal as both "virtual parents"
        return GeneticsEngine.shared.calculateVariantInheritanceProbability(
            parentA: animal, parentB: animal
        )
    }

    private func variantInheritanceRow(variant: ColorVariant, probability: Double) -> some View {
        let color = variantDisplayColor(variant)
        let pct = Int(probability * 100)

        return HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 14, height: 14)
                .overlay(Circle().stroke(color.opacity(0.4), lineWidth: 1))

            Text(LocalizationManager.shared.localized("variant_\(variant.rawValue)"))
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color(hex: 0x3C2415))
                .frame(width: 80, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(hex: 0xE0E0E0))
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(color)
                        .frame(width: geo.size.width * CGFloat(probability), height: 6)
                }
            }
            .frame(height: 6)

            Text("\(pct)%")
                .font(.caption.weight(.semibold))
                .foregroundColor(color)
                .frame(width: 32, alignment: .trailing)
        }
    }

    private func variantDisplayColor(_ variant: ColorVariant) -> Color {
        switch variant {
        case .normal:     return Color(hex: 0xBDBDBD)
        case .spotted:    return Color(hex: 0x8D6E63)
        case .melanistic: return Color(hex: 0x424242)
        case .albino:     return Color(hex: 0xFF9999)
        case .golden:     return Color(hex: 0xFFD700)
        case .shiny:      return Color(hex: 0xE040FB)
        }
    }

    // MARK: - Section 5: Genetic Value

    private var geneticValueSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: LocalizationManager.shared.localized("genetic_value"),
                icon: "dollarsign.circle.fill",
                color: Color(hex: 0xFFD700)
            )

            HStack(alignment: .top, spacing: 16) {
                // Value display
                VStack(spacing: 4) {
                    Text("\(geneticValue)")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: 0xFFD700))

                    Text(LocalizationManager.shared.localized("genetic_points"))
                        .font(.caption)
                        .foregroundColor(Color(hex: 0x8B7355))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: 0xFFFDE7))
                )

                // Formula breakdown
                VStack(alignment: .leading, spacing: 6) {
                    let lm = LocalizationManager.shared
                    formulaRow(label: lm.localized("formula_grade"), value: String(format: "×%.1f", gradeMultiplier))
                    formulaRow(label: lm.localized("formula_purity"), value: String(format: "×%.0f%%", purityScore * 100))
                    formulaRow(label: lm.localized("formula_generation"), value: String(format: "×%.2f", generationBonus))
                    Divider()
                    formulaRow(label: lm.localized("formula_total"), value: String(format: lm.localized("formula_total_pts"), geneticValue))
                }
                .frame(maxWidth: .infinity)
            }

            Text(LocalizationManager.shared.localized("genetic_value_desc"))
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))
                .italic()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
    }

    private func formulaRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))
            Spacer()
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundColor(Color(hex: 0x3C2415))
        }
    }

    // MARK: - Section Header Helper

    private func sectionHeader(title: String, icon: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(title)
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))
        }
    }
}
