import Foundation

struct DailyStepRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    var steps: Int
    let goal: Int

    init(id: UUID = UUID(), date: Date, steps: Int, goal: Int) {
        self.id = id
        self.date = date
        self.steps = steps
        self.goal = goal
    }

    var mood: CompanionMood { CompanionMood.mood(for: steps) }
    var goalAchieved: Bool { steps >= goal }
    var goalPercent: Int { min(Int(Double(steps) / Double(goal) * 100), 100) }
}

class StepHistory: ObservableObject {
    @Published var records: [DailyStepRecord] = []
    private let defaultsKey = "stepHistory"

    init() { load() }

    func addOrUpdate(steps: Int, goal: Int, date: Date = Date()) {
        let calendar = Calendar.current
        if let idx = records.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
            records[idx].steps = steps
        } else {
            records.append(DailyStepRecord(date: date, steps: steps, goal: goal))
        }
        records.sort { $0.date > $1.date }
        save()
    }

    func records(forMonth month: Date) -> [DailyStepRecord] {
        let calendar = Calendar.current
        return records.filter { calendar.isDate($0.date, equalTo: month, toGranularity: .month) }
    }

    func averageSteps(lastDays days: Int) -> Int {
        let recent = Array(records.prefix(days))
        guard !recent.isEmpty else { return 0 }
        return recent.map(\.steps).reduce(0, +) / recent.count
    }

    func bestDay() -> Int {
        records.map(\.steps).max() ?? 0
    }

    func currentStreak(goal: Int) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())
        for _ in 0..<records.count {
            if let record = records.first(where: { calendar.isDate($0.date, inSameDayAs: checkDate) }) {
                if record.steps >= goal {
                    streak += 1
                    checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
                } else {
                    break
                }
            } else {
                break
            }
        }
        return streak
    }

    var last30Days: [DailyStepRecord?] {
        let calendar = Calendar.current
        return (0..<30).map { offset -> DailyStepRecord? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: calendar.startOfDay(for: Date())) else { return nil }
            return records.first { calendar.isDate($0.date, inSameDayAs: day) }
        }
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: defaultsKey),
            let saved = try? JSONDecoder().decode([DailyStepRecord].self, from: data)
        else { return }
        records = saved
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(records) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
    }
}
