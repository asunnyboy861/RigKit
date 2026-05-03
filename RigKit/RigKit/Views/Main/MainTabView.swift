import SwiftUI
import SwiftData

struct MainTabView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                tabContent
            } else {
                OnboardingView()
            }
        }
    }

    private var tabContent: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "square.grid.2x2")
                }
            JobListView()
                .tabItem {
                    Label("Jobs", systemImage: "wrench.and.screwdriver")
                }
            ClientListView()
                .tabItem {
                    Label("Clients", systemImage: "person.2")
                }
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
    }
}
