import SwiftUI

struct WatchStepsView: View {
    @EnvironmentObject var connectivity: WatchConnectivityService

    var progress: Double {
        min(Double(connectivity.steps) / Double(connectivity.goal), 1.0)
    }

    var ringColor: Color {
        if progress >= 1.0 { return .green }
        if progress >= 0.75 { return .blue }
        if progress >= 0.5 { return .orange }
        return .red
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.25), lineWidth: 9)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.6), value: progress)

                VStack(spacing: 0) {
                    Text("\(connectivity.steps)")
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .contentTransition(.numericText())
                        .animation(.spring(), value: connectivity.steps)
                    Text("steps")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 100, height: 100)

            Text("Goal: \(connectivity.goal)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            // Mood pill
            Text(connectivity.mood.displayName)
                .font(.system(.caption2, design: .rounded, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(Capsule().fill(connectivity.mood.color.opacity(0.75)))
        }
        .padding(6)
    }
}
