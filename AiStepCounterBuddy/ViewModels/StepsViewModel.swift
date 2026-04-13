import Foundation
import Observation

@Observable
@MainActor
class StepsViewModel {
    var steps: Int = 0
    var goal: Int = 10000
    var weeklyRecords: [DailyStepRecord] = []
    var sevenDayAverage: Int = 0
    var bestDaySteps: Int = 0
    var streak: Int = 0

    private let history = StepHistory()

    var goalPercent: Int {
        min(Int(Double(steps) / Double(goal) * 100), 100)
    }

    var progressFraction: Double {
        min(Double(steps) / Double(goal), 1.0)
    }

    func update(steps: Int, history historyService: StepHistory) {
        self.steps = steps
        self.goal = UserDefaults.standard.integer(forKey: "dailyGoal") > 0
            ? UserDefaults.standard.integer(forKey: "dailyGoal")
            : 10000

        sevenDayAverage = historyService.averageSteps(lastDays: 7)
        bestDaySteps = historyService.bestDay()
        streak = historyService.currentStreak(goal: goal)
        weeklyRecords = Array(historyService.records.prefix(7))
    }
}
