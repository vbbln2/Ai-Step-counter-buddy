import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var healthKit: HealthKitService
    @State private var history = StepHistory()
    @State private var vm: HistoryViewModel

    init() {
        let h = StepHistory()
        _history = State(initialValue: h)
        _vm = State(initialValue: HistoryViewModel(history: h))
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let dayHeaders = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Summary stats
                    HStack(spacing: 0) {
                        summaryItem(value: "\(vm.totalDaysTracked)", label: "Days Tracked")
                        Divider().frame(height: 40)
                        summaryItem(value: "\(vm.daysGoalReached)", label: "Goals Reached")
                        Divider().frame(height: 40)
                        summaryItem(
                            value: vm.totalDaysTracked > 0
                                ? "\(Int(Double(vm.daysGoalReached) / Double(vm.totalDaysTracked) * 100))%"
                                : "—",
                            label: "Success Rate"
                        )
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
                    .padding(.horizontal)

                    // Calendar grid - last 30 days
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Last 30 Days")
                            .font(.headline)
                            .padding(.horizontal)

                        // Day-of-week headers
                        HStack {
                            ForEach(dayHeaders, id: \.self) { d in
                                Text(d)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.horizontal)

                        // Day cells
                        LazyVGrid(columns: columns, spacing: 4) {
                            ForEach(0..<vm.last30Days.count, id: \.self) { i in
                                DayCell(record: vm.last30Days[i], index: i)
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Mood legend
                    MoodLegendView()
                        .padding(.horizontal)

                    // Recent list
                    if !vm.allRecords.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recent Days")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(vm.allRecords.prefix(14)) { record in
                                RecordRowView(record: record)
                                    .padding(.horizontal)
                            }
                        }
                    }

                    Spacer(minLength: 20)
                }
                .padding(.vertical)
            }
            .navigationTitle("History")
            .onAppear { vm.refresh() }
            .onChange(of: healthKit.todaySteps) { _, steps in
                let goal = UserDefaults.standard.integer(forKey: "dailyGoal") > 0
                    ? UserDefaults.standard.integer(forKey: "dailyGoal") : 10000
                history.addOrUpdate(steps: steps, goal: goal)
                vm.refresh()
            }
        }
    }

    private func summaryItem(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(.title3, design: .rounded, weight: .bold))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Day Cell

struct DayCell: View {
    let record: DailyStepRecord?
    let index: Int

    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(cellColor)
            .frame(height: 38)
            .overlay(
                VStack(spacing: 1) {
                    Text(dayNumber)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(record != nil ? .white : .secondary)
                }
            )
    }

    private var cellColor: Color {
        guard let record else { return Color.gray.opacity(0.12) }
        return record.mood.color.opacity(0.75)
    }

    private var dayNumber: String {
        let calendar = Calendar.current
        guard let date = calendar.date(byAdding: .day, value: -index, to: calendar.startOfDay(for: Date())) else { return "" }
        return "\(calendar.component(.day, from: date))"
    }
}

// MARK: - Record Row

struct RecordRowView: View {
    let record: DailyStepRecord

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(record.mood.color)
                .frame(width: 4, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(record.date, style: .date)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Text(record.mood.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(record.steps)")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundColor(record.mood.color)
                if record.goalAchieved {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

// MARK: - Mood Legend

struct MoodLegendView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Color Guide")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                ForEach(CompanionMood.allCases, id: \.rawValue) { mood in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(mood.color)
                            .frame(width: 10, height: 10)
                        Text(mood.displayName)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.secondarySystemBackground))
        )
    }
}
