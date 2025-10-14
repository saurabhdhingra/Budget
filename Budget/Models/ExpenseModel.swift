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
