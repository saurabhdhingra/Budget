//
//  ScannerCoordinator.swift
//  Budget
//
//  Shared presentation state for the Receipt Scanner: both entry points
//  (Home header Scan button, Add Expense "Scan a receipt" card) drive this,
//  and the tab shell owns the fullScreenCover + confirmation toast.
//

import Foundation
import Combine

// MARK: - Parsed Receipt Model
struct ParsedLineItem: Identifiable, Equatable {
    let id = UUID()
    var label: String
    var amount: Double
}

struct ParsedReceipt: Equatable {
    var merchant: String
    var category: TransactionCategory
    var date: Date
    var paymentMethod: String
    var lineItems: [ParsedLineItem]
    var subtotal: Double?
    var tax: Double?
    var total: Double
}

// MARK: - Coordinator
final class ScannerCoordinator: ObservableObject {
    static let shared = ScannerCoordinator()

    /// Drives the fullScreenCover.
    @Published var isPresented = false

    /// Set when the user taps Edit on the result — Add Expense opens pre-filled.
    @Published var pendingPrefill: ParsedReceipt?

    /// Non-nil while the confirmation toast is in the hierarchy.
    @Published var toastMessage: String?

    private var toastDismissTask: Task<Void, Never>?

    func present() {
        isPresented = true
    }

    /// Confirm on the result screen: dismiss to Home and show the 2.6s toast.
    func showToast(_ message: String) {
        toastDismissTask?.cancel()
        toastMessage = message
        toastDismissTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            self.toastMessage = nil
        }
    }
}
