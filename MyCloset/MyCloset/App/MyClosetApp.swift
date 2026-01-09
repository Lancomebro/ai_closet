//
//  MyClosetApp.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import SwiftData

@main
struct MyClosetApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            UserProfile.self,
            ClothingItem.self,
            DailyOutfit.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("无法创建 ModelContainer: \(error)")
        }
    }()
    
    @State private var currentUser: UserProfile?

    var body: some Scene {
        WindowGroup {
            Group {
                if let user = currentUser {
                    ContentView(currentUser: user) {
                        currentUser = nil
                    }
                } else {
                    UserSelectionView(selectedUser: $currentUser)
                }
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
