//
//  ContentView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 06/10/25.
//


import SwiftUI


struct SplashView: View {
    var body: some View {
        // Use a ZStack to ensure the background covers the whole area
        ZStack {
            Color(.black)

            VStack(spacing: 0) {
                SinebowPane()

                SinebowPane(timeOffset: 100)
                    .rotationEffect(.degrees(180))
            }

            // Static content over the animated background — kept outside the
            // per-frame TimelineView scope so it isn't invalidated at 120Hz
            Text("बजट")
                .font(.system(size: 100, weight: .heavy, design: .rounded))
                .foregroundColor(.white.opacity(0.9))
                .shadow(radius: 5)
        }
        // Ignore safe area to cover the entire device screen
        .ignoresSafeArea()
    }
}

// Shader leaf — scopes the .animation timeline to just this rectangle
private struct SinebowPane: View {
    var timeOffset: Double = 0
    private let start = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = start.distance(to: timeline.date) + timeOffset

            Rectangle()
                .visualEffect { content, proxy in
                    content
                        .colorEffect(ShaderLibrary.sinebow(
                            .float2(proxy.size),
                            .float(time)
                        )
                    )
                }
                // Ensure it fills the available screen space
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
