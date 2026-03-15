//
//  CreateTransactionView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 12/10/25.
//

import SwiftUI

struct CreateTransactionView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CreateTransactionViewModel()

    @State private var amount: String = ""
    @State private var recipient: String = ""
    @State private var selectedCategory: TransactionCategory = .groceries
    @State private var selectedWallet: WalletModel?
    @State private var transactionDate: Date = Date()
    
    private var isFormValid: Bool {
        return !amount.isEmpty && Double(amount) != nil && !recipient.isEmpty && selectedWallet != nil
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Transaction Details") {
                    HStack {
                        Text("₹")
                        TextField("0.00", text: $amount)
                            .keyboardType(.decimalPad)
                            .font(.title3)
                            .fontWeight(.bold)
                    }

                    TextField("Sent to (e.g., Landlord, Starbucks, Netflix)", text: $recipient)
                }

                Section("Wallet and Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(TransactionCategory.allCases) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.name)
                            }
                            .tag(category)
                        }
                    }

                    Picker("Wallet", selection: $selectedWallet) {
                        if viewModel.wallets.isEmpty {
                            Text("No wallets available").tag(nil as WalletModel?)
                        } else {
                            ForEach(viewModel.wallets) { wallet in
                                HStack {
                                    Circle()
                                        .fill(.blue) // Default color or from backend
                                        .frame(width: 10, height: 10)
                                    Text(wallet.name)
                                }
                                .tag(wallet as WalletModel?)
                            }
                        }
                    }
                    
                    DatePicker("Date", selection: $transactionDate)
                }

                Section {
                    if viewModel.isLoading {
                        ProgressView().frame(maxWidth: .infinity)
                    } else {
                        Button("Add Transaction") {
                            saveTransaction()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .disabled(!isFormValid)
                    }
                }
                .listRowBackground(isFormValid ? Color.blue : Color.gray.opacity(0.5))
                .foregroundColor(.white)
            }
            .navigationTitle("New Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.fetchWallets()
                if selectedWallet == nil {
                    selectedWallet = viewModel.wallets.first
                }
            }
            .onChange(of: viewModel.isSaved) { isSaved in
                if isSaved {
                    dismiss()
                }
            }
            .alert("Error", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    func saveTransaction() {
        guard let amountDouble = Double(amount), let walletId = selectedWallet?.id else { return }
        
        Task {
            await viewModel.saveTransaction(
                amount: amountDouble,
                description: recipient,
                category: selectedCategory,
                walletId: walletId,
                date: transactionDate
            )
        }
    }
}


#Preview {
    CreateTransactionView()
}
