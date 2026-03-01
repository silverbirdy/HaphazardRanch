import SwiftUI

struct AnimalCardView: View {
    let animal: Animal

    private var gradeColor: Color { animal.grade.color }

    private var family: AnimalFamily {
        SpeciesRegistry.shared.species(byId: animal.speciesId)?.family ?? .mammal
    }

    private var familyColor: Color { family.color }

    private var speciesName: String {
        SpeciesNameResolver.displayName(for: animal)
    }

    private var nickname: String? {
        let trimmed = animal.nickname?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let trimmed, !trimmed.isEmpty else { return nil }
        return trimmed
    }

    var body: some View {
        VStack(spacing: 0) {
            // ── Top accent band ───────────────────────────────────────
            familyColor
                .frame(height: 4)

            // ── Sprite area ───────────────────────────────────────────
            ZStack {
                LinearGradient(
                    colors: [familyColor.opacity(0.38), familyColor.opacity(0.10)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 92)

                VStack(spacing: 0) {
                    SpriteView(animal: animal, frameSize: 54)
                        .padding(.top, 10)
                        .padding(.bottom, 4)
                    gradeStars
                        .padding(.bottom, 8)
                }
            }

            // ── Info panel (parchment) ────────────────────────────────
            VStack(spacing: 4) {
                if let nickname {
                    Text(nickname)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(DesignTokens.Colors.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }

                Text(speciesName)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(nickname == nil ? DesignTokens.Colors.textPrimary : DesignTokens.Colors.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                HStack(spacing: 4) {
                    Text(family.displayName)
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(familyColor))

                    Spacer()

                    if animal.colorVariant != .normal {
                        variantBadge
                    }
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 8)
            .background(
                LinearGradient(
                    colors: [DesignTokens.Colors.parchment, DesignTokens.Colors.parchmentDark],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 11))
        .overlay(
            RoundedRectangle(cornerRadius: 11)
                .stroke(
                    animal.grade >= .rare
                        ? gradeColor.opacity(0.8)
                        : DesignTokens.Colors.woodMid.opacity(0.55),
                    lineWidth: animal.grade >= .epic ? 2.5 : 1.5
                )
        )
        .shadow(
            color: animal.grade >= .legendary
                ? gradeColor.opacity(0.5)
                : Color.black.opacity(0.22),
            radius: animal.grade >= .legendary ? 12 : 5,
            x: 0,
            y: 3
        )
        .overlay(gradeGlowOverlay)
    }

    // MARK: - Grade Stars

    private var gradeStars: some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { i in
                Image(systemName: i < animal.grade.stars ? "star.fill" : "star")
                    .font(.system(size: 7, weight: .medium))
                    .foregroundColor(
                        i < animal.grade.stars
                            ? gradeColor
                            : Color(hex: 0xC4A882).opacity(0.45)
                    )
            }
        }
    }

    // MARK: - Variant Badge

    @ViewBuilder
    private var variantBadge: some View {
        switch animal.colorVariant {
        case .normal:
            EmptyView()
        case .albino:
            variantTag("✦", color: Color(hex: 0xFF9999))
        case .golden:
            variantTag("✦", color: Color(hex: 0xFFD700))
        case .shiny:
            variantTag("✦", color: Color(hex: 0xAA55FF))
        case .melanistic:
            variantTag("✦", color: Color(hex: 0x888888))
        case .spotted:
            variantTag("✦", color: Color(hex: 0x8B4513))
        }
    }

    private func variantTag(_ symbol: String, color: Color) -> some View {
        Text(symbol)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(color)
    }

    // MARK: - Grade Glow Overlay

    @ViewBuilder
    private var gradeGlowOverlay: some View {
        if animal.grade == .legendary {
            RoundedRectangle(cornerRadius: 11)
                .fill(Color(hex: 0xFFD700).opacity(0.08))
                .allowsHitTesting(false)
        } else if animal.grade == .epic {
            RoundedRectangle(cornerRadius: 11)
                .fill(Color(hex: 0x8E44AD).opacity(0.06))
                .allowsHitTesting(false)
        } else {
            EmptyView()
        }
    }
}
