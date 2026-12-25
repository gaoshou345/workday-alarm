import SwiftUI

@main
struct WorkdayAlarmApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = AlarmStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            AlarmListView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .tint(ClockTheme.accent)
                .onAppear { store.start() }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { store.handleBecameActive() }
                }
        }
    }
}
