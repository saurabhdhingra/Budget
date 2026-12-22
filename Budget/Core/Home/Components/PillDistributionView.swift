//
//  PillDistributionView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 11/10/25.
//

import SwiftUI


// MARK: - Distribution View
struct PillDistributionView: View {
    let data: [DistributionItem]
    let showList: Bool

    // Calculated properties
    private var totalValue: Double {
        data.reduce(into: 0) { $0 + $1.amount }
    }

    private var percentages: [String: Double] {
        guard totalValue > 0 else { return [:] }
        return data.reduce(into: [String: Double]()) { result, item in
            result[item.name] = (item.amount / totalValue) * 100
        }
    }

    var body: some View {
        VStack(alignment: showList ? .leading : .center, spacing: 8) {
            if data.isEmpty {
                HStack {
                    Spacer()
                    Text("No data available")
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .frame(height: 48)
            } else {
                // MARK: - Pill Chart
                GeometryReader { geometry in
                    HStack(spacing: 2) {
                        ForEach(data) { item in
                            let width =
                                geometry.size.width * (item.amount / totalValue)

                            if width > 0 {
                                RoundedRectangle(cornerRadius: 20)  // Pill shape
                                    .fill(item.color)
                                    .frame(width: max(width, 2))
                            }
                        }
                    }
                    .frame(height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .frame(height: 40)

                // MARK: - Legend / Distribution List
                if showList {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(data.sorted(by: { $0.name < $1.name })) { item in
                            HStack {
                                Circle()
                                    .fill(item.color)
                                    .frame(width: 12, height: 12)

                                Text(item.name)

                                Spacer()

                                Text(
                                    "\(percentages[item.name]?.formatted(.number.precision(.fractionLength(1))) ?? "0.0")%"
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
}
