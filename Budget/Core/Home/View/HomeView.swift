//
//  OffsetPreferenceKey.swift
//  Budget
//
//  Created by Saurabh Dhingra on 06/10/25.
//


import SwiftUI

// PreferenceKey to pass the scroll offset up the view hierarchy
struct OffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct NestedScrollView: View {
    // State to store the scroll offset
    @State private var scrollOffset: CGFloat = 0
    
    // Define initial and collapsed header heights
    private let initialHeaderHeight: CGFloat = 250
    private let collapsedHeaderHeight: CGFloat = 80

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // 1. GeometryReader to detect scroll position
                GeometryReader { geometry in
                    Color.clear
                        .preference(
                            key: OffsetPreferenceKey.self,
                            value: geometry.frame(in: .global).minY
                        )
                }
                .frame(height: 0) // Sensor view, doesn't take up space

                // 2. The Header View that changes with the scroll
                HeaderView(
                    height: headerHeight,
                    scrollOffset: scrollOffset
                )
                
                // 3. Your "inner" scrollable content
                //    This is NOT in its own ScrollView
                LazyVStack {
                    ForEach(1...50, id: \.self) { index in
                        HStack {
                            Text("List Item \(index)")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                        .padding(.horizontal)
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .onPreferenceChange(OffsetPreferenceKey.self) { offset in
            // Update the state with the new scroll offset
            self.scrollOffset = offset
        }
        .edgesIgnoringSafeArea(.top)
    }
    
    // Computed property to calculate the current header height
    private var headerHeight: CGFloat {
        let offset = scrollOffset
        // When pulling down (offset > 0), expand the header
        if offset > 0 {
            return initialHeaderHeight + offset
        }
        // When scrolling up, collapse the header
        return max(collapsedHeaderHeight, initialHeaderHeight + offset)
    }
}

// MARK: - Header View
struct HeaderView: View {
    let height: CGFloat
    let scrollOffset: CGFloat
    
    var body: some View {
        ZStack {
            // Background Image
            Image("header_background") // Replace with your image
                .resizable()
                .scaledToFill()
                .frame(height: height)
                .clipped()

            // Content that fades and scales
            VStack {
                Spacer()
                Text("Your Title Here")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding()
            }
            .opacity(titleOpacity)
        }
        .frame(height: height)
    }
    
    // Computed property to fade out the title as it collapses
    private var titleOpacity: Double {
        let fullHeight = 250.0
        let collapsedHeight = 80.0
        // Calculate the progress from fully visible to fully hidden
        let progress = (height - collapsedHeight) / (fullHeight - collapsedHeight)
        return Double(max(0, progress))
    }
}


#Preview {
    NestedScrollView()
}