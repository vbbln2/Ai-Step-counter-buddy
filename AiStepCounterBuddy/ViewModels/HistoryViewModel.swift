import Foundation
import Observation

@Observable
@MainActor
class HistoryViewModel {
    var last30Days: [DailyStepRecord?] = []
    var allRecords: [DailyStepRecord] = []
    var totalDaysTracked: Int = 0
    var daysGoalReached: Int = 0

    private let history: StepHistory

    init(history: StepHistory) {
        self.history = history
        refresh()
    }

    func refresh() {
        last30Days = history.last30Days
        allRecords = history.records
        totalDaysTracked = history.records.count
        let goal = UserDefaults.standard.integer(forKey: "dailyGoal") > 0
            ? UserDefaults.standard.integer(forKey: "dailyGoal")
            : 10000
        daysGoalReached = history.records.filter { $0.steps >= goal }.count
    }
}
