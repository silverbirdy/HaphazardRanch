import SwiftUI

struct AnimalPickerView: View {
    @Binding var selected: Animal?
    var exclude: Animal?

    @EnvironmentObject var farmViewModel: FarmViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var familyFilter: AnimalFamily?

    private let cooldownManager = BreedingCooldownManager.shared

    private var availableFamilies: [AnimalFamily] {
        let families = Set(
            farmViewModel.animals
                .filter { $0.growthStage == .adult }
                .compactMap { SpeciesRegistry.shared.species(byId: $0.speciesId)?.family }
        )
        return families.sorted { $0.rawValue < $1.rawValue }
    }

    private var filteredAnimals: [Animal] {
        farmViewModel.animals
            .filter { $0.growthStage == .adult }
            .filter { exclude == nil || $0.id != exclude!.id }
            .filter {
                if let family = familyFilter {
                    let species = SpeciesRegistry.shared.species(byId: $0.speciesId)
                    return species?.family == family
                }
                return true
            }
            .filter {
                if searchText.isEmpty { return true }
                let name = SpeciesNameResolver.displayName(for: $0.speciesId, individualName: $0.name)
                return name.localizedCaseInsensitiveContains(searchText)
            }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search...", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                // Family filter bar
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        familyButton(nil, label: "All")
                        ForEach(availableFamilies, id: \.self) { family in
                            familyButton(family, label: family.rawValue.capitalized)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }

                Divider()

                if filteredAnimals.isEmpty {
                    VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "pawprint")
                            .font(.system(size: 40))
                            .foregroundColor(.gray.opacity(0.5))
                        Text(LocalizationManager.shared.localized("err_no_adults"))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                } else {
                    List(filteredAnimals) { animal in
                        animalRow(animal)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if !cooldownManager.isOnCooldown(for: animal) {
                                    selected = animal
                                    dismiss()
                                }
                            }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle(LocalizationManager.shared.localized("breed_select"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(LocalizationManager.shared.localized("btn_cancel")) {
                        dismiss()
                    }
                }
            }
        }
    }

    // MARK: - Family Filter Button

    private func familyButton(_ family: AnimalFamily?, label: String) -> some View {
        Button {
            familyFilter = family
        } label: {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundColor(familyFilter == family ? .white : Color(hex: 0x3C2415))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(familyFilter == family ? Color(hex: 0x3C2415) : Color(hex: 0xFFF8E7))
                )
        }
    }

    // MARK: - Animal Row

    private func animalRow(_ animal: Animal) -> some View {
        let isOnCooldown = cooldownManager.isOnCooldown(for: animal)
        let speciesName = SpeciesNameResolver.displayName(for: animal)

        return HStack(spacing: 12) {
            SpriteView(animal: animal, frameSize: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(speciesName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color(hex: 0x3C2415))
                HStack(spacing: 1) {
                    ForEach(0..<animal.grade.stars, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 8))
                            .foregroundColor(gradeColor(for: animal.grade))
                    }
                }
            }

            Spacer()

            if isOnCooldown {
                Text(cooldownManager.formattedRemaining(for: animal))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.orange.opacity(0.12))
                    )
            }

            if animal.id == selected?.id {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
            }
        }
        .opacity(isOnCooldown ? 0.4 : 1.0)
    }

    private func gradeColor(for grade: AnimalGrade) -> Color {
        grade.color
    }
}
