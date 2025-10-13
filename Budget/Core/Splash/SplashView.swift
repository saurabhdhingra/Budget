//
//  ContentView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 06/10/25.
//


import SwiftUI


struct SplashView: View {
    private var start = Date()
    
    var body: some View {
        TimelineView(.animation) { timeline in
            
            let time = start.distance(to: timeline.date)
            
            // Use a ZStack to ensure the background covers the whole area
            
            ZStack {
                Color(.black)
                
                VStack(spacing: 0){
                    Rectangle()
                        .visualEffect{ content, proxy in
                            content
                                .colorEffect(ShaderLibrary.sinebow(
                                    .float2(proxy.size),
                                    .float(time)
                                )
                            )
                        }

                        // Ensure it fills the available screen space
                        .frame(maxWidth: .infinity, maxHeight: .infinity )
                        .padding(.vertical, 0)
                    
                    Rectangle()
                        .visualEffect{ content, proxy in
                            content
                                .colorEffect(ShaderLibrary.sinebow(
                                    .float2(proxy.size),
                                    .float(time + 100)
                                )
                            )
                        }
                        .rotationEffect(.degrees(180))
                        // Ensure it fills the available screen space
                        .frame(maxWidth: .infinity, maxHeight: .infinity )
                        .padding(.vertical, 0)
                }
                
                // 2. Optional: Static content placed over the animated background
                VStack(spacing: 0) {
                    Text("बजट")
                        .font(.system(size: 100, weight: .heavy, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                        .shadow(radius: 5)
        
                }
            }
            // 3. Ignore safe area to cover the entire device screen
            .ignoresSafeArea()
        } // End of TimelineView
    }
}
