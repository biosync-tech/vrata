import SwiftUI

@main
struct VrataApp: App {
    @State private var appState = AppState()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
                .preferredColorScheme(.dark)
                .task {
                    // Set up SwiftData persistence (container retained by AppState)
                    appState.setupPersistence()
                    
                    // Restore persisted data
                    appState.loadUserStats()
                    appState.restoreActiveFast()
                    
                    // Wait for GPS fix (up to 5s), then calculate panchang
                    await appState.locationManager.requestLocationAndWait()
                    await appState.loadPanchangData()
                }
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        // Handle StartFastIntent deep-link from Siri
                        if let fastTypeId = UserDefaults.standard.string(forKey: "intent_startFastTypeId") {
                            UserDefaults.standard.removeObject(forKey: "intent_startFastTypeId")
                            appState.intentFastTypeId = fastTypeId
                            appState.selectedTab = 1
                        }
                        // Re-sync elapsed fast time immediately — timer pauses in background
                        // so fastElapsedSeconds must be recalculated from the persisted start time.
                        if let start = appState.fastStartTime {
                            appState.fastElapsedSeconds = Int(Date().timeIntervalSince(start))
                        }
                        // Safety-net: if state was lost (e.g. memory pressure), restore from UserDefaults.
                        if appState.activeFast == nil {
                            appState.restoreActiveFast()
                        }
                        Task {
                            await appState.notificationService.refreshAuthorizationStatus()
                            await appState.refreshIfNeeded()
                        }
                    }
                    if newPhase == .background {
                        appState.saveUserStats()
                    }
                }
                .onChange(of: appState.locationManager.locationUpdateCount) {
                    // Recalculate panchang when a new GPS fix arrives
                    Task {
                        await appState.loadPanchangData()
                    }
                }
        }
    }
}
