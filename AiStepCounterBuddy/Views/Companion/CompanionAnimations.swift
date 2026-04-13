import SwiftUI

// MARK: - Eye View

struct EyeView: View {
    let isBlinking: Bool
    let mood: CompanionMood

    var body: some View {
        if mood == .dying {
            // X-shaped eyes for "dead" appearance
            ZStack {
                RoundedRectangle(cornerRadius: 1)
                    .frame(width: 14, height: 3)
                    .rotationEffect(.degrees(45))
                RoundedRectangle(cornerRadius: 1)
                    .frame(width: 14, height: 3)
                    .rotationEffect(.degrees(-45))
            }
            .foregroundColor(.white.opacity(0.65))
        } else {
            // Normal eye: oval that squishes to a line when blinking
            Ellipse()
                .frame(width: 13, height: isBlinking ? 2 : 15)
                .foregroundColor(.white.opacity(0.92))
                .animation(.easeInOut(duration: 0.09), value: isBlinking)
        }
    }
}

// MARK: - Mouth View

struct MouthView: View {
    let mood: CompanionMood

    var body: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let cy = size.height / 2
            var path = Path()

            switch mood {
            case .dying:
                // Sad frown arc
                path.addArc(
                    center: CGPoint(x: cx, y: cy - 5),
                    radius: 9,
                    startAngle: .degrees(200),
                    endAngle: .degrees(340),
                    clockwise: true
                )
            case .weak:
                // Flat line
                path.move(to: CGPoint(x: cx - 9, y: cy))
                path.addLine(to: CGPoint(x: cx + 9, y: cy))
            case .okay:
                // Tiny smile
                path.addArc(
                    center: CGPoint(x: cx, y: cy - 3),
                    radius: 8,
                    startAngle: .degrees(20),
                    endAngle: .degrees(160),
                    clockwise: false
                )
            case .happy:
                // Medium smile
                path.addArc(
                    center: CGPoint(x: cx, y: cy - 6),
                    radius: 11,
                    startAngle: .degrees(20),
                    endAngle: .degrees(160),
                    clockwise: false
                )
            case .thriving:
                // Open-mouth grin
                path.addArc(
                    center: CGPoint(x: cx, y: cy - 6),
                    radius: 13,
                    startAngle: .degrees(15),
                    endAngle: .degrees(165),
                    clockwise: false
                )
                path.closeSubpath()
            }

            context.stroke(path, with: .color(.white.opacity(0.88)), lineWidth: 2.8)
            if mood == .thriving {
                context.fill(path, with: .color(.white.opacity(0.25)))
            }
        }
        .frame(width: 44, height: 24)
    }
}

// MARK: - Sparkle Particles (Thriving state)

struct SparkleParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var opacity: Double
    var scale: CGFloat
    var rotation: Double
}

struct SparkleView: View {
    @State private var particles: [SparkleParticle] = []
    private let timer = Timer.publish(every: 0.55, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                Text("✦")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.yellow.opacity(0.85))
                    .scaleEffect(p.scale)
                    .opacity(p.opacity)
                    .rotationEffect(.degrees(p.rotation))
                    .position(x: p.x, y: p.y)
            }
        }
        .onReceive(timer) { _ in emit() }
    }

    private func emit() {
        let newParticle = SparkleParticle(
            x: CGFloat.random(in: 10...150),
            y: CGFloat.random(in: 10...150),
            opacity: Double.random(in: 0.6...1.0),
            scale: CGFloat.random(in: 0.6...1.4),
            rotation: Double.random(in: 0...360)
        )
        particles.append(newParticle)

        withAnimation(.easeOut(duration: 1.2)) {
            if let idx = particles.firstIndex(where: { $0.id == newParticle.id }) {
                particles[idx].opacity = 0
                particles[idx].scale = 0.1
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            particles.removeAll { $0.id == newParticle.id }
        }
    }
}
