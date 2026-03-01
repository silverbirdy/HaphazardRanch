import SwiftUI

struct ProbabilityPreviewView: View {
    let outcomes: [(speciesId: String, probability: Double, grade: AnimalGrade)]
    /// When set, shows modifier-adjusted probabilities instead of raw ones
    var adjustedOutcomes: [(speciesId: String, probability: Double, grade: AnimalGrade)]?

    private var displayOutcomes: [(speciesId: String, probability: Double, grade: AnimalGrade)] {
        let source = adjustedOutcomes ?? outcomes
        return Array(source.sorted { $0.probability > $1.probability }.prefix(5))
    }

    private var topOutcomes: [(speciesId: String, probability: Double, grade: AnimalGrade)] {
        displayOutcomes
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizationManager.shared.localized("breed_probability"))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color(hex: 0x3C2415))

            ForEach(Array(topOutcomes.enumerated()), id: \.offset) { _, outcome in
                outcomeRow(outcome)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        )
    }

    private func outcomeRow(_ outcome: (speciesId: String, probability: Double, grade: AnimalGrade)) -> some View {
        let speciesName = SpeciesNameResolver.displayName(for: outcome.speciesId)
        let percentage = Int(outcome.probability * 100)

        return HStack(spacing: 8) {
            Circle()
                .fill(gradeColor(for: outcome.grade))
                .frame(width: 8, height: 8)

            Text(speciesName)
                .font(.caption.weight(.medium))
                .foregroundColor(Color(hex: 0x3C2415))
                .frame(maxWidth: 80, alignment: .leading)
                .lineLimit(1)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(hex: 0xF0E8DC))
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(gradeColor(for: outcome.grade))
                        .frame(width: geo.size.width * outcome.probability, height: 6)
                }
            }
            .frame(height: 6)

            Text("\(percentage)%")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(hex: 0x8B7355))
                .frame(width: 36, alignment: .trailing)
        }
    }

    private func gradeColor(for grade: AnimalGrade) -> Color {
        switch grade {
        case .common: return Color(hex: 0xA0A0A0)
        case .uncommon: return Color(hex: 0x4CAF50)
        case .rare: return Color(hex: 0x2196F3)
        case .epic: return Color(hex: 0x9C27B0)
        case .legendary: return Color(hex: 0xFFD700)
        }
    }
}
