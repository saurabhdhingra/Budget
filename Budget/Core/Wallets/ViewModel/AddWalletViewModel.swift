import Foundation
import SwiftUI
import Combine

@MainActor
class AddWalletViewModel: ObservableObject {
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSaved = false
    
    private let walletService = WalletService.shared
    
    func saveWallet(name: String, balance: Double, type: CardType, cardNo: String?, expDate: String?, bank: String?, company: CardCompany?, color: Color) async {
        isLoading = true
        errorMessage = nil
        
        let request = WalletRequest(
            name: name,
            currency: "INR", // Default for now
            balance: balance,
            type: type.rawValue,
            card_no: cardNo,
            expiry: expDate,
            bank: bank,
            company: company?.rawValue,
            color: color.description // Or a custom mapping
        )
        
        do {
            _ = try await walletService.createWallet(request: request)
            self.isSaved = true
        } catch let error as LocalizedError {
            self.errorMessage = error.errorDescription ?? error.localizedDescription
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}

