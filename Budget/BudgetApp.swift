//
//  BudgetApp.swift
//  Budget
//
//  Created by Saurabh Dhingra on 03/10/25.
//

import SwiftUI

@main
struct BudgetApp: App {
    @StateObject private var authService = AuthService.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .active {
                authService.refreshIfNeeded()
            }
        }
    }
}
