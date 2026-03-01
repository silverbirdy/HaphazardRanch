import SwiftUI

struct BestiaryView: View {
    @EnvironmentObject var viewModel: BestiaryViewModel

    @State private var selectedEntry: BestiaryDisplayEntry?
    @State private var showProgress = false

    private let columns = [GridItem(.adaptive(minimum: 100))]

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    // Completion banner
                    completionBanner

                    // Family filter chips
                    familyFilterRow

                    // Animal grid
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(viewModel.filteredEntries) { entry in
                                BestiaryCell(entry: entry)
                                    .onTapGesture {
                                        selectedEntry = entry
                                    }
                            }
                        }
                        .padding(12)
                        .padding(.bottom, 80)
                    }

                    // Banner ad at bottom
                    BannerAdView()
                }

                // Progress FAB
                Button {
                    showProgress = true
                } label: {
                    Image(systemName: "chart.bar.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                        .padding(16)
                        .background(Circle().fill(Color(hex: 0x5C6BC0)))
                        .shadow(radius: 4)
                }
                .padding(20)
            }
            .background(Color(hex: 0xFFF8E7).ignoresSafeArea())
            .navigationTitle(LocalizationManager.shared.localized("bestiary_title"))
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $viewModel.searchText,
                prompt: LocalizationManager.shared.localized("bestiary_no_results")
            )
            .sheet(item: $selectedEntry) { entry in
                BestiaryDetailView(entry: entry)
                    .environmentObject(viewModel)
            }
            .sheet(isPresented: $showProgress) {
                BestiaryProgressView()
                    .environmentObject(viewModel)
            }
        }
    }

    // MARK: - Completion Banner

    private var completionBanner: some View {
        HStack {
            Image(systemName: "book.closed.fill")
                .foregroundColor(Color(hex: 0x5C6BC0))

            Text(viewModel.completionText)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color(hex: 0x3C2415))

            Spacer()

            // Overall progress
            let total = viewModel.totalCount
            let discovered = viewModel.discoveredCount
            let progress = total > 0 ? Double(discovered) / Double(total) : 0

            ProgressView(value: progress)
                .progressViewStyle(.linear)
                .tint(Color(hex: 0x5C6BC0))
                .frame(width: 80)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.white.shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1))
    }

    // MARK: - Family Filter Row

    private var familyFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FamilyChip(
                    label: LocalizationManager.shared.localized("bestiary_filter_all"),
                    isSelected: viewModel.selectedFamily == nil,
                    color: Color(hex: 0x5C6BC0)
                ) {
                    viewModel.selectedFamily = nil
                }

                ForEach(AnimalFamily.allCases, id: \.self) { family in
                    FamilyChip(
                        label: family.rawValue.capitalized,
                        isSelected: viewModel.selectedFamily == family,
                        color: familyColor(family)
                    ) {
                        viewModel.selectedFamily = (viewModel.selectedFamily == family) ? nil : family
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color(hex: 0xFFF8E7))
    }

    private func familyColor(_ family: AnimalFamily) -> Color {
        family.color
    }
}

// MARK: - Family Filter Chip

private struct FamilyChip: View {
    let label: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(isSelected ? .white : color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule().fill(isSelected ? color : color.opacity(0.12))
                )
                .overlay(
                    Capsule().stroke(color.opacity(isSelected ? 0 : 0.4), lineWidth: 1)
                )
        }
    }
}

// MARK: - Bestiary Cell

private struct BestiaryCell: View {
    let entry: BestiaryDisplayEntry

    private var gradeColor: Color {
        entry.species.grade.color
    }

    var body: some View {
        VStack(spacing: 6) {
            if entry.isDiscovered {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(gradeColor.opacity(0.08))
                        .frame(width: 64, height: 64)

                    PixelSpriteView(speciesId: entry.species.id, frameSize: 48)
                }

                Text(entry.species.name)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)

                // Grade stars
                HStack(spacing: 1) {
                    ForEach(0..<entry.species.grade.stars, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 8))
                            .foregroundColor(gradeColor)
                    }
                }
            } else {
                // Undiscovered: pixel silhouette (dark tint) or questionmark fallback
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hex: 0xD0D0D0))
                        .frame(width: 64, height: 64)

                    PixelSpriteView(speciesId: entry.species.id, frameSize: 48, discovered: false)
                }

                Text(LocalizationManager.shared.localized("bestiary_locked"))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(Color(hex: 0xA0A0A0))
                    .lineLimit(1)

                // Empty spacer to match discovered height
                HStack { Spacer() }.frame(height: 10)
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 3, x: 0, y: 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    entry.isDiscovered ? gradeColor.opacity(0.5) : Color(hex: 0xE0E0E0),
                    lineWidth: entry.isDiscovered && entry.species.grade >= .rare ? 2 : 1
                )
        )
    }
}
