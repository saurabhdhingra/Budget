//
//  InsightsView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 07/10/25.
//

import Charts
import SwiftUI

struct InsightsView: View {
    @State private var intervalExpenses: [IntervalExpenses] = monthlyExpenses
    @State private var isAnimated: Bool = false
    @State private var rawSelectedDate: Date?
    @State private var selectedFrequency: DataFrequency = .monthly

    let formatter = NumberFormatter()

    // State for Disclosure Groups
    @State private var isWalletsExpanded: Bool = false
    @State private var isCategoriesExpanded: Bool = false

    // State for Selection (using nil for no selection/all)
    @State private var selectedWallet: WalletModel?
    @State private var selectedCategory: TransactionCategory?

    var selectedInterval: IntervalExpenses? {
        guard rawSelectedDate != nil else { return nil }

        return monthlyExpenses.first(where: {
            Calendar.current.isDate(
                $0.date,
                equalTo: rawSelectedDate!,
                toGranularity: .month
            )
        })

    }

    var body: some View {
        NavigationStack {
            ScrollView{
                VStack(alignment: .leading) {
                    Picker("Frequency", selection: $selectedFrequency) {
                        // Loop through the DataFrequency enum to create segments
                        ForEach(DataFrequency.allCases) { frequency in
                            Text(frequency.title)
                                .tag(frequency)  // Use .tag() to match the Text to the enum value
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    Chart {
                        if let selectedInterval {
                            RuleMark(
                                x: .value(
                                    "Selected Month",
                                    selectedInterval.date,
                                    unit: .month
                                )
                            )
                            .foregroundStyle(.secondary.opacity(0.3))
                            .annotation(
                                position: .top,
                                overflowResolution: .init(
                                    x: .fit(to: .chart),
                                    y: .disabled
                                )
                            ) {
                                VStack {
                                    Text(
                                        selectedInterval.date,
                                        format: .dateTime.month(.wide)
                                    )
                                    .bold()
                                    
                                    Text(
                                        "\(formatter.string(from: NSNumber(value: selectedInterval.value)) ?? "1000")"
                                    )
                                    .font(.title3.bold())
                                }
                                .foregroundStyle(.white)
                                .padding(12)
                                .frame(width: 120)
                                .background(
                                    RoundedRectangle(cornerRadius: 10).fill(
                                        Color.pink.gradient
                                    )
                                )
                            }
                        }
                        ForEach(intervalExpenses) { interval in
                            BarMark(
                                x: .value("Month", interval.date, unit: .month),
                                y: .value(
                                    "Expenses",
                                    interval.isAnimated ? interval.value : 0
                                )
                            )
                            .clipShape(.rect(cornerRadius: 12))
                            .foregroundStyle(.red.gradient)
                            .opacity(
                                interval.isAnimated
                                && (rawSelectedDate == nil
                                    || selectedInterval?.date == interval.date)
                                ? 1 : (interval.isAnimated ? 0.3 : 0)
                            )
                        }
                        
                    }
                    .frame(height: 250)
                    .chartXAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisValueLabel()
                        }
                    }
                    .chartYAxis {
                        AxisMarks(values: .automatic) { value in
                            // Only show the label, but suppress the grid line.
                            AxisValueLabel(
                                String(
                                    format: "%.0fk",
                                    value.as(Double.self)! / 1000
                                )
                            )
                            
                            // Explicitly NOT adding AxisGridLine()
                        }
                    }
                    .chartXSelection(value: $rawSelectedDate.animation(.easeInOut))
                    .padding()
                    .background(.background, in: .rect(cornerRadius: 10))
                    
                    DisclosureGroup(isExpanded: $isWalletsExpanded) {
                        WalletSelectionList
                    } label: {
                        FilterHeader(
                            title: "Wallet Used",
                            selectionName: selectedWallet?.cardNo ?? "All Wallets",
                            color: selectedWallet?.actualColor ?? .secondary
                        )
                    }
                    .padding(.horizontal)
                    
                    
                    
                    // MARK: Category Selection Disclosure Group
                    DisclosureGroup(isExpanded: $isCategoriesExpanded) {
                        CategorySelectionList
                    } label: {
                        FilterHeader(
                            title: "Category",
                            selectionName: selectedCategory?.name
                            ?? "All Categories",
                            iconName: selectedCategory?.icon
                            ?? "square.stack.3d.down.right.fill"
                        )
                    }.padding(.horizontal)
                    
                    Divider()
                        .padding(.horizontal)
                        .padding(.vertical, 5)
                    
                    Text("Large Transactions")
                        .font(.title3.bold())
                    
                    LazyVStack {
                        ForEach(1...5, id: \.self) { index in
                            TransactionView()
                        }
                    }
                }
                .navigationTitle("Insights")
                .padding()
                .onAppear(perform: animateChart)
            }
        }
    }

    private func animateChart() {
        guard !isAnimated else { return }
        isAnimated = true

        $intervalExpenses.enumerated().forEach { index, element in
            let delay = Double(index) * 0.05

            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.smooth) {
                    element.wrappedValue.isAnimated = true
                }
            }
        }
    }

    // MARK: Wallet Selection List View
    @ViewBuilder
    var WalletSelectionList: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Option to select ALL
            SelectionRow(
                name: "All Wallets",
                isSelected: selectedWallet == nil,
                color: .secondary
            ) {
                selectedWallet = nil
            }

            // List of Wallets
            ForEach(wallets) { wallet in
                SelectionRow(
                    name: wallet.cardNo,
                    isSelected: selectedWallet == wallet,
                    color: wallet.actualColor
                ) {
                    selectedWallet = wallet
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .transition(.opacity)
    }

    // MARK: Category Selection List View
    @ViewBuilder
    var CategorySelectionList: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Option to select ALL
            SelectionRow(
                name: "All Categories",
                isSelected: selectedCategory == nil,
                iconName: "square.stack.3d.down.right.fill"
            ) {
                selectedCategory = nil
            }

            // List of Categories
            ForEach(TransactionCategory.allCases, id: \.self) { category in
                SelectionRow(
                    name: category.name,
                    isSelected: selectedCategory == category,
                    iconName: category.icon
                ) {
                    selectedCategory = category
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .transition(.opacity)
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
