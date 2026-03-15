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
            self.distributions = expenseData.currentMonthDistribution.map { dist in
                DistributionItem(
                    category: dist.category,
                    value: dist.totalAmount,
                    color: colorForCategory(dist.category)
                )
            }
            
            self.totalBalance = wallets.reduce(into: 0) { $0 += $1.balance }
            
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    private func colorForCategory(_ category: String) -> Color {
        switch category {
        case "Groceries": return .purple
        case "Leisure": return .blue
        case "Electronics": return .orange
        case "Utilities": return .green
        case "Clothing": return .pink
        case "Health": return .red
        default: return .gray
        }
    }
}
