// ContentView.swift
import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @StateObject private var homeViewModel = DIContainer.shared.makeHomeViewModel()
    @StateObject private var settingsViewModel = DIContainer.shared.makeSettingsViewModel()
    @StateObject private var networkMonitor = DIContainer.shared.networkMonitor
    
    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationView {
                HomeView()
            }
            .tabItem {
                Image(systemName: "house")
                Text("Home")
            }
            .tag(0)

            NavigationView {
                SettingsView()
            }
            .tabItem {
                Image(systemName: "gear")
                Text("Settings")
            }
            .tag(1)
        }
        .environmentObject(homeViewModel)
        .environmentObject(settingsViewModel)
        .environmentObject(networkMonitor)
        .environment(\.colorScheme, colorScheme)
    }

    private var colorScheme: ColorScheme {
        switch DIContainer.shared.configService.appTheme {
        case .light: return .light
        case .dark: return .dark
        case .system: return .light
        }
    }
}
