import SwiftUI

// Scaled-down version of PixelCharacterView optimized for the watch's small screen.
struct WatchPixelCharacterView: View {
    let mood: CompanionMood
    var size: CGFloat = 54

    @State private var isFloating = false
    @State private var breathScale: CGFloat = 1.0
    @State private var isShaking = false
    @State private var isBlinking = false

    var body: some View {
        ZStack {
            // Body
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(
                    LinearGradient(
                        colors: [mood.color.opacity(0.95), mood.color.opacity(0.72)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size * 0.76, height: size * 0.86)
                .shadow(color: mood.color.opacity(0.45), radius: 6, x: 0, y: 3)

            // Eyes
            HStack(spacing: size * 0.17) {
                WatchEyeView(isBlinking: isBlinking, mood: mood, size: size)
                WatchEyeView(isBlinking: isBlinking, mood: mood, size: size)
            }
            .offset(y: -size * 0.08)

            // Simple mouth
            WatchMouthView(mood: mood, size: size)
                .offset(y: size * 0.13)

            // Blush (happy/thriving)
            if mood == .happy || mood == .thriving {
                HStack(spacing: size * 0.45) {
                    Ellipse()
                        .fill(Color.pink.opacity(0.38))
                        .frame(width: size * 0.15, height: size * 0.08)
                    Ellipse()
                        .fill(Color.pink.opacity(0.38))
                        .frame(width: size * 0.15, height: size * 0.08)
                }
                .offset(y: size * 0.09)
            }
        }
        .frame(width: size, height: size)
        .scaleEffect(breathScale)
        .offset(y: isFloating ? -3 : 0)
        .rotationEffect(.degrees(isShaking ? -3 : 0))
        .onAppear { startAnimations() }
        .onChange(of: mood) { _, _ in
            withAnimation(.easeOut(duration: 0.2)) {
                isFloating = false
                isShaking = false
                breathScale = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                startAnimations()
            }
        }
    }

    private func startAnimations() {
        switch mood {
        case .dying:
            withAnimation(.easeInOut(duration: 0.15).repeatForever(autoreverses: true)) { isShaking = true }
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) { breathScale = 1.02 }
        case .weak:
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) { breathScale = 1.04 }
        case .okay:
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) { breathScale = 1.05; isFloating = true }
        case .happy:
            withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) { isFloating = true; breathScale = 1.07 }
        case .thriving:
            withAnimation(.spring(response: 0.8, dampingFraction: 0.5).repeatForever(autoreverses: true)) { isFloating = true; breathScale = 1.10 }
        }

        Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Double.random(in: 3.0...6.0)))
                withAnimation(.easeInOut(duration: 0.09)) { isBlinking = true }
                try? await Task.sleep(for: .milliseconds(110))
                withAnimation(.easeInOut(duration: 0.09)) { isBlinking = false }
            }
        }
    }
}

struct WatchEyeView: View {
    let isBlinking: Bool
    let mood: CompanionMood
    let size: CGFloat

    var body: some View {
        if mood == .dying {
            ZStack {
                RoundedRectangle(cornerRadius: 1)
                    .frame(width: size * 0.18, height: 2)
                    .rotationEffect(.degrees(45))
                RoundedRectangle(cornerRadius: 1)
                    .frame(width: size * 0.18, height: 2)
                    .rotationEffect(.degrees(-45))
            }
            .foregroundColor(.white.opacity(0.65))
        } else {
            Ellipse()
                .frame(width: size * 0.16, height: isBlinking ? 1.5 : size * 0.19)
                .foregroundColor(.white.opacity(0.9))
                .animation(.easeInOut(duration: 0.09), value: isBlinking)
        }
    }
}

struct WatchMouthView: View {
    let mood: CompanionMood
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let cx = canvasSize.width / 2
            let cy = canvasSize.height / 2
            var path = Path()

            switch mood {
            case .dying:
                path.addArc(center: CGPoint(x: cx, y: cy - 3), radius: 5,
                            startAngle: .degrees(200), endAngle: .degrees(340), clockwise: true)
            case .weak:
                path.move(to: CGPoint(x: cx - 5, y: cy))
                path.addLine(to: CGPoint(x: cx + 5, y: cy))
            case .okay:
                path.addArc(center: CGPoint(x: cx, y: cy - 2), radius: 5,
                            startAngle: .degrees(20), endAngle: .degrees(160), clockwise: false)
            case .happy, .thriving:
                path.addArc(center: CGPoint(x: cx, y: cy - 4), radius: 7,
                            startAngle: .degrees(15), endAngle: .degrees(165), clockwise: false)
                if mood == .thriving { path.closeSubpath() }
            }

            context.stroke(path, with: .color(.white.opacity(0.88)), lineWidth: 2.0)
            if mood == .thriving {
                context.fill(path, with: .color(.white.opacity(0.2)))
            }
        }
        .frame(width: size * 0.55, height: size * 0.28)
    }
}
