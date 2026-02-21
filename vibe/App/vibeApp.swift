//
//  vibeApp.swift
//  vibe
//
//  Created by Eleah Joy Melchor on 2/17/26.
//

import SwiftUI
import SwiftData

@main
struct vibeApp: App {
    @StateObject var auth = AuthManager()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            VibeLandingPage()
            if auth.isLoggedIn {
                Text("Logged in!")
            } else {
                SplashScreen()
            }
        }
        .environmentObject(auth)
        .modelContainer(sharedModelContainer)
    }
}
