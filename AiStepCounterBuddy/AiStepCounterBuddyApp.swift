import SwiftUI

@main
struct AiStepCounterBuddyApp: App {
    @StateObject private var healthKitService = HealthKitService()
    @StateObject private var watchService = WatchConnectivityService()
    private let claudeService = ClaudeAPIService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(healthKitService)
                .environmentObject(watchService)
                .environmentObject(claudeService)
        }
    }
}
