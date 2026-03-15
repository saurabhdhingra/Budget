//
//  ExpenseCardView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 14/10/25.
//

import SwiftUI

struct ExpenseCardView: View {
    var expense: Expense
    @State var showView: Bool = false
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: expense.category.icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 45, height: 45)

            VStack(alignment: .leading, spacing: 8) {
                Text(expense.description)
                    .fontWeight(.bold)
                Text(expense.category.name)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 8) {
                Text("₹ \(expense.amount)")
                    .fontWeight(.bold)
                Text(expense.date.formatted(date: .numeric, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
        }
        .opacity(showView ? 1 : 0)
        .offset(y: showView ? 0 : 20)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showView = true
                }
            }
        }
    }
}
