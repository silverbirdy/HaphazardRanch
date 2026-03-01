import SwiftUI

// MARK: - Animation State

enum AnimationState: String, CaseIterable {
    case idle
    case walk
    case eat
    case happy
    case sleep
    case breed
    case hatch
    case sparkle
    case shimmer

    var frameCount: Int {
        switch self {
        case .idle: return 4
        case .walk: return 4
        case .eat: return 3
        case .happy: return 3
        case .sleep: return 2
        case .breed: return 4
        case .hatch: return 6
        case .sparkle: return 4
        case .shimmer: return 6
        }
    }

    var fps: Double {
        switch self {
        case .idle: return 4
        case .walk: return 8
        case .eat: return 6
        case .happy: return 6
        case .sleep: return 2
        case .breed: return 4
        case .hatch: return 8
        case .sparkle: return 6
        case .shimmer: return 8
        }
    }

    var row: Int {
        switch self {
        case .idle: return 0
        case .walk: return 1
        case .eat: return 2
        case .happy: return 3
        case .sleep: return 4
        case .breed: return 0
        case .hatch: return 0
        case .sparkle: return 0
        case .shimmer: return 0
        }
    }
}

// MARK: - Sprite Sheet Config (kept for future real sprite sheet integration)

struct SpriteSheetConfig {
    let frameWidth: CGFloat
    let frameHeight: CGFloat
    let columns: Int
    let rows: Int
    let fps: Double

    static func config(for sizeTier: SizeTier) -> SpriteSheetConfig {
        let size: CGFloat
        switch sizeTier {
        case .tiny: size = 8
        case .small: size = 16
        case .normal: size = 32
        case .large: size = 48
        case .giant: size = 64
        }
        return SpriteSheetConfig(
            frameWidth: size,
            frameHeight: size,
            columns: 4,
            rows: 5,
            fps: 4
        )
    }
}

// MARK: - SpriteView

struct SpriteView: View {
    let animal: Animal
    var animationState: AnimationState = .idle
    var frameSize: CGFloat = 64

    @State private var shimmerPhase: CGFloat = 0
    @State private var isVisible = false

    private var scaledSize: CGFloat {
        frameSize * animal.size.spriteScale
    }

    private var bgColor: Color {
        switch animal.grade {
        case .common:    return Color(hex: 0xF0EDE8)
        case .uncommon:  return Color(hex: 0xE8F5E9)
        case .rare:      return Color(hex: 0xE3F2FD)
        case .epic:      return Color(hex: 0xF3E5F5)
        case .legendary: return Color(hex: 0xFFFDE7)
        }
    }

    private var borderColor: Color {
        animal.grade.color
    }

    var body: some View {
        ZStack {
            // Background bubble
            RoundedRectangle(cornerRadius: scaledSize * 0.28)
                .fill(bgColor)
                .overlay(
                    RoundedRectangle(cornerRadius: scaledSize * 0.28)
                        .stroke(borderColor.opacity(0.6), lineWidth: animal.grade >= .rare ? 2 : 1)
                )

            // Variant glow rings
            variantGlow

            // Pixel art sprite — PixelSpriteView falls back to Color.clear if data not yet loaded
            PixelSpriteView(animal: animal, animationState: animationState, frameSize: scaledSize * 0.78)

            // Shiny rainbow shimmer
            if animal.colorVariant == .shiny && isVisible {
                RoundedRectangle(cornerRadius: scaledSize * 0.28)
                    .fill(
                        AngularGradient(
                            colors: [.red, .orange, .yellow, .green, .blue, .purple, .red],
                            center: .center,
                            startAngle: .degrees(shimmerPhase),
                            endAngle: .degrees(shimmerPhase + 360)
                        )
                    )
                    .opacity(0.18)
                    .allowsHitTesting(false)
            }

            // Melanistic dark tint
            if animal.colorVariant == .melanistic {
                RoundedRectangle(cornerRadius: scaledSize * 0.28)
                    .fill(Color.black.opacity(0.22))
                    .allowsHitTesting(false)
            }

            // Sleep zzz — pixel-dot style
            if animationState == .sleep {
                ZStack {
                    ForEach(Array(zip([0, 1, 2], ["z", "z", "z"])), id: \.0) { index, letter in
                        Text(letter)
                            .font(.system(size: scaledSize * 0.13, weight: .black, design: .monospaced))
                            .foregroundColor(Color(hex: 0x7BB8E8))
                            .offset(
                                x: scaledSize * (0.22 + CGFloat(index) * 0.07),
                                y: -(scaledSize * (0.22 + CGFloat(index) * 0.09))
                            )
                    }
                }
                .allowsHitTesting(false)
            }

            // Happy sparkle — pixel-dot star
            if animationState == .happy || animationState == .sparkle {
                ZStack {
                    ForEach([
                        (x: CGFloat(0.32), y: CGFloat(-0.32), size: CGFloat(4)),
                        (x: CGFloat(0.40), y: CGFloat(-0.20), size: CGFloat(3)),
                        (x: CGFloat(0.24), y: CGFloat(-0.40), size: CGFloat(2)),
                    ], id: \.size) { dot in
                        RoundedRectangle(cornerRadius: 0)
                            .fill(Color(hex: 0xFFD700))
                            .frame(width: dot.size, height: dot.size)
                            .offset(x: scaledSize * dot.x, y: scaledSize * dot.y)
                    }
                }
                .allowsHitTesting(false)
            }
        }
        .frame(width: scaledSize, height: scaledSize)
        .onAppear {
            isVisible = true
            startIdleAnimation()
        }
        .onDisappear {
            isVisible = false
            shimmerPhase = 0
        }
    }

    // MARK: - Shiny card shimmer

    private func startIdleAnimation() {
        guard animal.colorVariant == .shiny else { return }
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            shimmerPhase = 360
        }
    }

    // MARK: - Variant glow rings

    @ViewBuilder
    private var variantGlow: some View {
        switch animal.colorVariant {
        case .golden:
            RoundedRectangle(cornerRadius: scaledSize * 0.28)
                .stroke(
                    LinearGradient(
                        colors: [Color(hex: 0xFFD700), Color(hex: 0xFFA000), Color(hex: 0xFFD700)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2.5
                )
        case .albino:
            RoundedRectangle(cornerRadius: scaledSize * 0.28)
                .stroke(Color(hex: 0xFF9999).opacity(0.7), lineWidth: 2)
        default:
            EmptyView()
        }
    }
}

// MARK: - Color Hex Extension

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}
