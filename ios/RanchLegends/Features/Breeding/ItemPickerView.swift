import SwiftUI

struct ItemPickerView: View {
    @Binding var selected: Item?
    @Environment(\.dismiss) private var dismiss

    @State private var ownedItems: [Item] = []
    private let itemRepository = ItemRepository()

    var body: some View {
        NavigationView {
            Group {
                if ownedItems.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(ownedItems) { item in
                            Button {
                                selected = item
                                dismiss()
                            } label: {
                                itemRow(item)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .background(Color(hex: 0xFFF8E7))
            .navigationTitle(LocalizationManager.shared.localized("item_picker_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(LocalizationManager.shared.localized("btn_cancel")) {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            ownedItems = itemRepository.fetchOwned().filter { $0.isBreedingSlotItem }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "bag.badge.questionmark")
                .font(.system(size: 48))
                .foregroundColor(Color(hex: 0xC4B39A))
            Text(LocalizationManager.shared.localized("item_picker_empty_title"))
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color(hex: 0x8B7355))
            Text(LocalizationManager.shared.localized("item_picker_empty_body"))
                .font(.caption)
                .foregroundColor(Color(hex: 0xC4B39A))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Item Row

    private func itemRow(_ item: Item) -> some View {
        HStack(spacing: 12) {
            Image(systemName: itemIcon(for: item.itemType))
                .font(.title3)
                .foregroundColor(itemColor(for: item.itemType))
                .frame(width: 32, height: 32)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(Color(hex: 0x3C2415))

                    Text(item.itemType.rawValue)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(itemColor(for: item.itemType))
                        )
                }

                Text(item.effect)
                    .font(.caption)
                    .foregroundColor(Color(hex: 0x8B7355))
                    .lineLimit(2)
            }

            Spacer()

            // Quantity badge
            Text("×\(item.quantity)")
                .font(.caption.weight(.bold))
                .foregroundColor(Color(hex: 0x3C2415))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Capsule().fill(Color(hex: 0xE8D5B7)))

            if item.id == selected?.id {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
    }

    private func itemIcon(for type: ItemType) -> String {
        switch type {
        case .elementStone: return "flame.fill"
        case .fantasyCatalyst: return "wand.and.stars"
        case .prehistoricCatalyst: return "fossil.shell.fill"
        case .colorVariant: return "paintpalette.fill"
        case .size: return "arrow.up.left.and.arrow.down.right"
        case .utility: return "wrench.fill"
        case .premium: return "star.circle.fill"
        }
    }

    private func itemColor(for type: ItemType) -> Color {
        switch type {
        case .elementStone: return .orange
        case .fantasyCatalyst: return .purple
        case .prehistoricCatalyst: return .brown
        case .colorVariant: return .blue
        case .size: return .green
        case .utility: return .gray
        case .premium: return Color(hex: 0xFFD700)
        }
    }
}
