import Foundation
import HealthKit

@MainActor
class HealthKitService: ObservableObject {
    private let store = HKHealthStore()
    private let stepType = HKQuantityType(.stepCount)
    private var observerQuery: HKObserverQuery?

    @Published var todaySteps: Int = 0
    @Published var isAuthorized: Bool = false
    @Published var authorizationError: String? = nil

    private var readTypes: Set<HKObjectType> {
        [HKObjectType.quantityType(forIdentifier: .stepCount)!]
    }

    func requestAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            authorizationError = "HealthKit is not available on this device."
            return
        }
        store.requestAuthorization(toShare: [], read: readTypes) { [weak self] success, error in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isAuthorized = success
                if let error {
                    self.authorizationError = error.localizedDescription
                } else if success {
                    self.startObservingSteps()
                    self.fetchTodaySteps()
                }
            }
        }
    }

    private func startObservingSteps() {
        observerQuery = HKObserverQuery(sampleType: stepType, predicate: nil) { [weak self] _, _, error in
            guard error == nil else { return }
            Task { @MainActor [weak self] in
                self?.fetchTodaySteps()
            }
        }
        if let query = observerQuery {
            store.execute(query)
        }
        store.enableBackgroundDelivery(for: stepType, frequency: .immediate) { _, _ in }
    }

    func fetchTodaySteps() {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        let query = HKStatisticsQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { [weak self] _, statistics, _ in
            let steps = statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0
            Task { @MainActor [weak self] in
                self?.todaySteps = Int(steps)
            }
        }
        store.execute(query)
    }

    func fetchHistory(days: Int) async -> [(date: Date, steps: Int)] {
        guard isAuthorized else { return [] }
        let calendar = Calendar.current
        guard
            let endDate = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: Date())),
            let startDate = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: Date()))
        else { return [] }

        let interval = DateComponents(day: 1)
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum,
                anchorDate: startDate,
                intervalComponents: interval
            )
            query.initialResultsHandler = { _, collection, _ in
                var results: [(date: Date, steps: Int)] = []
                collection?.enumerateStatistics(from: startDate, to: endDate) { stats, _ in
                    let steps = Int(stats.sumQuantity()?.doubleValue(for: .count()) ?? 0)
                    results.append((date: stats.startDate, steps: steps))
                }
                continuation.resume(returning: results)
            }
            self.store.execute(query)
        }
    }
}
