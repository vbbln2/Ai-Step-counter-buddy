import Foundation
import Observation

@Observable
@MainActor
class WatchCompanionViewModel {
    var steps: Int = 0
    var mood: CompanionMood = .okay
    var phrase: String = "Loading..."
    var goal: Int = 10000
    var isPhoneReachable: Bool = false

    var progressFraction: Double {
        min(Double(steps) / Double(goal), 1.0)
    }

    var stepsRemaining: Int {
        max(goal - steps, 0)
    }

    func update(from service: WatchConnectivityService) {
        steps = service.steps
        mood = service.mood
        phrase = service.phrase
        goal = service.goal
        isPhoneReachable = service.isPhoneReachable
    }
}
