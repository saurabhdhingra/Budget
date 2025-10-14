//
//  OffsetPreferenceKey.swift
//  Budget
//
//  Created by Saurabh Dhingra on 06/10/25.
//

import SwiftUI

struct HomeView: View {
    @State private var scrollOffset: CGPoint = .zero
    @State private var isHorizontal: Bool = false

    private let initialHeaderHeight: CGFloat = 360
    private let collapsedHeaderHeight: CGFloat = 220

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                Spacer(minLength: initialHeaderHeight + 10)

                LazyVStack {
                    ForEach(1...50, id: \.self) { index in
                        TransactionView()
                        
                            .padding(.horizontal, 16)
                    }
                }

            }
            .scrollIndicators(.hidden)
            .padding(.top, 20)
            .background(
                RoundedRectangle(cornerRadius: 20).fill(
                    Color(.systemBackground)
                )
            )

            HeaderView(
                height: headerHeight,
                scrollOffset: CGFloat(scrollOffset.y),
                isHorizontal: isHorizontal
            )
        }
        .scrollBounceBehavior(.basedOnSize)
        .onScrollGeometryChange(
            for: CGPoint.self,
            of: { geometry in
                geometry.contentOffset
            }
        ) { oldValue, newValue in
            scrollOffset = newValue

            if headerHeight == collapsedHeaderHeight {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    isHorizontal = true
                }
            } else {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    isHorizontal = false
                }
            }
        }
        .edgesIgnoringSafeArea(.top)

    }

    private var headerHeight: CGFloat {
        if Int(scrollOffset.y) < 0 {
            return initialHeaderHeight 
        }
        print(
            max(
                collapsedHeaderHeight,
                initialHeaderHeight - CGFloat(scrollOffset.y)
            )
        )
        return max(
            collapsedHeaderHeight,
            initialHeaderHeight - CGFloat(scrollOffset.y)
        )
    }
}

#Preview {
    HomeView()
}
