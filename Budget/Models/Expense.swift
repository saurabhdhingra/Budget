//
//  ExpenseModel.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import Foundation

struct Expense: Codable, Sendable, Identifiable {
    let id: String
    let amount: Double
    let description: String
    let category: TransactionCategory
    let walletId: String
    let date: Date

    enum CodingKeys: String, CodingKey {
        case id, amount, description, category, date
        case walletId = "wallet_id"
    }
}

struct ExpenseRequest: Codable, Sendable {
    let amount: Double
    let description: String
    let category: String
    let walletId: String
    let date: Date
    
    enum CodingKeys: String, CodingKey {
        case amount, description, category, date
        case walletId = "wallet_id"
    }
}

struct CategoryDistribution: Codable, Sendable {
    let category: String
    let totalAmount: Double
}

struct MonthlyExpenseGroup: Codable, Sendable {
    let month: String
    let expenses: [Expense]
}

struct ExpenseResponseData: Codable, Sendable {
    let monthlyExpenses: [MonthlyExpenseGroup]
    let currentMonthDistribution: [CategoryDistribution]
}




enum TransactionCategory: String, Identifiable, CaseIterable, Hashable, Codable {
    case groceries = "Groceries"
    case leisure = "Leisure"
    case electronics = "Electronics"
    case utilities = "Utilities"
    case clothing = "Clothing"
    case health = "Health"
    case rent = "Rent"
    case investment = "Investment"
    case miscellaneous = "Miscellaneous"
    case others = "Others"

    var id: String { self.rawValue }
    
    var name: String {
        self.rawValue
    }

    var icon: String {
        switch self {
        case .groceries: return "cart.fill"
        case .leisure: return "gamecontroller.fill"
        case .electronics: return "tv.fill"
        case .utilities: return "lightbulb.fill"
        case .clothing: return "tshirt.fill"
        case .health: return "heart.fill"
        case .rent: return "house.fill"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .miscellaneous: return "ellipsis.circle.fill"
        case .others: return "ellipsis.circle.fill"
        }
    }
}
