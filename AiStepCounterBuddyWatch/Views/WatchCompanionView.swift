import SwiftUI

struct WatchCompanionView: View {
    @EnvironmentObject var connectivity: WatchConnectivityService
    @State private var vm = WatchCompanionViewModel()
    @State private var showingPhrase = true

    var body: some View {
        ZStack {
            // Mood background
            LinearGradient(
                colors: vm.mood.backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 1.2), value: vm.mood)

            VStack(spacing: 6) {
                // Step count
                HStack(spacing: 3) {
                    Image(systemName: "figure.walk")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.8))
                    Text("\(vm.steps)")
                        .font(.system(.callout, design: .rounded, weight: .bold))
                        .foregroundColor(.white)
                        .contentTransition(.numericText())
                        .animation(.spring(), value: vm.steps)
                }

                // Pixel character
                WatchPixelCharacterView(mood: vm.mood, size: 52)
                    .animation(.easeInOut(duration: 0.4), value: vm.mood)

                // Phrase (truncated for watch screen)
                Text(vm.phrase)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 4)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.4), value: vm.phrase)
            }
            .padding(8)
        }
        .onTapGesture {
            connectivity.requestPhrase()
        }
        .onAppear { syncVM() }
        .onChange(of: connectivity.steps) { _, _ in syncVM() }
        .onChange(of: connectivity.phrase) { _, _ in syncVM() }
        .onChange(of: connectivity.mood) { _, _ in syncVM() }
    }

    private func syncVM() {
        vm.update(from: connectivity)
    }
}
