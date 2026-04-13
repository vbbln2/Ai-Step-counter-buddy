import SwiftUI

struct SpeechBubbleView: View {
    let text: String
    let isLoading: Bool
    let error: String?

    @State private var dotOpacities: [Double] = [0.3, 0.3, 0.3]
    @State private var dotAnimTask: Task<Void, Never>? = nil

    var body: some View {
        VStack(spacing: 0) {
            bubbleContent
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 3)
                )
                .frame(maxWidth: 280)

            // Tail pointing downward toward Pixel
            Triangle()
                .fill(Color(.systemBackground))
                .frame(width: 18, height: 11)
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 2)
        }
        .onChange(of: isLoading) { _, loading in
            if loading { startDotAnimation() } else { dotAnimTask?.cancel() }
        }
    }

    @ViewBuilder
    private var bubbleContent: some View {
        if isLoading {
            HStack(spacing: 6) {
                ForEach(0..<3) { i in
                    Circle()
                        .frame(width: 7, height: 7)
                        .foregroundColor(.gray.opacity(dotOpacities[i]))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .onAppear { startDotAnimation() }
        } else if let errorMsg = error {
            Text(errorMsg)
                .font(.caption)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
        } else {
            Text(text)
                .font(.system(.body, design: .rounded))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
                .id(text)  // Force transition when text changes
        }
    }

    private func startDotAnimation() {
        dotAnimTask?.cancel()
        dotAnimTask = Task {
            var phase = 0
            while !Task.isCancelled {
                withAnimation(.easeInOut(duration: 0.35)) {
                    dotOpacities = [0.3, 0.3, 0.3]
                    dotOpacities[phase % 3] = 1.0
                }
                try? await Task.sleep(for: .milliseconds(380))
                phase += 1
            }
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
