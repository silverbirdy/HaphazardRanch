import SwiftUI

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var isAnimating = false

    private let colors: [Color] = [
        Color(hex: 0xFFD700), Color(hex: 0xFF6B35), Color(hex: 0x4CAF50),
        Color(hex: 0x2196F3), Color(hex: 0x9C27B0), Color(hex: 0xFF4081),
        Color(hex: 0x00BCD4), Color(hex: 0xFFC107),
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(particle.color)
                        .frame(width: particle.size.width, height: particle.size.height)
                        .rotationEffect(.degrees(isAnimating ? particle.spinEnd : particle.spinStart))
                        .position(
                            x: isAnimating ? particle.endX : particle.startX,
                            y: isAnimating ? geo.size.height + 20 : particle.startY
                        )
                        .opacity(isAnimating ? 0 : 1)
                }
            }
            .onAppear {
                particles = generateParticles(in: geo.size)
                withAnimation(.easeIn(duration: 3.0)) {
                    isAnimating = true
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func generateParticles(in size: CGSize) -> [ConfettiParticle] {
        (0..<40).map { _ in
            let startX = CGFloat.random(in: 0...size.width)
            return ConfettiParticle(
                color: colors.randomElement() ?? .yellow,
                size: CGSize(
                    width: CGFloat.random(in: 6...12),
                    height: CGFloat.random(in: 4...8)
                ),
                startX: startX,
                endX: startX + CGFloat.random(in: -60...60),
                startY: CGFloat.random(in: -40...(-10)),
                spinStart: Double.random(in: 0...180),
                spinEnd: Double.random(in: 360...720)
            )
        }
    }
}

private struct ConfettiParticle: Identifiable {
    let id = UUID()
    let color: Color
    let size: CGSize
    let startX: CGFloat
    let endX: CGFloat
    let startY: CGFloat
    let spinStart: Double
    let spinEnd: Double
}
