//
//  TransactionCategory.swift
//  Budget
//
//  Created by Saurabh Dhingra on 13/10/25.
//

import Foundation

enum TransactionCategory: String, Identifiable, CaseIterable, Hashable {
    case rent = "Rent"
    case investment = "Investment"
    case groceries = "Groceries"
    case miscellaneous = "Miscellaneous"

    // Conforming to Identifiable using the case raw value
    var id: String { self.rawValue }
    
    // Computed property for the display name (optional, since the raw value is already the name)
    var name: String {
        self.rawValue
    }

    // Computed property for the SF Symbol icon name
    var icon: String {
        switch self {
        case .rent:
            return "house.fill"
        case .investment:
            // Using the original SF symbol requested, which is valid
            return "chart.line.uptrend.xyaxis"
        case .groceries:
            return "cart.fill"
        case .miscellaneous:
            return "ellipsis.circle.fill"
        }
    }
}
