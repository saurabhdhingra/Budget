//
//  TransactionView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 13/10/25.
//

import SwiftUI

struct TransactionView: View {
    let expense: Expense
    
    var body: some View {
        HStack {
            Image(systemName: expense.category.icon)
                .font(.title)
                .frame(width: 40)
            VStack(alignment: .leading) {
                Text(expense.description)
                    .font(.system(size: 20, weight: .semibold))
                Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
            }
            Spacer()
            Text("₹ \(expense.amount.formatted())")
        }
        .padding(.vertical, 6)
    }
}
