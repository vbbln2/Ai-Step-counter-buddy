import Foundation
import Observation

@Observable
@MainActor
class CompanionViewModel {
    var state: CompanionState = .load()
    var isLoadingPhrase: Bool = false
    var phraseError: String? = nil

    // Injected by ContentView
    weak var healthKit: HealthKitService?
    weak var watchService: WatchConnectivityService?
    var claudeService: ClaudeAPIService?

    init() {
        // Wire up watch phrase request callback after services are injected
    }

    func injectServices(
        healthKit: HealthKitService,
        watch: WatchConnectivityService,
        claude: ClaudeAPIService
    ) {
        self.healthKit = healthKit
        self.watchService = watch
        self.claudeService = claude

        watch.onPhraseRequested = { [weak self] in
            Task { await self?.loadPhrase() }
        }
    }

    // Called when HealthKit reports a new step count
    func onStepsChanged(_ steps: Int) {
        let newMood = CompanionMood.mood(for: steps)
        let moodChanged = newMood != state.mood

        state.steps = steps
        state.mood = newMood
        state.lastUpdated = Date()

        // Reload daily goal in case it was changed in Settings
        let savedGoal = UserDefaults.standard.integer(forKey: "dailyGoal")
        if savedGoal > 0 { state.goal = savedGoal }

        state.save()

        // Request new phrase when mood upgrades or it's been over 30 minutes
        if moodChanged || shouldRefreshPhrase() {
            Task { await loadPhrase() }
        }

        syncToWatch()
    }

    func loadPhrase() async {
        guard !isLoadingPhrase else { return }
        isLoadingPhrase = true
        phraseError = nil

        do {
            guard let claude = claudeService else {
                state.currentPhrase = state.mood.fallbackPhrase
                isLoadingPhrase = false
                return
            }
            let phrase = try await claude.generatePhrase(
                mood: state.mood,
                steps: state.steps,
                goal: state.goal
            )
            state.currentPhrase = phrase
            state.lastPhraseDate = Date()
            state.save()
            watchService?.sendPhraseUpdate(phrase: phrase)
        } catch ClaudeAPIService.ClaudeError.noAPIKey {
            state.currentPhrase = state.mood.fallbackPhrase
        } catch ClaudeAPIService.ClaudeError.rateLimited {
            // Keep existing phrase silently
        } catch {
            phraseError = error.localizedDescription
            state.currentPhrase = state.mood.fallbackPhrase
        }
        isLoadingPhrase = false
    }

    private func shouldRefreshPhrase() -> Bool {
        Date().timeIntervalSince(state.lastPhraseDate) > 1800  // 30 minutes
    }

    private func syncToWatch() {
        watchService?.sendStepUpdate(
            steps: state.steps,
            mood: state.mood,
            phrase: state.currentPhrase,
            goal: state.goal
        )
    }
}
