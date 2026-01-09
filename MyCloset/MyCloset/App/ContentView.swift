//
//  ContentView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    let currentUser: UserProfile
    let onLogout: () -> Void
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ClosetView()
                .tabItem {
                    Label("衣橱", systemImage: "tshirt.fill")
                }
                .tag(0)
            
            CalendarView()
                .tabItem {
                    Label("穿搭", systemImage: "calendar")
                }
                .tag(1)
            
            SettingsView(onLogout: onLogout)
                .tabItem {
                    Label("设置", systemImage: "gear")
                }
                .tag(2)
        }
        .environment(\.currentUser, currentUser)
    }
}

#Preview {
    // Preview helper
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: UserProfile.self, ClothingItem.self, DailyOutfit.self, configurations: config)
    let user = UserProfile(name: "Demo User")
    container.mainContext.insert(user)
    
    return ContentView(currentUser: user, onLogout: {})
        .modelContainer(container)
}
