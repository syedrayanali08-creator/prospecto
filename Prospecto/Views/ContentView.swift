//
//  ContentView.swift
//  Prospecto
//
//  Created by Syed Rayan Ali on 2026-03-07.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var engine = ScholarshipEngine()
    @AppStorage("isDarkMode") private var isDarkMode = false

    var body: some View {
        TabView {
            RoadmapView()
                .tabItem {
                    Label("Roadmap", systemImage: "map")
                }

            InboxView()
                .tabItem {
                    Label("Inbox", systemImage: "tray")
                }

            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            PersonalProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person")
                }

            SettingsView(isDarkMode: $isDarkMode)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .environmentObject(engine)
        .tint(.red)
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}

#Preview {
    ContentView()
}
