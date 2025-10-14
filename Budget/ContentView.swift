//
//  ContentView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 03/10/25.
//


import SwiftUI

struct ContentView: View {
    @State private var isActive = false

    var body: some View {
        // Use an if/else statement to show the correct view
        if isActive {
            BudgetTabView()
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
