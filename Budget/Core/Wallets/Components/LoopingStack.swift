//
//  LoopingStack.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import SwiftUI

// MARK: - LoopingStack Component
struct LoopingStack<Content: View>: View {
    var visibleCards: Int = 2
    @ViewBuilder var content: Content
    @State private var rotation: Int = 0
    
    var body: some View {
        // Group(subviews: content) is a key feature that allows collecting and manipulating
        // the subviews passed into the LoopingStack's content closure.
        Group(subviews: content) { collection in
            // The rotateFromLeft extension (defined below) is crucial here.
            let collection = collection.rotateFromLeft(by: rotation)
            let count = collection.count
            
            ZStack {
                // ForEach over the custom collection type
                ForEach(collection) { view in
                    let index = collection.index(view)
                    let zIndex = Double(count - index)
                    
                    
                    LoopingStackCardView(index: index, count: count, visibleCardsCount: visibleCards, rotation: $rotation) {
                        view
                    }
                    .zIndex(zIndex)
                }
            }
        }
    }
}

fileprivate struct LoopingStackCardView<Content: View>: View {
    var index: Int
    var count: Int
    var visibleCardsCount: Int
    @Binding var rotation: Int
    @ViewBuilder var content: Content
    @State private var offset: CGFloat = .zero
    @State private var viewSize: CGSize = .zero
    
    var body: some View {
        
        // Visual calculations for stack effect
        let extraOffset = min(CGFloat(index) * 20, CGFloat(visibleCardsCount) * 20)
        let scale = 1 - min(CGFloat(index) * 0.07, CGFloat(index) * 0.07)
        
        // Rotation effect based on drag gesture
        let rotationDegree: CGFloat = -30
        let rotation = max(min(-offset / viewSize.width, 1), 0) * rotationDegree
        
        content
            // Custom modifier to capture the view size (defined below)
            .onGeometryChange(for: CGSize.self, of: {
                $0.size
            }, action: {
                viewSize = $0
            })
            // Only the front card (index 0) can be dragged
            .allowsHitTesting(index == 0)
            .offset(x: extraOffset)
            .scaleEffect(scale, anchor: .trailing)
            .animation(.smooth(duration: 0.25, extraBounce: 0), value: index)
            .offset(x: offset)
            .rotation3DEffect(.init(degrees: rotation), axis: (0, 1, 0), anchor: .center, perspective: 0.5)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let xOffset = -max(-value.translation.width, 0)
                        offset = xOffset
                    }.onEnded { value in
                        let xVelocity = max(-value.velocity.width / 5, 0)
                        
                        // If dragged far enough, transition to the next card
                        if (-offset + xVelocity) > (viewSize.width * 0.65) {
                            pushToNextCard()
                        } else {
                            // Snap back
                            withAnimation(.smooth(duration: 0.3, extraBounce: 0)) {
                                offset = .zero
                            }
                        }
                    },
                isEnabled: index == 0
            )
    }
    
    private func pushToNextCard() {
        // Animate the card off-screen
        withAnimation(.smooth(duration: 0.25, extraBounce: 0).logicallyComplete(after: 0.15),
                      completionCriteria: .logicallyComplete) {
            offset = -viewSize.width
        } completion: {
            // Update the rotation state, which triggers the collection update
            rotation += 1
            // Reset offset for the next card that moves to the front
            withAnimation(.smooth(duration: 0.25, extraBounce: 0)){
                offset = .zero
            }
        }
    }
}

// MARK: - Helper Extensions (Essential for LoopingStack functionality)

// Extends the view collection provided by Group(subviews:) to allow rotation
extension SubviewsCollection {
    
    func rotateFromLeft(by: Int) -> [SubviewsCollection.Element] {
        guard !isEmpty else { return []}
        let moveIndex = by % count
        // Perform the array rotation
        let rotatedElements = Array(self[moveIndex...]) + Array(self[0..<moveIndex])
        return rotatedElements
    }
}

// Helper to find the index of a view within the SubviewsCollection array
extension [SubviewsCollection.Element] {
    func index(_ item: SubviewsCollection.Element) -> Int {
        firstIndex(where: { $0.id == item.id }) ?? 0
    }
}

// Placeholder extension for onGeometryChange (Custom Geometry Reader for size)
// This pattern avoids the generic type inference issue
extension View {
    func onGeometryChange<T: Equatable>(for type: T.Type, of value: @escaping (GeometryProxy) -> T, action: @escaping (T) -> Void) -> some View {
        self.background(
            GeometryReader { proxy in
                Color.clear
                    .preference(key: GeometryValueKey<T>.self, value: value(proxy))
            }
        )
        .onPreferenceChange(GeometryValueKey<T>.self, perform: action)
    }
}

private struct GeometryValueKey<T: Equatable>: PreferenceKey {
    static var defaultValue: T { fatalError("Default value not implemented") }
    static func reduce(value: inout T, nextValue: () -> T) {
        value = nextValue()
    }
}
