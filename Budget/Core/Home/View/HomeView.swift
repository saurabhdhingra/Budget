//
//  OffsetPreferenceKey.swift
//  Budget
//
//  Created by Saurabh Dhingra on 06/10/25.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var scrollOffset: CGPoint = .zero
    @State private var isHorizontal: Bool = false

    private let initialHeaderHeight: CGFloat = 360
    private let collapsedHeaderHeight: CGFloat = 220

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                Spacer(minLength: initialHeaderHeight + 10)

                LazyVStack(spacing: 16) {
                    if viewModel.isLoading && viewModel.monthlyExpenses.isEmpty {
                        ProgressView()
                            .padding()
                    } else if viewModel.monthlyExpenses.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "tray")
                                .font(.title)
                            Text("No expenses found")
                                .font(.headline)
                            Text("Add your first transaction to get started!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 40)
                    } else {
                        ForEach(viewModel.monthlyExpenses, id: \.month) { group in
                            VStack(alignment: .leading, spacing: 12) {
                                Text(group.month)
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 16)
                                
                                ForEach(group.expenses) { expense in
                                    TransactionView(expense: expense)
                                        .padding(.horizontal, 16)
                                }
                            }
                            .padding(.bottom, 16)
                        }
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
                name: "Saurabh Dhingra", // Placeholder or get from Profile
                balance: viewModel.totalBalance,
                distributions: viewModel.distributions,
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
        .task {
            await viewModel.fetchData()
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
