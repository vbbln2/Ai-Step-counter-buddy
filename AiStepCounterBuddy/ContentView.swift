import SwiftUI

struct ContentView: View {
    @EnvironmentObject var healthKit: HealthKitService
    @EnvironmentObject var watchService: WatchConnectivityService
    @EnvironmentObject var claudeService: ClaudeAPIService

    var body: some View {
        TabView {
            CompanionView()
                .tabItem {
                    Label("Pixel", systemImage: "heart.fill")
                }

            StepsProgressView()
                .tabItem {
                    Label("Steps", systemImage: "figure.walk")
                }

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "calendar")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .onAppear {
            healthKit.requestAuthorization()
        }
    }
}
