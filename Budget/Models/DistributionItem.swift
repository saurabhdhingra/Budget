//
//  DistributionItem.swift
//  Budget
//
//  Created by Saurabh Dhingra on 12/10/25.
//

import SwiftUI

struct DistributionItem: Identifiable {
    let id = UUID()
    let category: String
    let value: Double  // The amount for this category
    let color: Color  // A specific color for this category
}

let expenseDistribution: [DistributionItem] = [
    .init(category: "Groceries", value: 300, color: .purple),
    .init(category: "Rent", value: 1200, color: .blue),
    .init(category: "Others", value: 350, color: .orange),
]
