//
//  DistributionItem.swift
//  Budget
//
//  Created by Saurabh Dhingra on 11/10/25.
//

import SwiftUI

// MARK: - Data Model
struct DistributionItem: Identifiable {
    let id = UUID()
    let category: String
    let value: Double  // The amount for this category
    let color: Color  // A specific color for this category
}

// MARK: - Example Data
let expenseDistribution: [DistributionItem] = [
    .init(category: "Groceries", value: 300, color: .purple),
    .init(category: "Rent", value: 1200, color: .blue),
    .init(category: "Others", value: 350, color: .orange),
]

// MARK: - Distribution View
struct PillDistributionView: View {
    let data: [DistributionItem]
    let showList: Bool

    // Calculated properties
    private var totalValue: Double {
        data.reduce(0) { $0 + $1.value }
    }

    private var percentages: [String: Double] {
        guard totalValue > 0 else { return [:] }
        return data.reduce(into: [:]) { result, item in
            result[item.category] = (item.value / totalValue) * 100
        }
    }

    var body: some View {
        VStack(alignment: showList ? .leading : .center, spacing: 8) {

            // MARK: - Pill Chart
            GeometryReader { geometry in
                HStack(spacing: 2) {  // Small spacing between pills
                    ForEach(data) { item in
                        //                        let percentage = percentages[item.category] ?? 0
                        // Calculate width based on percentage of available space
                        let width =
                            geometry.size.width * (item.value / totalValue)

                        // Ensure a minimum width for very small percentages to be visible
                        if width > 0 {
                            RoundedRectangle(cornerRadius: 20)  // Pill shape
                                .fill(item.color)
                                .frame(width: max(width, 2))  // Minimum 2pt width
                        }
                    }
                }
                .frame(height: 40)  // Height of the pill bar
                .clipShape(RoundedRectangle(cornerRadius: 20))  // Clip entire bar to pill shape
            }
            .frame(height: 40)  // Give GeometryReader a fixed height

            // MARK: - Legend / Distribution List
            if showList {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(data.sorted(by: { $0.category < $1.category })) {
                        item in  // Sort for consistent order
                        HStack {
                            // Colored Dot
                            Circle()
                                .fill(item.color)
                                .frame(width: 12, height: 12)

                            // Category Label
                            Text(item.category)

                            Spacer()

                            // Percentage
                            Text(
                                "\(percentages[item.category]?.formatted(.number.precision(.fractionLength(1))) ?? "0.0")%"
                            )
                            .font(.subheadline.bold())
                            .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
    }
}
