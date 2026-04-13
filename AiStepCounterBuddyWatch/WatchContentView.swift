import SwiftUI

struct WatchContentView: View {
    @EnvironmentObject var connectivity: WatchConnectivityService

    var body: some View {
        TabView {
            WatchCompanionView()
            WatchStepsView()
        }
        .tabViewStyle(.carousel)
    }
}
