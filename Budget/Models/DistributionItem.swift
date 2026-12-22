//
//  DistributionItem.swift
//  Budget
//
//  Category distribution data model
//

import SwiftUI

struct DistributionItem: Identifiable {
    let id = UUID()
    let name: String       // Display name (category, or "Others" rollup)
    let amount: Double     // Amount spent
    let percentage: Double // Percentage of total
    let category: TransactionCategory // Drives gradient + glow + text colour

    init(name: String, amount: Double, percentage: Double, category: TransactionCategory) {
        self.name = name
        self.amount = amount
        self.percentage = percentage
        self.category = category
    }

    var style: DesignTokens.CategoryStyle { category.style }

    /// Flat colour convenience (gradient start).
    var color: Color { category.color }
}
