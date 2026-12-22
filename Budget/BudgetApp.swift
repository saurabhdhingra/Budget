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
    @StateObject private var themeManager = ThemeManager.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.resolvedColorScheme)
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .active {
                authService.refreshIfNeeded()
            }
        }
    }
}
