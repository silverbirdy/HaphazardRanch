import SwiftUI

struct BestiaryProgressView: View {
    @EnvironmentObject var viewModel: BestiaryViewModel
    @Environment(\.dismiss) private var dismiss

    // Milestones: (fraction, title key, icon)
    private let milestones: [(fraction: Double, key: String)] = [
        (0.25, "bestiary_milestone_25"),
        (0.50, "bestiary_milestone_50"),
        (0.75, "bestiary_milestone_75"),
        (1.00, "bestiary_milestone_100"),
    ]

    private var overallProgress: Double {
        let total = viewModel.totalCount
        guard total > 0 else { return 0 }
        return Double(viewModel.discoveredCount) / Double(total)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Overall progress card
                    overallCard

                    // Milestone badges
                    milestonesSection

                    // Per-family breakdown
                    familyBreakdownSection

                    Spacer(minLength: 20)
                }
                .padding(16)
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(LocalizationManager.shared.localized("bestiary_progress_title"))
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

    // MARK: - Overall Card

    private var overallCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.completionText)
                        .font(.title3.bold())
                        .foregroundColor(Color(hex: 0x3C2415))

                    Text("\(Int(overallProgress * 100))% Complete")
                        .font(.subheadline)
                        .foregroundColor(Color(hex: 0x8B7355))
                }

                Spacer()

                // Circular progress indicator
                ZStack {
                    Circle()
                        .stroke(Color(hex: 0xE0E0E0), lineWidth: 8)
                        .frame(width: 60, height: 60)

                    Circle()
                        .trim(from: 0, to: overallProgress)
                        .stroke(Color(hex: 0x5C6BC0), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))

                    Text("\(Int(overallProgress * 100))%")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color(hex: 0x3C2415))
                }
            }

            ProgressView(value: overallProgress)
                .progressViewStyle(.linear)
                .tint(Color(hex: 0x5C6BC0))
                .scaleEffect(x: 1, y: 2)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
        )
    }

    // MARK: - Milestones Section

    private var milestonesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizationManager.shared.localized("bestiary_milestones"))
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(milestones, id: \.key) { milestone in
                    milestoneBadge(
                        label: LocalizationManager.shared.localized(milestone.key),
                        fraction: milestone.fraction,
                        achieved: overallProgress >= milestone.fraction
                    )
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
        )
    }

    private func milestoneBadge(label: String, fraction: Double, achieved: Bool) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(achieved ? Color(hex: 0xFFD700).opacity(0.2) : Color(hex: 0xF0F0F0))
                    .frame(width: 52, height: 52)

                if achieved {
                    Image(systemName: "medal.fill")
                        .font(.system(size: 22))
                        .foregroundColor(Color(hex: 0xFFD700))
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: 0xBDBDBD))
                }
            }

            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(achieved ? Color(hex: 0x3C2415) : Color(hex: 0xA0A0A0))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(achieved ? Color(hex: 0xFFFDE7) : Color(hex: 0xFAFAFA))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            achieved ? Color(hex: 0xFFD700).opacity(0.5) : Color(hex: 0xE0E0E0),
                            lineWidth: 1
                        )
                )
        )
    }

    // MARK: - Family Breakdown Section

    private var familyBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizationManager.shared.localized("bestiary_by_family"))
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))

            ForEach(AnimalFamily.allCases, id: \.self) { family in
                familyProgressRow(family: family)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
        )
    }

    private func familyProgressRow(family: AnimalFamily) -> some View {
        let stats = viewModel.progressByFamily[family] ?? (discovered: 0, total: 0)
        let progress: Double = stats.total > 0 ? Double(stats.discovered) / Double(stats.total) : 0
        let color = familyColor(family)

        return VStack(spacing: 4) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)

                Text(family.rawValue.capitalized)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(Color(hex: 0x3C2415))

                Spacer()

                Text("\(stats.discovered) / \(stats.total)")
                    .font(.subheadline)
                    .foregroundColor(Color(hex: 0x8B7355))

                Text("(\(Int(progress * 100))%)")
                    .font(.caption)
                    .foregroundColor(color)
                    .frame(width: 40, alignment: .trailing)
            }

            ProgressView(value: progress)
                .progressViewStyle(.linear)
                .tint(color)
        }
    }

    private func familyColor(_ family: AnimalFamily) -> Color {
        family.color
    }
}
