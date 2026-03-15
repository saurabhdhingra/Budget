//
//  AddWalletView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 13/10/25.
//

import SwiftUI

// MARK: - 2. ADD WALLET VIEW
struct AddWalletView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AddWalletViewModel()

    // MARK: - Input State
    @State private var selectedType: CardType = .debit
    @State private var walletName: String = "New Wallet"
    @State private var initialBalance: String = "0"
    @State private var cardNumber: String = ""
    @State private var expiryDate: String = ""
    @State private var bankName: String = ""
    @State private var cardCompany: CardCompany?
    @State private var holderName: String = ""
    @State private var selectedColor: Color = walletColors[0]
    
    // Computed property to determine if the wallet is a Card (Debit or Credit)
    private var isCardType: Bool {
        selectedType == .debit || selectedType == .credit
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // MARK: Live Card Preview
                WalletCardPreview(
                    type: selectedType,
                    name: walletName,
                    number: cardNumber,
                    expiry: expiryDate,
                    color: selectedColor
                )
                .frame(height: 200)
                .padding(.vertical, 20)

                // MARK: Form Inputs
                Form {
                    Section {
                        Picker("Type", selection: $selectedType) {
                            ForEach(CardType.allCases) { type in
                                HStack {
                                    Image(systemName: type.icon)
                                    Text(type.rawValue)
                                }
                                .tag(type)
                            }
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(Color.clear)
                    }
                    
                    Section("Wallet Name & Balance") {
                        TextField("e.g., Travel Card, Main Cash", text: $walletName)
                        HStack {
                            Text("Initial Balance: ₹")
                            TextField("0.00", text: $initialBalance)
                                .keyboardType(.decimalPad)
                        }
                    }
                    
                    if isCardType {
                        CardDetailsSection
                    }
                    
                    ColorSelectionSection
                    
                    Section {
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Button("Save Wallet") {
                                saveWallet()
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .disabled(!isFormValid)
                        }
                    }
                    .listRowBackground(isFormValid ? Color.blue : Color.gray.opacity(0.5))
                    .foregroundColor(.white)
                }
            }
            .navigationTitle("Add New Wallet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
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
    
    // MARK: - Conditional Card Details Section
    @ViewBuilder
    private var CardDetailsSection: some View {
        Section("Card Details") {
            TextField("Holder Name", text: $holderName)
            TextField("Card Number", text: $cardNumber)
                .keyboardType(.numberPad)
            TextField("Expiry Date (MM/YY)", text: $expiryDate)
                .keyboardType(.numbersAndPunctuation)
        }
        
        Section("Issuing Details") {
            TextField("Bank Name", text: $bankName)
            CompanySelection()
        }
    }
    
    // MARK: - Color Selection Section
    @ViewBuilder
    private var ColorSelectionSection: some View {
        Section("Card Color") {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 10) {
                ForEach(walletColors, id: \.self) { color in
                    Button {
                        selectedColor = color
                    } label: {
                        Circle()
                            .fill(color)
                            .frame(width: 40, height: 40)
                            .overlay(
                                selectedColor == color ?
                                    Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.white)
                                    .font(.title3)
                                : nil
                            )
                    }
                }
            }
            .padding(.vertical, 5)
        }
    }
    
    @ViewBuilder
    private func CompanySelection() -> some View {
        Section("Card Company") {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 20) {
                ForEach(CardCompany.allCases, id: \.self) { company in
                    Button {
                        cardCompany = company
                    } label: {
                        HStack(spacing: 8) {
                            Image(company.icon)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 30, height: 30)
                            
                            Text(company.rawValue)
                                .font(.caption)
                                .fontWeight(cardCompany == company ? .bold : .regular)
                        }
                        .padding(8)
                        .background(cardCompany == company ? Color.blue.opacity(0.1) : Color.clear)
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 5)
        }
    }
    
    // MARK: - Validation and Save Logic
    private var isFormValid: Bool {
        if walletName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return false
        }
        if selectedType == .cash {
            return true
        }
        return !cardNumber.isEmpty && !expiryDate.isEmpty && !bankName.isEmpty && !holderName.isEmpty
    }

    private func saveWallet() {
        let balance = Double(initialBalance) ?? 0.0
        
        Task {
            await viewModel.saveWallet(
                name: walletName,
                balance: balance,
                type: selectedType,
                cardNo: isCardType ? cardNumber : nil,
                expDate: isCardType ? expiryDate : nil,
                bank: isCardType ? bankName : nil,
                company: isCardType ? cardCompany : nil,
                color: selectedColor
            )
        }
    }
}

// MARK: - 3. LIVE CARD PREVIEW COMPONENT
struct WalletCardPreview: View {
    var type: CardType
    var name: String
    var number: String
    var expiry: String
    var color: Color

    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(color.gradient)
                .frame(width: 300, height: 180)
                .overlay(
                    VStack(alignment: .leading) {
                        // Card Type / Icon
                        HStack {
                            Text(type.rawValue)
                                .font(.headline)
                                .fontWeight(.bold)
                            Spacer()
                            Image(systemName: type.icon)
                                .font(.title2)
                        }
                        .padding(.bottom, 20)
                        
                        // Card Number (Only for cards)
                        if type != .cash {
                            Text(number.isEmpty ? "•••• •••• •••• ••••" : number)
                                .font(.title3)
                                .fontWeight(.medium)
                                .padding(.bottom, 10)
                        } else {
                            Spacer()
                        }
                        
                        // Holder Name / Expiry
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Name:")
                                    .font(.caption2)
                                Text(name.isEmpty ? "Wallet Name" : name)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                            
                            if type != .cash {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Expires:")
                                        .font(.caption2)
                                    Text(expiry.isEmpty ? "MM/YY" : expiry)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                    }
                    .foregroundColor(.white)
                    .padding(20)
                )
                .shadow(radius: 5)
        }
    }
}

let walletColors: [Color] = [
    .purple, .blue, .teal, .green, .orange,
    .red, .pink, .indigo, .mint, .brown
]
