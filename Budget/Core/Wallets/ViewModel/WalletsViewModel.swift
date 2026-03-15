import Foundation
import SwiftUI
import Combine

@MainActor
class WalletsViewModel: ObservableObject {
    @Published var wallets: [WalletModel] = []
    @Published var walletExpenses: [Expense] = []
    @Published var isLoading = false
    @Published var isLoadingExpenses = false
    @Published var errorMessage: String?

    private let walletService = WalletService.shared
    private let expenseService = ExpenseService()

    func fetchWallets() async {
        isLoading = true
        errorMessage = nil

        do {
            self.wallets = try await walletService.fetchWallets()
        } catch {
            self.errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func fetchExpenses(forWalletId walletId: String) async {
        isLoadingExpenses = true
        walletExpenses = []

        do {
            print("Fetching expenses for wallet: \(walletId)")
            self.walletExpenses = try await expenseService.fetchExpenses(forWalletId: walletId)
            print("Fetched \(walletExpenses.count) expenses")
        } catch {
            print("Error fetching expenses: \(error)")
            self.errorMessage = error.localizedDescription
        }

        isLoadingExpenses = false
    }
}
