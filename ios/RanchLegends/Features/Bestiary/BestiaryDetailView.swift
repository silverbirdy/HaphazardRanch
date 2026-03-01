import SwiftUI

struct BestiaryDetailView: View {
    let entry: BestiaryDisplayEntry

    @EnvironmentObject var viewModel: BestiaryViewModel
    @Environment(\.dismiss) private var dismiss

    // Stamp animation state for newly discovered species
    @State private var stampScale: CGFloat = 2.0
    @State private var stampRotation: Double = -30
    @State private var stampOpacity: Double = 0

    private var gradeColor: Color {
        entry.species.grade.color
    }

    private var familyColor: Color {
        entry.species.family.color
    }

    // Build breeding hints from the combinations stored in BreedingEngine.
    // We reverse-lookup: find all speciesIds that can produce this species.
    private var breedingHints: [(parentA: String, parentB: String)] {
        return Self.findBreedingHints(for: entry.species.id)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Hero sprite section
                    heroSection

                    // Species info
                    infoSection

                    // First discovered
                    if entry.isDiscovered, let date = entry.firstDiscoveredAt {
                        discoverySection(date: date)
                    }

                    // Color variants section
                    variantsSection

                    // Breeding hints section
                    breedingHintsSection

                    Spacer(minLength: 20)
                }
                .padding(.bottom, 20)
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(entry.isDiscovered ? entry.species.name : LocalizationManager.shared.localized("bestiary_locked"))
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

    // MARK: - Hero Section

    private var heroSection: some View {
        ZStack {
            Circle()
                .fill(gradeColor.opacity(0.12))
                .frame(width: 160, height: 160)

            if entry.isDiscovered {
                PixelSpriteView(speciesId: entry.species.id, frameSize: 120)

                // Stamp overlay for new discovery
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 48))
                    .foregroundColor(gradeColor.opacity(0.3))
                    .scaleEffect(stampScale)
                    .rotationEffect(.degrees(stampRotation))
                    .opacity(stampOpacity)
            } else {
                PixelSpriteView(speciesId: entry.species.id, frameSize: 120, discovered: false)
            }
        }
        .padding(.top, 20)
        .onAppear {
            if entry.isDiscovered {
                // Play stamp animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                        stampScale = 1.0
                        stampRotation = 0
                        stampOpacity = 1.0
                    }
                    HapticManager.shared.impact(.light)
                }
            }
        }
    }

    // MARK: - Info Section

    private var infoSection: some View {
        VStack(spacing: 10) {
            if entry.isDiscovered {
                Text(entry.species.name)
                    .font(.title2.bold())
                    .foregroundColor(Color(hex: 0x3C2415))
            } else {
                Text(LocalizationManager.shared.localized("bestiary_locked"))
                    .font(.title2.bold())
                    .foregroundColor(Color(hex: 0xA0A0A0))
            }

            // Family badge
            HStack(spacing: 4) {
                Circle()
                    .fill(familyColor)
                    .frame(width: 8, height: 8)
                Text(entry.species.family.rawValue.capitalized)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(familyColor)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(Capsule().fill(familyColor.opacity(0.12)))

            // Grade stars
            HStack(spacing: 2) {
                ForEach(0..<entry.species.grade.stars, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundColor(gradeColor)
                }
                Text(entry.species.grade.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(gradeColor)
            }
        }
    }

    // MARK: - Discovery Section

    private func discoverySection(date: Date) -> some View {
        HStack {
            Image(systemName: "calendar.badge.checkmark")
                .foregroundColor(Color(hex: 0x5C6BC0))
            Text(LocalizationManager.shared.localized("bestiary_first_discovered"))
                .font(.subheadline)
                .foregroundColor(Color(hex: 0x8B7355))
            Spacer()
            Text(date.formatted(date: .abbreviated, time: .omitted))
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color(hex: 0x3C2415))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 3, x: 0, y: 1)
        )
        .padding(.horizontal, 16)
    }

    // MARK: - Color Variants Section

    private var variantsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizationManager.shared.localized("bestiary_variants"))
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 8) {
                ForEach(ColorVariant.allCases, id: \.self) { variant in
                    variantBadge(variant: variant)
                }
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

    private func variantBadge(variant: ColorVariant) -> some View {
        let color = variantColor(variant)
        // A variant is "seen" only if this species is discovered AND it's normal,
        // or the animal record contains this variant. Since we don't track per-variant
        // discovery at species level in M4, we show normal as discovered, rest as locked
        // unless the species itself is discovered. (M5+ can track per-variant discovery.)
        let isAvailable = entry.isDiscovered

        return VStack(spacing: 4) {
            Circle()
                .fill(isAvailable ? color : Color(hex: 0xD0D0D0))
                .frame(width: 28, height: 28)
                .overlay(
                    Circle().stroke(
                        isAvailable ? color.opacity(0.5) : Color.clear,
                        lineWidth: 1
                    )
                )

            Text(LocalizationManager.shared.localized("variant_\(variant.rawValue)"))
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(isAvailable ? Color(hex: 0x3C2415) : Color(hex: 0xA0A0A0))
                .lineLimit(1)
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isAvailable ? color.opacity(0.08) : Color(hex: 0xF5F5F5))
        )
    }

    private func variantColor(_ variant: ColorVariant) -> Color {
        switch variant {
        case .normal:     return Color(hex: 0xBDBDBD)
        case .spotted:    return Color(hex: 0x8D6E63)
        case .melanistic: return Color(hex: 0x1A1A1A)
        case .albino:     return Color(hex: 0xFF9999)
        case .golden:     return Color(hex: 0xFFD700)
        case .shiny:      return Color(hex: 0xFF00FF)
        }
    }

    // MARK: - Breeding Hints Section

    private var breedingHintsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizationManager.shared.localized("bestiary_recipes"))
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))

            if breedingHints.isEmpty {
                Text(entry.species.isStarter
                     ? LocalizationManager.shared.localized("bestiary_starter")
                     : LocalizationManager.shared.localized("bestiary_no_recipe"))
                    .font(.subheadline)
                    .foregroundColor(Color(hex: 0x8B7355))
                    .italic()
            } else {
                ForEach(Array(breedingHints.prefix(5).enumerated()), id: \.offset) { _, hint in
                    breedingHintRow(parentAId: hint.parentA, parentBId: hint.parentB)
                }
            }

            // Specific breeding requirement from species definition
            if let pAId = entry.species.requiredParentAId,
               let pBId = entry.species.requiredParentBId {
                Divider()
                    .padding(.vertical, 2)

                HStack(spacing: 4) {
                    Image(systemName: "key.fill")
                        .font(.caption2)
                        .foregroundColor(Color(hex: 0xFF9800))
                    Text(String(format: LocalizationManager.shared.localized("bestiary_required_parents"), speciesName(pAId), speciesName(pBId)))
                        .font(.caption.weight(.medium))
                        .foregroundColor(Color(hex: 0x3C2415))
                }
                if let itemId = entry.species.requiredItemId {
                    HStack(spacing: 4) {
                        Image(systemName: "flask.fill")
                            .font(.caption2)
                            .foregroundColor(Color(hex: 0x9C27B0))
                        Text(String(format: LocalizationManager.shared.localized("bestiary_item_required"), itemId))
                            .font(.caption)
                            .foregroundColor(Color(hex: 0x8B7355))
                    }
                }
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

    private func breedingHintRow(parentAId: String, parentBId: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "arrow.triangle.branch")
                .font(.caption)
                .foregroundColor(Color(hex: 0x8B7355))

            Text(speciesName(parentAId))
                .font(.caption.weight(.medium))
                .foregroundColor(Color(hex: 0x3C2415))

            Image(systemName: "multiply")
                .font(.system(size: 9))
                .foregroundColor(Color(hex: 0xC4B5A0))

            Text(speciesName(parentBId))
                .font(.caption.weight(.medium))
                .foregroundColor(Color(hex: 0x3C2415))

            Spacer()

            Image(systemName: "arrow.right")
                .font(.caption2)
                .foregroundColor(Color(hex: 0x8B7355))

            Text(entry.isDiscovered ? entry.species.name : "???")
                .font(.caption.weight(.semibold))
                .foregroundColor(gradeColor)
        }
        .padding(.vertical, 4)
    }

    private func speciesName(_ speciesId: String) -> String {
        SpeciesNameResolver.displayName(for: speciesId)
    }

    // MARK: - Static: Reverse Breeding Lookup

    /// Finds all known parent-pair combinations that can yield the target speciesId.
    /// BreedingEngine no longer depends on `combinations.json`.
    /// We use species metadata (`requiredParentAId`/`requiredParentBId`) as a lightweight hint source.
    static func findBreedingHints(for speciesId: String) -> [(parentA: String, parentB: String)] {
        var hints: [(parentA: String, parentB: String)] = []

        let allSpecies = SpeciesRegistry.shared.allSpecies()
        for species in allSpecies {
            guard let pA = species.requiredParentAId,
                  let pB = species.requiredParentBId,
                  species.id == speciesId else { continue }
            hints.append((parentA: pA, parentB: pB))
        }

        return hints
    }
}
