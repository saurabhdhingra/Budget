//
//  TransactionView.swift
//  Budget
//
//  Liquid Glass design - Transaction row with colored category tile
//

import SwiftUI

struct TransactionView: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 14) {
            // Category Icon Tile (gradient + glow)
            CategoryIconTile(category: expense.category, size: 46)

            // Details
            VStack(alignment: .leading, spacing: 3) {
                Text(expense.description)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.ink)
                    .scalable(0.8)

                HStack(spacing: 4) {
                    Text(expense.category.name)
                    Text("·")
                    Text(formattedDate)
                }
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(DesignTokens.Colors.ink2)
                .lineLimit(1)
            }

            Spacer()

            // Amount
            Text("-₹\(Int(expense.amount).formatted())")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(DesignTokens.Colors.ink)
                .monospacedDigit()
                .scalable(0.7)
        }
        .padding(.vertical, 10)
    }

    private var formattedDate: String {
        Formatters.dayMonth.string(from: expense.date)
    }
}

// MARK: - Transaction Row (for cards with dividers)
struct TransactionRow: View {
    let expense: Expense
    var isLast: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            TransactionView(expense: expense)
                .padding(.horizontal, 16)

            if !isLast {
                Divider()
                    .background(DesignTokens.Colors.divider)
                    .padding(.leading, 74)
            }
        }
    }
}

// MARK: - Transactions Card
struct TransactionsCard: View {
    let title: String
    let expenses: [Expense]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(DesignTokens.Typography.labelBold)
                .tracking(0.5)
                .foregroundStyle(DesignTokens.Colors.ink2)

            VStack(spacing: 0) {
                if expenses.isEmpty {
                    emptyState
                } else {
                    ForEach(Array(expenses.enumerated()), id: \.element.id) { index, expense in
                        TransactionRow(
                            expense: expense,
                            isLast: index == expenses.count - 1
                        )
                    }
                }
            }
            .glassCard()
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "tray")
                .font(.system(size: 28))
                .foregroundStyle(DesignTokens.Colors.ink3)
            Text("No transactions")
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Colors.ink2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}
