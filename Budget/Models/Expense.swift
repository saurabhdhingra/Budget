//
//  ExpenseModel.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import Foundation

struct Expense : Identifiable {
    var id: String
    var amount: Double
    var sentTo: String
    var category: TransactionCategory
    var walletId: String
    var date: Date
}


let expenses: [Expense] = [
    .init(
        id: "001",
        amount: 10.0,
        sentTo: "Gagan",
        category: .rent,
        walletId: "001",
        date: Date()
    ),
    .init(
        id: "002",
        amount: 20.0,
        sentTo: "Sejal",
        category: .investment,
        walletId: "002",
        date: Date()
    ),
    .init(
        id: "003",
        amount: 40.0,
        sentTo: "Amrish",
        category: .groceries,
        walletId: "003",
        date: Date()
    ),
    .init(
        id: "004",
        amount: 80.0,
        sentTo: "Yash",
        category: .miscellaneous,
        walletId: "004",
        date: Date()
    ),
]
