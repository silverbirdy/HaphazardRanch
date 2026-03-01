import SwiftUI

enum GoldBalanceSize {
    case compact
    case large
}

struct GoldBalanceView: View {
    @EnvironmentObject var viewModel: FarmViewModel
    var size: GoldBalanceSize = .large

    private var iconSize: CGFloat { size == .large ? 20 : 14 }
    private var fontSize: Font { size == .large ? .title3.bold() : .subheadline.bold() }

    private func formatGold(_ amount: Int) -> String {
        if amount >= 1_000_000 {
            let m = Double(amount) / 1_000_000.0
            return String(format: "%.1fMG", m)
        } else if amount >= 10_000 {
            let k = Double(amount) / 1_000.0
            return String(format: "%.1fKG", k)
        } else {
            return "\(amount)G"
        }
    }

    var body: some View {
        HStack(spacing: size == .large ? 5 : 3) {
            Text("🪙")
                .font(.system(size: iconSize))

            Text(formatGold(viewModel.goldBalance))
                .font(fontSize)
                .foregroundColor(Color(hex: 0xFFE5A0))
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, size == .large ? 12 : 9)
        .padding(.vertical, size == .large ? 8 : 5)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x6B4A00), Color(hex: 0x4A3200)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        )
        .overlay(
            Capsule()
                .stroke(Color(hex: 0xD4A017).opacity(0.7), lineWidth: 1.5)
        )
    }
}
