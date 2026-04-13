import SwiftUI

struct StepsProgressView: View {
    @EnvironmentObject var healthKit: HealthKitService
    @State private var vm = StepsViewModel()
    @State private var history = StepHistory()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Large ring progress
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.2), lineWidth: 22)

                        Circle()
                            .trim(from: 0, to: vm.progressFraction)
                            .stroke(
                                AngularGradient(
                                    colors: ringGradientColors,
                                    center: .center,
                                    startAngle: .degrees(-90),
                                    endAngle: .degrees(270)
                                ),
                                style: StrokeStyle(lineWidth: 22, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .animation(.spring(response: 0.7), value: vm.steps)

                        VStack(spacing: 2) {
                            Text("\(vm.steps)")
                                .font(.system(size: 44, weight: .bold, design: .rounded))
                                .contentTransition(.numericText())
                                .animation(.spring(), value: vm.steps)
                            Text("of \(vm.goal) steps")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                            Text("\(vm.goalPercent)%")
                                .font(.caption)
                                .foregroundColor(ringGradientColors.last ?? .blue)
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(width: 220, height: 220)
                    .padding(.top, 8)

                    // Stats grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatCard(title: "7-Day Avg", value: "\(vm.sevenDayAverage)", unit: "steps")
                        StatCard(title: "Best Day", value: "\(vm.bestDaySteps)", unit: "steps")
                        StatCard(title: "Streak", value: "\(vm.streak)", unit: "days")
                        StatCard(title: "Goal", value: "\(vm.goalPercent)%", unit: "complete")
                    }
                    .padding(.horizontal)

                    // Weekly bar chart
                    if !vm.weeklyRecords.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Last 7 Days")
                                .font(.headline)
                                .padding(.horizontal)

                            WeeklyBarChartView(records: vm.weeklyRecords, goal: vm.goal)
                                .frame(height: 120)
                                .padding(.horizontal)
                        }
                    }

                    Spacer(minLength: 20)
                }
                .padding(.vertical)
            }
            .navigationTitle("Your Progress")
            .onChange(of: healthKit.todaySteps) { _, newSteps in
                history.addOrUpdate(steps: newSteps, goal: vm.goal)
                vm.update(steps: newSteps, history: history)
            }
            .onAppear {
                let goal = UserDefaults.standard.integer(forKey: "dailyGoal") > 0
                    ? UserDefaults.standard.integer(forKey: "dailyGoal") : 10000
                history.addOrUpdate(steps: healthKit.todaySteps, goal: goal)
                vm.update(steps: healthKit.todaySteps, history: history)
            }
        }
    }

    var ringGradientColors: [Color] {
        let fraction = vm.progressFraction
        if fraction >= 1.0 { return [.green, .mint] }
        if fraction >= 0.75 { return [.blue, .cyan] }
        if fraction >= 0.5 { return [.orange, .yellow] }
        return [.red, .orange]
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let unit: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text(unit)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

// MARK: - Weekly Bar Chart

struct WeeklyBarChartView: View {
    let records: [DailyStepRecord]
    let goal: Int

    private let calendar = Calendar.current

    var body: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(Array(records.reversed().enumerated()), id: \.offset) { _, record in
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(barColor(for: record))
                        .frame(height: barHeight(for: record))

                    Text(dayLabel(for: record.date))
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func barHeight(for record: DailyStepRecord) -> CGFloat {
        let maxSteps = max(records.map(\.steps).max() ?? goal, goal)
        let fraction = CGFloat(record.steps) / CGFloat(maxSteps)
        return max(fraction * 100, 4)
    }

    private func barColor(for record: DailyStepRecord) -> Color {
        record.mood.color
    }

    private func dayLabel(for date: Date) -> String {
        if calendar.isDateInToday(date) { return "Today" }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}
