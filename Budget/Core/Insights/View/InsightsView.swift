//
//  InsightsView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 07/10/25.
//

import Charts
import SwiftUI

struct InsightsView: View {
    @StateObject private var viewModel = InsightsViewModel()
    @State private var isAnimated: Bool = false
    @State private var rawSelectedLabel: String?

    // State for Disclosure Groups
    @State private var isWalletsExpanded: Bool = false
    @State private var isCategoriesExpanded: Bool = false

    var selectedPoint: BarChartDataPoint? {
        guard let label = rawSelectedLabel else { return nil }
        return viewModel.chartData.first(where: { $0.label == label })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Picker("Frequency", selection: $viewModel.selectedInterval) {
                        ForEach(AnalyticsInterval.allCases, id: \.self) { interval in
                            Text(interval.rawValue.capitalized)
                                .tag(interval)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: viewModel.selectedInterval) { _ in
                        viewModel.filtersDidChange()
                    }
                    
                    if viewModel.isLoading && viewModel.chartData.isEmpty {
                        ProgressView()
                            .frame(height: 250)
                            .frame(maxWidth: .infinity)
                    } else if viewModel.chartData.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "chart.bar.xaxis")
                                .font(.largeTitle)
                            Text("No data for this period")
                                .foregroundColor(.secondary)
                        }
                        .frame(height: 250)
                        .frame(maxWidth: .infinity)
                    } else {
                        BarChart
                    }
                    
                    DisclosureGroup(isExpanded: $isWalletsExpanded) {
                        WalletSelectionList
                    } label: {
                        FilterHeader(
                            title: "Wallet Used",
                            selectionName: viewModel.wallets.first(where: { "\($0.id)" == viewModel.selectedWalletId })?.name ?? "All Wallets",
                            color: viewModel.selectedWalletId == nil ? .secondary : .blue
                        )
                    }
                    .padding(.horizontal)
                    
                    DisclosureGroup(isExpanded: $isCategoriesExpanded) {
                        CategorySelectionList
                    } label: {
                        FilterHeader(
                            title: "Category",
                            selectionName: viewModel.selectedCategory ?? "All Categories",
                            iconName: "square.stack.3d.down.right.fill"
                        )
                    }.padding(.horizontal)
                    
                    Divider()
                        .padding(.horizontal)
                    
                    Text("Top Transactions")
                        .font(.title3.bold())
                        .padding(.horizontal)
                    
                    LazyVStack {
                        if viewModel.topTransactions.isEmpty {
                            Text("No transactions found")
                                .foregroundColor(.secondary)
                                .padding()
                        } else {
                            ForEach(viewModel.topTransactions) { expense in
                                TransactionView(expense: expense)
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                }
                .navigationTitle("Insights")
                .padding(.vertical)
            }
            .task {
                await viewModel.loadInsights()
            }
            .alert("Error", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    @ViewBuilder
    var BarChart: some View {
        Chart {
            if let selectedPoint {
                RuleMark(
                    x: .value("Selected", selectedPoint.label)
                )
                .foregroundStyle(.secondary.opacity(0.3))
                .annotation(position: .top) {
                    VStack {
                        Text(selectedPoint.label)
                            .bold()
                        Text("₹ \(selectedPoint.amount.formatted())")
                            .font(.title3.bold())
                    }
                    .foregroundStyle(.white)
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.pink.gradient))
                }
            }
            
            ForEach(viewModel.chartData) { point in
                BarMark(
                    x: .value("Period", point.label),
                    y: .value("Expenses", point.amount)
                )
                .clipShape(.rect(cornerRadius: 8))
                .foregroundStyle(.pink.gradient)
                .opacity(rawSelectedLabel == nil || rawSelectedLabel == point.label ? 1 : 0.3)
            }
        }
        .frame(height: 250)
        .chartXSelection(value: $rawSelectedLabel)
        .padding()
        .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 12))
        .padding(.horizontal)
    }

    @ViewBuilder
    var WalletSelectionList: some View {
        VStack(alignment: .leading, spacing: 8) {
            SelectionRow(
                name: "All Wallets",
                isSelected: viewModel.selectedWalletId == nil,
                color: .secondary
            ) {
                viewModel.selectedWalletId = nil
                viewModel.filtersDidChange()
            }

            ForEach(viewModel.wallets) { wallet in
                SelectionRow(
                    name: wallet.name,
                    isSelected: viewModel.selectedWalletId == wallet.id,
                    color: .blue
                ) {
                    viewModel.selectedWalletId = wallet.id
                    viewModel.filtersDidChange()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    var CategorySelectionList: some View {
        VStack(alignment: .leading, spacing: 8) {
            SelectionRow(
                name: "All Categories",
                isSelected: viewModel.selectedCategory == nil,
                iconName: "square.stack.3d.down.right.fill"
            ) {
                viewModel.selectedCategory = nil
                viewModel.filtersDidChange()
            }

            ForEach(TransactionCategory.allCases) { category in
                SelectionRow(
                    name: category.name,
                    isSelected: viewModel.selectedCategory == category.rawValue,
                    iconName: category.icon
                ) {
                    viewModel.selectedCategory = category.rawValue
                    viewModel.filtersDidChange()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    InsightsView()
}

enum DataFrequency: String, CaseIterable, Identifiable {
    case daily, monthly, yearly

    var id: String { self.rawValue }

    // Helper to capitalize the display string
    var title: String {
        self.rawValue.capitalized
    }
}
