import Foundation
import SwiftUI
import Combine

@MainActor
class CreateTransactionViewModel: ObservableObject {
    
    @Published var wallets: [WalletModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSaved = false
    
    private let walletService = WalletService.shared
    private let expenseService = ExpenseService()
    
    func fetchWallets() async {
        isLoading = true
        do {
            self.wallets = try await walletService.fetchWallets()
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func saveTransaction(amount: Double, description: String, category: TransactionCategory, walletId: String, date: Date) async {
        isLoading = true
        errorMessage = nil
        
        print("DEBUG: Saving transaction - Amount: \(amount), Desc: \(description), Cat: \(category.rawValue), Wallet: \(walletId), Date: \(date)")
        
        let request = ExpenseRequest(
            amount: amount,
            description: description,
            category: category.rawValue,
            walletId: walletId,
            date: date
        )
        
        do {
            let expense = try await expenseService.createExpense(request: request)
            print("DEBUG: Transaction saved successfully! ID: \(expense.id)")
            self.isSaved = true
        } catch {
            print("DEBUG: Transaction save FAILED: \(error.localizedDescription)")
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
