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

    // MARK: - Input State
    @State private var selectedType: CardType = .debit
    @State private var walletName: String = "New Wallet"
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
                    // 1. Wallet Type Picker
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
                        .listRowBackground(Color.clear) // Use clear for a clean segmented look
                    }
                    
                    // 2. Wallet Name (Always required)
                    Section("Wallet Name") {
                        TextField("e.g., Travel Card, Main Cash", text: $walletName)
                    }
                    
                    // 3. Card Details (Conditional)
                    if isCardType {
                        CardDetailsSection
                    }
                    
                    // 4. Color Picker
                    ColorSelectionSection
                    
                    // 5. Action Button
                    Button("Save Wallet") {
                        saveWallet()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                    .listRowBackground(Color.blue)
                    .foregroundColor(.white)
                    .disabled(!isFormValid)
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
                        HStack{
                            Image(company.icon)
                              .frame(width: 40, height: 40)
            
                            Text(company.rawValue)
                        }
                        
                            
                    }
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
        // For Debit/Credit, ensure key fields are filled
        return !cardNumber.isEmpty && !expiryDate.isEmpty && !bankName.isEmpty && !holderName.isEmpty
    }

    private func saveWallet() {
        // Here you would finalize the WalletModel based on the inputs
        let newWallet = WalletModel(
            type: selectedType,
            cardNo: isCardType ? cardNumber : nil,
            expDate: isCardType ? expiryDate : nil,
            bank: isCardType ? bankName : nil,
            company: isCardType ? cardCompany : nil,
            color: selectedColor,
        )
        
        print("Saving new wallet: \(newWallet)")
        dismiss()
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
