import SwiftUI

struct PixelCharacterView: View {
    let mood: CompanionMood
    var size: CGFloat = 110

    @State private var isFloating = false
    @State private var isShaking = false
    @State private var breathScale: CGFloat = 1.0
    @State private var isBlinking = false
    @State private var blinkTask: Task<Void, Never>? = nil

    var body: some View {
        ZStack {
            // Sparkle halo for thriving state
            if mood == .thriving {
                SparkleView()
                    .frame(width: size * 1.5, height: size * 1.5)
            }

            ZStack {
                // Body
                RoundedRectangle(cornerRadius: size * 0.22)
                    .fill(
                        LinearGradient(
                            colors: [mood.color.opacity(0.95), mood.color.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size * 0.75, height: size * 0.85)
                    .shadow(color: mood.color.opacity(0.4), radius: 12, x: 0, y: 6)

                // Eyes
                HStack(spacing: size * 0.16) {
                    EyeView(isBlinking: isBlinking, mood: mood)
                    EyeView(isBlinking: isBlinking, mood: mood)
                }
                .offset(y: -size * 0.08)

                // Mouth
                MouthView(mood: mood)
                    .offset(y: size * 0.12)

                // Blush marks (happy/thriving)
                if mood == .happy || mood == .thriving {
                    HStack(spacing: size * 0.42) {
                        Ellipse()
                            .fill(Color.pink.opacity(0.38))
                            .frame(width: size * 0.16, height: size * 0.09)
                        Ellipse()
                            .fill(Color.pink.opacity(0.38))
                            .frame(width: size * 0.16, height: size * 0.09)
                    }
                    .offset(y: size * 0.08)
                }

                // Sweat drop for dying state
                if mood == .dying {
                    Text("💧")
                        .font(.system(size: size * 0.16))
                        .offset(x: size * 0.3, y: -size * 0.15)
                        .opacity(0.8)
                }
            }
            .scaleEffect(breathScale)
            .offset(y: isFloating ? -size * 0.07 : 0)
            .rotationEffect(.degrees(isShaking ? -4 : 0))
        }
        .frame(width: size, height: size)
        .onAppear { startAnimations() }
        .onChange(of: mood) { _, _ in restartAnimations() }
    }

    private func startAnimations() {
        switch mood {
        case .dying:
            withAnimation(.easeInOut(duration: 0.14).repeatForever(autoreverses: true)) {
                isShaking = true
            }
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                breathScale = 1.02
            }
        case .weak:
            isShaking = false
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                breathScale = 1.04
            }
        case .okay:
            isShaking = false
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                breathScale = 1.05
                isFloating = true
            }
        case .happy:
            isShaking = false
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                isFloating = true
                breathScale = 1.07
            }
        case .thriving:
            isShaking = false
            withAnimation(.spring(response: 0.7, dampingFraction: 0.45).repeatForever(autoreverses: true)) {
                isFloating = true
                breathScale = 1.12
            }
        }
        startBlinking()
    }

    private func restartAnimations() {
        // Reset all animation state
        withAnimation(.easeOut(duration: 0.2)) {
            isFloating = false
            isShaking = false
            breathScale = 1.0
        }
        blinkTask?.cancel()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            startAnimations()
        }
    }

    private func startBlinking() {
        blinkTask?.cancel()
        blinkTask = Task {
            while !Task.isCancelled {
                let wait = Double.random(in: 2.5...5.5)
                try? await Task.sleep(for: .seconds(wait))
                guard !Task.isCancelled else { break }
                withAnimation(.easeInOut(duration: 0.10)) { isBlinking = true }
                try? await Task.sleep(for: .milliseconds(120))
                guard !Task.isCancelled else { break }
                withAnimation(.easeInOut(duration: 0.10)) { isBlinking = false }
            }
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        ForEach(CompanionMood.allCases, id: \.rawValue) { mood in
            VStack {
                PixelCharacterView(mood: mood, size: 80)
                Text(mood.displayName).font(.caption2)
            }
        }
    }
    .padding()
    .background(Color.black)
}
