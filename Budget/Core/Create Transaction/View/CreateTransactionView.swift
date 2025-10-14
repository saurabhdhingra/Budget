//
//  CreateTransactionView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 12/10/25.
//

import SwiftUI

struct CreateTransactionView: View {
    // Environment property to dismiss the sheet
    @Environment(\.dismiss) var dismiss

    // MARK: - Transaction Input States
    @State private var amount: String = ""
    @State private var recipient: String = ""
    @State private var selectedCategory: TransactionCategory  = .rent
    @State private var selectedWallet: WalletModel = wallets[0]
    @State private var transactionDate: Date = Date()
    
    // Simple computed property to check if all necessary fields are filled
    private var isFormValid: Bool {
        return !amount.isEmpty && Double(amount) != nil && !recipient.isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                // MARK: Amount and Recipient
                Section("Transaction Details") {
                    // 1. Amount
                    HStack {
                        Text("₹")
                        TextField("0.00", text: $amount)
                            .keyboardType(.decimalPad)
                            .font(.title3)
                            .fontWeight(.bold)
                    }

                    // 2. Recipient / Institution
                    TextField("Sent to (e.g., Landlord, Starbucks, Netflix)", text: $recipient)
                }

                // MARK: Selection Pickers
                Section("Wallet and Category") {
                    // 3. Category Picker
                    Picker("Category", selection: $selectedCategory) {
                        // Looping through all cases of the enum
                        ForEach(TransactionCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.name)
                            }
                            // The enum automatically serves as its own tag value
                            .tag(category)
                        }
                    }

                    // 4. Wallet Picker
                    Picker("Wallet", selection: $selectedWallet) {
                        ForEach(wallets) { wallet in
                            HStack {
                                Circle()
                                    .fill(wallet.actualColor)
                                    .frame(width: 10, height: 10)
                                Text(wallet.cardNo)
                            }
                            .tag(wallet)
                        }
                    }
                    
                    // Date Picker (Useful addition for transactions)
                    DatePicker("Date", selection: $transactionDate)
                }

                // MARK: Submit Button
                Section {
                    Button("Add Transaction") {
                        saveTransaction()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                    // Disable button if form is not valid
                    .disabled(!isFormValid)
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
        }
    }
    
    // Placeholder function for saving data
    func saveTransaction() {
        // In a real app, you would send this data to Firestore or a local database
        print("--- Transaction Saved ---")
        print("Amount: $\(amount)")
        print("Recipient: \(recipient)")
        print("Category: \(selectedCategory.name)")
        print("Wallet: \(selectedWallet.cardNo)")
        print("Date: \(transactionDate.formatted(date: .abbreviated, time: .omitted))")
        
        // Dismiss the sheet after saving
        dismiss()
    }
}


#Preview {
    CreateTransactionView()
}
