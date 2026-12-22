import Foundation
import Combine
import SwiftUI

class HomeViewModel: ObservableObject {
    @Published var monthlyExpenses: [MonthlyExpenseGroup] = []
    @Published var distributions: [DistributionItem] = []
    @Published var totalBalance: Double = 0.0
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let expenseService = ExpenseService()
    private let walletService = WalletService.shared

    @MainActor
    func fetchData() async {
        isLoading = true
        errorMessage = nil

        do {
            async let expensesTask = expenseService.fetchExpenses()
            async let walletsTask = walletService.fetchWallets()

            let (expenseData, wallets) = try await (expensesTask, walletsTask)

            self.monthlyExpenses = expenseData.monthlyExpenses

            // Calculate total for percentages
            let total = expenseData.currentMonthDistribution.reduce(0) { $0 + $1.totalAmount }

            // Capped at 5 entries: top 4 categories + an "Others" rollup.
            let sorted = expenseData.currentMonthDistribution.sorted { $0.totalAmount > $1.totalAmount }
            let top = sorted.prefix(4).map { dist in
                DistributionItem(
                    name: dist.category,
                    amount: dist.totalAmount,
                    percentage: total > 0 ? (dist.totalAmount / total) * 100 : 0,
                    category: TransactionCategory(rawValue: dist.category) ?? .others
                )
            }
            let restAmount = sorted.dropFirst(4).reduce(0) { $0 + $1.totalAmount }
            var items = Array(top)
            if restAmount > 0 {
                items.append(DistributionItem(
                    name: "Others",
                    amount: restAmount,
                    percentage: total > 0 ? (restAmount / total) * 100 : 0,
                    category: .others))
            }
            self.distributions = items

            self.totalBalance = expenseData.currentMonthDistribution.reduce(0) { $0 + $1.totalAmount }

        } catch {
            self.errorMessage = error.localizedDescription
        }

        isLoading = false
    }

}
