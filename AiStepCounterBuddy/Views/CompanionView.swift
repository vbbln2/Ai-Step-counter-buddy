import SwiftUI

struct CompanionView: View {
    @EnvironmentObject var healthKit: HealthKitService
    @EnvironmentObject var watchService: WatchConnectivityService
    @EnvironmentObject var claudeService: ClaudeAPIService
    @State private var vm = CompanionViewModel()
    @State private var showingHint = false

    var body: some View {
        ZStack {
            // Dynamic mood-based gradient background
            LinearGradient(
                colors: vm.state.mood.backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 1.4), value: vm.state.mood)

            ScrollView {
                VStack(spacing: 28) {
                    // Step count header
                    VStack(spacing: 4) {
                        Text("\(vm.state.steps)")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .contentTransition(.numericText())
                            .animation(.spring(), value: vm.state.steps)

                        Text("steps today")
                            .font(.callout)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.top, 20)

                    // Speech bubble (above Pixel)
                    SpeechBubbleView(
                        text: vm.state.currentPhrase,
                        isLoading: vm.isLoadingPhrase,
                        error: vm.phraseError
                    )
                    .animation(.easeInOut(duration: 0.3), value: vm.state.currentPhrase)

                    // Pixel character
                    PixelCharacterView(mood: vm.state.mood, size: 120)
                        .animation(.easeInOut(duration: 0.5), value: vm.state.mood)

                    // Mood status badge
                    MoodBadgeView(mood: vm.state.mood)

                    // Goal progress bar
                    VStack(spacing: 8) {
                        HStack {
                            Text("Daily Goal")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                            Spacer()
                            Text("\(vm.state.steps) / \(vm.state.goal)")
                                .font(.caption.monospacedDigit())
                                .foregroundColor(.white.opacity(0.7))
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(.white.opacity(0.2))
                                    .frame(height: 8)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(vm.state.mood.color)
                                    .frame(
                                        width: geo.size.width * min(Double(vm.state.steps) / Double(vm.state.goal), 1.0),
                                        height: 8
                                    )
                                    .animation(.spring(response: 0.6), value: vm.state.steps)
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding(.horizontal)

                    // Next milestone hint
                    if vm.state.mood != .thriving {
                        let stepsLeft = vm.state.mood.nextMilestone - vm.state.steps
                        if stepsLeft > 0 {
                            Text("\(stepsLeft) more steps to level up Pixel!")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.65))
                                .multilineTextAlignment(.center)
                        }
                    } else {
                        Text("Pixel is at max happiness! :D")
                            .font(.caption)
                            .foregroundColor(vm.state.mood.color)
                            .multilineTextAlignment(.center)
                    }

                    // Ask Pixel button
                    Button {
                        Task { await vm.loadPhrase() }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "bubble.left.fill")
                            Text("Ask Pixel")
                        }
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(.white.opacity(0.18))
                        )
                    }
                    .disabled(vm.isLoadingPhrase)
                    .opacity(vm.isLoadingPhrase ? 0.5 : 1.0)

                    Spacer(minLength: 20)
                }
                .padding(.horizontal)
            }
        }
        .onAppear {
            vm.injectServices(healthKit: healthKit, watch: watchService, claude: claudeService)
        }
        .onChange(of: healthKit.todaySteps) { _, newSteps in
            vm.onStepsChanged(newSteps)
        }
    }
}

// MARK: - Mood Badge

struct MoodBadgeView: View {
    let mood: CompanionMood

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: mood.systemIconName)
                .font(.caption)
                .foregroundColor(mood == .dying ? .red : mood.color)
            Text(mood.displayName)
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundColor(.white)
            Text("·")
                .foregroundColor(.white.opacity(0.5))
            Text(mood.stepRange)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(.white.opacity(0.12))
        )
    }
}
