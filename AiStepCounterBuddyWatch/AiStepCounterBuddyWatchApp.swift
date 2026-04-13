import SwiftUI

@main
struct AiStepCounterBuddyWatchApp: App {
    @StateObject private var watchConnService = WatchConnectivityService()

    var body: some Scene {
        WindowGroup {
            WatchContentView()
                .environmentObject(watchConnService)
        }
    }
}
