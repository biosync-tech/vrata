import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState
    
    var body: some View {
        @Bindable var appState = appState
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: "moon.stars.fill")
                    Text("Home")
                }
                .tag(0)
            
            TimerView()
                .tabItem {
                    Image(systemName: "timer")
                    Text("Fast")
                }
                .tag(1)
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person.crop.circle.fill")
                    Text("Profile")
                }
                .tag(2)
        }
        .tint(AppColors.gold)
    }
}

#Preview {
    ContentView()
        .environment(AppState())
}
