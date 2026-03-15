//
//  ContentView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 03/10/25.
//


import SwiftUI

struct ContentView: View {
    @ObservedObject var authService = AuthService.shared
    @State private var isActive = false

    var body: some View {
        // Use an if/else statement to show the correct view
        if isActive {
            if authService.isAuthenticated {
                BudgetTabView()
            }else {
                AuthView()
            }
           
        } else {
            SplashView()
                .task {
                    do {
                        try await Task.sleep(for: .seconds(4))

                        withAnimation {
                            self.isActive = true
                        }
                    } catch {
                        print("Task was cancelled.")
                    }
                }
        }
    }
}

#Preview {
    ContentView()
}
