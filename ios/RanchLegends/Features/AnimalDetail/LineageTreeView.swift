import SwiftUI

struct LineageTreeView: View {
    let animal: Animal

    private let repository = AnimalRepository()

    private var parentA: Animal? {
        guard let id = animal.parentAId else { return nil }
        return repository.fetchById(id: id)
    }

    private var parentB: Animal? {
        guard let id = animal.parentBId else { return nil }
        return repository.fetchById(id: id)
    }

    private var grandparentAA: Animal? {
        guard let parent = parentA, let id = parent.parentAId else { return nil }
        return repository.fetchById(id: id)
    }

    private var grandparentAB: Animal? {
        guard let parent = parentA, let id = parent.parentBId else { return nil }
        return repository.fetchById(id: id)
    }

    private var grandparentBA: Animal? {
        guard let parent = parentB, let id = parent.parentAId else { return nil }
        return repository.fetchById(id: id)
    }

    private var grandparentBB: Animal? {
        guard let parent = parentB, let id = parent.parentBId else { return nil }
        return repository.fetchById(id: id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LocalizationManager.shared.localized("lineage_title"))
                .font(.headline)
                .foregroundColor(Color(hex: 0x3C2415))

            if animal.parentAId == nil && animal.parentBId == nil {
                Text(LocalizationManager.shared.localized("lineage_g1"))
                    .font(.subheadline)
                    .foregroundColor(Color(hex: 0x8B7355))
                    .padding(.vertical, 8)
            } else {
                treeView
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 3, x: 0, y: 1)
        )
    }

    // MARK: - Tree Layout

    private var treeView: some View {
        VStack(spacing: 16) {
            // Current animal (root)
            lineageNode(animal: animal, label: nil)

            // Connecting line
            Rectangle()
                .fill(Color(hex: 0xC4B5A0))
                .frame(width: 2, height: 12)

            // Parents row
            HStack(spacing: 24) {
                VStack(spacing: 8) {
                    lineageNode(animal: parentA, label: LocalizationManager.shared.localized("lineage_parent_a"))

                    if parentA != nil {
                        Rectangle()
                            .fill(Color(hex: 0xC4B5A0))
                            .frame(width: 2, height: 8)

                        // Grandparents of Parent A
                        HStack(spacing: 12) {
                            lineageNode(animal: grandparentAA, label: LocalizationManager.shared.localized("lineage_gpa"), compact: true)
                            lineageNode(animal: grandparentAB, label: LocalizationManager.shared.localized("lineage_gma"), compact: true)
                        }
                    }
                }

                VStack(spacing: 8) {
                    lineageNode(animal: parentB, label: LocalizationManager.shared.localized("lineage_parent_b"))

                    if parentB != nil {
                        Rectangle()
                            .fill(Color(hex: 0xC4B5A0))
                            .frame(width: 2, height: 8)

                        // Grandparents of Parent B
                        HStack(spacing: 12) {
                            lineageNode(animal: grandparentBA, label: LocalizationManager.shared.localized("lineage_gpb"), compact: true)
                            lineageNode(animal: grandparentBB, label: LocalizationManager.shared.localized("lineage_gmb"), compact: true)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Node View

    private func lineageNode(animal: Animal?, label: String?, compact: Bool = false) -> some View {
        VStack(spacing: 2) {
            if let label = label {
                Text(label)
                    .font(.system(size: compact ? 8 : 9, weight: .medium))
                    .foregroundColor(Color(hex: 0xC4B5A0))
            }

            if let animal = animal {
                VStack(spacing: 2) {
                    SpriteView(animal: animal, frameSize: compact ? 20 : 28)

                    Text(SpeciesNameResolver.displayName(for: animal))
                        .font(.system(size: compact ? 8 : 10, weight: .medium))
                        .foregroundColor(Color(hex: 0x3C2415))
                        .lineLimit(1)
                }
            } else {
                VStack(spacing: 2) {
                    RoundedRectangle(cornerRadius: compact ? 3 : 4)
                        .fill(Color(hex: 0xE0E0E0))
                        .frame(width: compact ? 20 : 28, height: compact ? 20 : 28)
                        .overlay(
                            Text("?")
                                .font(.system(size: compact ? 10 : 14, weight: .bold))
                                .foregroundColor(Color(hex: 0xC4B5A0))
                        )

                    Text(LocalizationManager.shared.localized("lineage_unknown"))
                        .font(.system(size: compact ? 8 : 10, weight: .medium))
                        .foregroundColor(Color(hex: 0xC4B5A0))
                }
            }
        }
    }
}
