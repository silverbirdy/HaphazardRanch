import SwiftUI

struct AnimalDetailView: View {
    let animal: Animal
    var onRequestBreed: (() -> Void)? = nil
    var onRequestAuction: (() -> Void)? = nil
    @EnvironmentObject var viewModel: FarmViewModel
    @Environment(\.dismiss) private var dismiss

    private let animalRepository = AnimalRepository()

    @State private var showSellConfirm = false
    @State private var showNicknameEditor = false
    @State private var nicknameInput = ""
    @State private var nickname: String?

    init(
        animal: Animal,
        onRequestBreed: (() -> Void)? = nil,
        onRequestAuction: (() -> Void)? = nil
    ) {
        self.animal = animal
        self.onRequestBreed = onRequestBreed
        self.onRequestAuction = onRequestAuction
        _nickname = State(initialValue: animal.nickname)
    }

    private var speciesName: String {
        SpeciesNameResolver.displayName(for: animal)
    }

    private var gradeColor: Color {
        animal.grade.color
    }

    private var normalizedNickname: String? {
        let trimmed = nickname?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let trimmed, !trimmed.isEmpty else { return nil }
        return trimmed
    }
    
    private var parentA: Animal? {
        guard let id = animal.parentAId else { return nil }
        return animalRepository.fetchById(id: id)
    }
    
    private var parentB: Animal? {
        guard let id = animal.parentBId else { return nil }
        return animalRepository.fetchById(id: id)
    }
    
    private var inheritedTraits: [String] {
        let lm = LocalizationManager.shared
        var traits: [String] = []
        
        if animal.colorVariant != .normal {
            let variantName = lm.localized("variant_\(animal.colorVariant.rawValue)")
            traits.append("\(lm.localized("genetic_trait_color")): \(variantName)")
        }
        
        if let pA = parentA, pA.colorVariant == animal.colorVariant, animal.colorVariant != .normal {
            traits.append(lm.localized("genetic_trait_inherited_a_desc"))
        }
        
        if let pB = parentB, pB.colorVariant == animal.colorVariant, animal.colorVariant != .normal {
            traits.append(lm.localized("genetic_trait_inherited_b_desc"))
        }
        
        if animal.generation >= 2 {
            if let tag = animal.generationTag {
                traits.append(String(format: lm.localized("genetic_trait_generation_value_tagged"), animal.generation, tag))
            } else {
                traits.append(String(format: lm.localized("genetic_trait_generation_value"), animal.generation))
            }
        }
        
        return traits
    }
    
    private var rarityGradeMultiplier: Double {
        switch animal.grade {
        case .common: return 1.0
        case .uncommon: return 2.5
        case .rare: return 6.0
        case .epic: return 15.0
        case .legendary: return 40.0
        }
    }
    
    private var rarityGenerationBonus: Double {
        1.0 + animal.generationValueBonus
    }
    
    private var rarityScore: Int {
        Int(rarityGradeMultiplier * 100 * animal.purityScore * rarityGenerationBonus)
    }
    
    private var inheritanceProbabilities: [(variant: ColorVariant, probability: Double)] {
        let probs: [ColorVariant: Double]
        if let pA = parentA, let pB = parentB {
            probs = GeneticsEngine.shared.calculateVariantInheritanceProbability(parentA: pA, parentB: pB)
        } else {
            probs = GeneticsEngine.shared.calculateVariantInheritanceProbability(parentA: animal, parentB: animal)
        }
        return probs
            .sorted { $0.value > $1.value }
            .map { ($0.key, $0.value) }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Large sprite
                    spriteSection

                    // Name & badges
                    nameSection

                    // Genetic info
                    geneticInfoSection

                    // Lineage tree
                    LineageTreeView(animal: animal)
                        .padding(.horizontal, 16)

                    // Action buttons
                    actionButtons
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                }
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(LocalizationManager.shared.localized("detail_title"))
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
        .alert(
            LocalizationManager.shared.localized("detail_nickname_edit_title"),
            isPresented: $showNicknameEditor
        ) {
            TextField(
                LocalizationManager.shared.localized("detail_nickname_placeholder"),
                text: $nicknameInput
            )
            .autocorrectionDisabled(true)

            Button(LocalizationManager.shared.localized("btn_cancel"), role: .cancel) {}

            Button(LocalizationManager.shared.localized("detail_nickname_clear")) {
                if viewModel.updateNickname(animalId: animal.id, nickname: nil) {
                    nickname = nil
                }
            }

            Button(LocalizationManager.shared.localized("detail_nickname_save")) {
                let trimmed = String(nicknameInput.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
                if viewModel.updateNickname(animalId: animal.id, nickname: trimmed) {
                    nickname = trimmed
                }
            }
        } message: {
            Text(LocalizationManager.shared.localized("detail_nickname_help"))
        }
    }

    // MARK: - Sprite Section

    private var spriteSection: some View {
        ZStack {
            // Grade background glow
            Circle()
                .fill(gradeColor.opacity(0.15))
                .frame(width: 160, height: 160)

            SpriteView(animal: animal, frameSize: 96)
        }
        .padding(.top, 16)
    }

    // MARK: - Name Section

    private var nameSection: some View {
        VStack(spacing: 6) {
            if let nickname = normalizedNickname {
                Text(nickname)
                    .font(.title2.bold())
                    .foregroundColor(Color(hex: 0x3C2415))
            }

            Text(speciesName)
                .font(.title2.bold())
                .foregroundColor(normalizedNickname == nil ? Color(hex: 0x3C2415) : Color(hex: 0x8B7355))

            Button {
                nicknameInput = normalizedNickname ?? ""
                showNicknameEditor = true
            } label: {
                Label(
                    LocalizationManager.shared.localized("detail_nickname_edit"),
                    systemImage: "pencil"
                )
                .font(.caption.weight(.semibold))
                .foregroundColor(Color(hex: 0x5C6BC0))
            }

            // Grade stars + label
            HStack(spacing: 4) {
                ForEach(0..<animal.grade.stars, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundColor(gradeColor)
                }
                Text(animal.grade.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(gradeColor)
            }

            // Variant badge
            if animal.colorVariant != .normal {
                Text(animal.colorVariant.rawValue.capitalized)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(
                        Capsule().fill(variantColor)
                    )
            }
        }
    }

    private var variantColor: Color {
        switch animal.colorVariant {
        case .normal: return .clear
        case .spotted: return Color(hex: 0x8B4513)
        case .melanistic: return Color(hex: 0x1A1A1A)
        case .albino: return Color(hex: 0xFF9999)
        case .golden: return Color(hex: 0xFFD700)
        case .shiny: return Color(hex: 0xFF00FF)
        }
    }

    // MARK: - Genetic Info Section

    private var geneticInfoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizationManager.shared.localized("detail_genetic_info"))
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))

            infoRow(label: LocalizationManager.shared.localized("detail_level"), value: "Lv.\(animal.level)")
            infoRow(label: LocalizationManager.shared.localized("formula_generation"), value: "G\(animal.generation)")
            infoRow(label: LocalizationManager.shared.localized("formula_purity"), value: animal.geneticPurity.displayName)
            infoRow(
                label: LocalizationManager.shared.localized("detail_rarity_score"),
                value: String(format: LocalizationManager.shared.localized("formula_total_pts"), rarityScore)
            )
            infoRow(label: LocalizationManager.shared.localized("detail_species"), value: animal.speciesId)
            infoRow(
                label: LocalizationManager.shared.localized("detail_obtained"),
                value: animal.discoveredAt.formatted(date: .abbreviated, time: .omitted)
            )

            Divider()
                .padding(.vertical, 2)
            
            Text(LocalizationManager.shared.localized("genetic_traits"))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color(hex: 0x3C2415))
            
            if inheritedTraits.isEmpty {
                Text(LocalizationManager.shared.localized("genetic_trait_none"))
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
                    .italic()
            } else {
                ForEach(inheritedTraits, id: \.self) { trait in
                    HStack(alignment: .top, spacing: 6) {
                        Circle()
                            .fill(Color(hex: 0xFF7043))
                            .frame(width: 5, height: 5)
                            .padding(.top, 6)
                        Text(trait)
                            .font(.caption)
                            .foregroundColor(Color(hex: 0x8B7355))
                    }
                }
            }
            
            Divider()
                .padding(.vertical, 2)
            
            Text(LocalizationManager.shared.localized("genetic_inheritance"))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color(hex: 0x3C2415))
            
            ForEach(inheritanceProbabilities, id: \.variant) { entry in
                infoRow(
                    label: LocalizationManager.shared.localized("variant_\(entry.variant.rawValue)"),
                    value: "\(Int(entry.probability * 100))%"
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 3, x: 0, y: 1)
        )
        .padding(.horizontal, 16)
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(Color(hex: 0x8B7355))
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color(hex: 0x3C2415))
        }
    }

    // MARK: - Action Buttons

    private var isImmature: Bool { animal.growthStage != .adult }
    private var isOnCooldown: Bool { BreedingCooldownManager.shared.isOnCooldown(for: animal) }
    private var isInAuction: Bool { animal.isOnMarketplace }
    private var cooldownText: String {
        BreedingCooldownManager.shared.formattedRemaining(for: animal)
    }

    private var disabledReason: String? {
        if isImmature { return LocalizationManager.shared.localized("detail_immature") }
        if isOnCooldown {
            return String(
                format: LocalizationManager.shared.localized("detail_cooldown"),
                cooldownText
            )
        }
        if isInAuction { return LocalizationManager.shared.localized("detail_in_auction") }
        return nil
    }

    private var isDisabled: Bool { disabledReason != nil }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            // Disabled reason text
            if let reason = disabledReason {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(Color(hex: 0xFF9800))
                    Text(reason)
                        .font(.caption)
                        .foregroundColor(Color(hex: 0x8B7355))
                }
                .padding(.vertical, 4)
            }

            // Breed button
            actionButton(
                title: LocalizationManager.shared.localized("detail_btn_breed"),
                icon: "heart.fill",
                color: Color(hex: 0xFF6B35),
                disabled: isDisabled
            ) {
                dismiss()
                onRequestBreed?()
            }

            // Quick Sell
            Button {
                showSellConfirm = true
            } label: {
                HStack {
                    Image(systemName: "dollarsign.circle")
                    Text(LocalizationManager.shared.localized("detail_btn_sell"))
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundColor(isInAuction ? Color(hex: 0xA0A0A0) : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isInAuction ? Color(hex: 0xE0E0E0) : Color(hex: 0x4ECDC4))
                )
            }
            .disabled(isInAuction)
            .confirmationDialog(
                LocalizationManager.shared.localized("sell_confirm_title"),
                isPresented: $showSellConfirm,
                titleVisibility: .visible
            ) {
                Button(LocalizationManager.shared.localized("detail_btn_sell"), role: .destructive) {
                    _ = viewModel.instantSellAnimal(animal)
                    HapticManager.shared.notification(.success)
                    dismiss()
                }
                Button(LocalizationManager.shared.localized("sell_confirm_keep"), role: .cancel) {}
            } message: {
                Text(LocalizationManager.shared.localized("sell_confirm_body"))
            }

            Button {
                dismiss()
                onRequestAuction?()
            } label: {
                HStack {
                    Image(systemName: "hammer.fill")
                    Text(LocalizationManager.shared.localized("detail_btn_auction"))
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundColor(isDisabled ? Color(hex: 0xA0A0A0) : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isDisabled ? Color(hex: 0xE0E0E0) : Color(hex: 0xFF6B35))
                )
            }
            .disabled(isDisabled)
        }
    }

    private func actionButton(
        title: String,
        icon: String,
        color: Color,
        disabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
                    .fontWeight(.semibold)
            }
            .font(.subheadline)
            .foregroundColor(disabled ? Color(hex: 0xA0A0A0) : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(disabled ? Color(hex: 0xE0E0E0) : color)
            )
        }
        .disabled(disabled)
    }
}
