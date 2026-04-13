import Foundation

struct CompanionState: Codable {
    var mood: CompanionMood
    var steps: Int
    var goal: Int
    var lastUpdated: Date
    var currentPhrase: String
    var lastPhraseDate: Date

    static let defaultsKey = "companionState"

    static func makeDefault() -> CompanionState {
        CompanionState(
            mood: .okay,
            steps: 0,
            goal: UserDefaults.standard.integer(forKey: "dailyGoal") == 0
                ? 10000
                : UserDefaults.standard.integer(forKey: "dailyGoal"),
            lastUpdated: Date(),
            currentPhrase: CompanionMood.okay.fallbackPhrase,
            lastPhraseDate: .distantPast
        )
    }

    static func load() -> CompanionState {
        guard
            let data = UserDefaults.standard.data(forKey: defaultsKey),
            let state = try? JSONDecoder().decode(CompanionState.self, from: data)
        else {
            return makeDefault()
        }
        // Reset steps if saved state is from a previous calendar day
        let calendar = Calendar.current
        if !calendar.isDateInToday(state.lastUpdated) {
            var fresh = state
            fresh.steps = 0
            fresh.mood = .dying
            fresh.currentPhrase = CompanionMood.dying.fallbackPhrase
            fresh.lastUpdated = Date()
            return fresh
        }
        return state
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: Self.defaultsKey)
    }
}
