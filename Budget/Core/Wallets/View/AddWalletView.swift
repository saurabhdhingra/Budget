//
//  AddWalletView.swift
//  Budget
//
//  Liquid Glass design - Add New Wallet bottom sheet
//

import SwiftUI

struct AddWalletView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AddWalletViewModel()

    // MARK: - Input State
    @State private var selectedType: CardType = .debit
    @State private var walletName: String = ""
    @State private var initialBalance: String = ""
    @State private var cardNumber: String = ""
    @State private var expiryDate: String = ""
    @State private var cvv: String = ""
    @State private var bankName: String = ""
    @State private var cardCompany: CardCompany = .visa
    @State private var holderName: String = ""
    @State private var selectedColor: Color = DesignTokens.Colors.cardIndigo
    @State private var selectedLeather: LeatherColor = .brown

    enum LeatherColor: String, CaseIterable {
        case black = "Black"
        case brown = "Brown"

        var color: Color {
            switch self {
            case .black: return DesignTokens.Colors.cashLeatherBlack
            case .brown: return DesignTokens.Colors.cashLeatherBrown
            }
        }
    }

    // Card color options from design spec
    private let cardColors: [Color] = [
        DesignTokens.Colors.cardIndigo,
        DesignTokens.Colors.cardSlate,
        DesignTokens.Colors.cardEmerald,
        DesignTokens.Colors.cardRose,
        DesignTokens.Colors.cardNavy,
        DesignTokens.Colors.cardAmber,
        DesignTokens.Colors.cardFuchsia,
        DesignTokens.Colors.cardTeal
    ]

    private var isCashType: Bool { selectedType == .cash }
    private var isCardType: Bool { selectedType == .debit || selectedType == .credit }

    var body: some View {
        ZStack {
            PlaneBackground()

            VStack(spacing: 0) {
                // Header with glass buttons
                headerView

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Live Card Preview
                        livePreviewCard
                            .padding(.top, 8)

                        // Type Segmented Control
                        typeSegmentedControl

                        // Wallet Details Card
                        walletDetailsCard

                        // Conditional sections based on type
                        if isCashType {
                            leatherSelectionCard
                        } else {
                            cardColorSelectionCard
                            cardProviderCard
                            cardDetailsCard
                        }

                        // Save Button
                        saveButton
                            .padding(.top, 8)
                            .padding(.bottom, 40)
                    }
                    .padding(.horizontal, DesignTokens.Spacing.screenPadding)
                    .padding(.top, 16)
                }
            }
        }
        .onChange(of: viewModel.isSaved) { _, isSaved in
            if isSaved { dismiss() }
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

    // MARK: - Header View
    private var headerView: some View {
        HStack {
            GlassActionButton(title: "Cancel") {
                dismiss()
            }

            Spacer()

            Text("Add New Wallet")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(DesignTokens.Colors.ink)

            Spacer()

            Button("Save") {
                saveWallet()
            }
            .glassStyle(.action)
            .disabled(!isFormValid || viewModel.isLoading)
            .opacity(isFormValid ? 1 : 0.5)
        }
        .padding(.horizontal, DesignTokens.Spacing.screenPadding)
        .padding(.vertical, 14)
        .background {
            ZStack {
                Rectangle().fill(.regularMaterial)
                DesignTokens.Colors.glassPlane
            }
            .ignoresSafeArea(edges: .top)
        }
    }

    // MARK: - Live Preview Card
    private var livePreviewCard: some View {
        WalletCardView(wallet: previewWallet)
        .frame(height: 188)
        .shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 8)
    }

    private var previewWallet: WalletModel {
        WalletModel(
            id: "preview",
            name: holderName.isEmpty ? (walletName.isEmpty ? "Your Name" : walletName) : holderName,
            balance: Double(initialBalance) ?? 0,
            type: selectedType,
            cardNo: cardNumber.isEmpty ? nil : cardNumber,
            expDate: expiryDate.isEmpty ? nil : expiryDate,
            bank: bankName.isEmpty ? nil : bankName,
            company: isCardType ? cardCompany : nil,
            color: isCashType ? selectedLeather.color : selectedColor
        )
    }

    // MARK: - Type Segmented Control (Glass)
    private var typeSegmentedControl: some View {
        HStack(spacing: 0) {
            ForEach(CardType.allCases, id: \.self) { type in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selectedType = type
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: type.icon)
                            .font(.system(size: 14, weight: .medium))
                        Text(type == .cash ? "Cash" : (type == .debit ? "Debit" : "Credit"))
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(selectedType == type ? DesignTokens.Colors.ink : DesignTokens.Colors.ink2)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background {
                        if selectedType == type {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(DesignTokens.Colors.segThumb)
                                .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background {
            RoundedRectangle(cornerRadius: DesignTokens.Radii.segment, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: DesignTokens.Radii.segment, style: .continuous)
                .fill(DesignTokens.Colors.segTrack)
        }
    }

    // MARK: - Wallet Details Card
    private var walletDetailsCard: some View {
        FormCard(title: "Wallet details") {
            VStack(spacing: 0) {
                FormLabeledField(
                    label: "Wallet Name",
                    placeholder: "e.g., Travel Card, Main Cash",
                    text: $walletName
                )

                if isCashType {
                    Divider().background(DesignTokens.Colors.divider)

                    FormLabeledField(
                        label: "Initial Balance",
                        placeholder: "0.00",
                        text: $initialBalance,
                        prefix: "₹",
                        keyboardType: .decimalPad
                    )
                }
            }
        }
    }

    // MARK: - Leather Selection (Cash only)
    private var leatherSelectionCard: some View {
        FormCard(title: "Wallet leather") {
            HStack(spacing: 16) {
                ForEach(LeatherColor.allCases, id: \.self) { leather in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedLeather = leather
                        }
                    } label: {
                        VStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(leather.color)
                                .frame(width: 56, height: 56)
                                .overlay {
                                    if selectedLeather == leather {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .strokeBorder(DesignTokens.Colors.accent, lineWidth: 2.5)
                                    }
                                }
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)

                            Text(leather.rawValue)
                                .font(DesignTokens.Typography.label)
                                .foregroundStyle(selectedLeather == leather ? DesignTokens.Colors.ink : DesignTokens.Colors.ink2)
                        }
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Card Color Selection (Debit/Credit only)
    private var cardColorSelectionCard: some View {
        FormCard(title: "Card colour") {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                ForEach(cardColors, id: \.self) { color in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedColor = color
                        }
                    } label: {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(color)
                            .frame(height: 44)
                            .overlay {
                                if selectedColor == color {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(.white, lineWidth: 2.5)
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                            }
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Card Provider Selection (Debit/Credit only)
    private var cardProviderCard: some View {
        FormCard(title: "Card provider") {
            HStack(spacing: 12) {
                ForEach(CardCompany.allCases, id: \.self) { company in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            cardCompany = company
                        }
                    } label: {
                        VStack(spacing: 6) {
                            // White chips so the full-colour marks read in both themes
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(.white)
                                .frame(width: 60, height: 48)
                                .overlay {
                                    ProviderIcon(company: company)
                                }
                                .overlay {
                                    if cardCompany == company {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .strokeBorder(DesignTokens.Colors.accent, lineWidth: 2)
                                    }
                                }

                            Text(company.rawValue)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(cardCompany == company ? DesignTokens.Colors.accent : DesignTokens.Colors.ink2)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Card Details (Debit/Credit only)
    private var cardDetailsCard: some View {
        FormCard(title: "Card details") {
            VStack(spacing: 0) {
                FormLabeledField(
                    label: "Bank Name",
                    placeholder: "e.g., HDFC, ICICI",
                    text: $bankName
                )

                Divider().background(DesignTokens.Colors.divider)

                FormLabeledField(
                    label: "Holder Name",
                    placeholder: "Name on card",
                    text: $holderName
                )

                Divider().background(DesignTokens.Colors.divider)

                FormLabeledField(
                    label: "Card Number",
                    placeholder: "•••• •••• •••• ••••",
                    text: $cardNumber,
                    keyboardType: .numberPad
                )

                Divider().background(DesignTokens.Colors.divider)

                HStack(spacing: 16) {
                    FormLabeledField(
                        label: "Expiry",
                        placeholder: "MM/YY",
                        text: $expiryDate,
                        keyboardType: .numbersAndPunctuation
                    )

                    Divider()
                        .frame(height: 44)
                        .background(DesignTokens.Colors.divider)

                    FormLabeledField(
                        label: "CVV",
                        placeholder: "•••",
                        text: $cvv,
                        keyboardType: .numberPad,
                        isSecure: true
                    )
                }
            }
        }
    }

    // MARK: - Save Button
    private var saveButton: some View {
        Button {
            saveWallet()
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Add Wallet")
                        .font(.system(size: 17, weight: .semibold))
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background {
                RoundedRectangle(cornerRadius: DesignTokens.Radii.button, style: .continuous)
                    .fill(isFormValid ? AnyShapeStyle(DesignTokens.Gradients.accent) : AnyShapeStyle(DesignTokens.Colors.ink3))
            }
            .shadow(color: isFormValid ? DesignTokens.Shadows.accentButton.color : .clear, radius: 12, x: 0, y: 6)
        }
        .disabled(!isFormValid || viewModel.isLoading)
    }

    // MARK: - Validation
    private var isFormValid: Bool {
        if walletName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return false
        }
        if isCashType {
            return true
        }
        return !cardNumber.isEmpty && !expiryDate.isEmpty && !bankName.isEmpty && !holderName.isEmpty
    }

    // MARK: - Save Logic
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
                color: isCashType ? selectedLeather.color : selectedColor
            )
        }
    }
}

// MARK: - Form Card Container
struct FormCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(DesignTokens.Typography.subheading)
                .foregroundStyle(DesignTokens.Colors.ink)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                content
            }
            .padding(16)
            .glassCard()
        }
    }
}

// MARK: - Form Labeled Field (label-value pair layout)
struct FormLabeledField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var prefix: String? = nil
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false

    var body: some View {
        HStack {
            Text(label)
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Colors.ink)

            Spacer()

            HStack(spacing: 4) {
                if let prefix = prefix {
                    Text(prefix)
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(DesignTokens.Colors.ink2)
                }

                if isSecure {
                    SecureField(placeholder, text: $text)
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(DesignTokens.Colors.ink)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(keyboardType)
                } else {
                    TextField(placeholder, text: $text)
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(DesignTokens.Colors.ink)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(keyboardType)
                }
            }
            .frame(maxWidth: 180)
        }
        .padding(.vertical, 12)
    }
}

// MARK: - Provider Icon (official marks, full colour on white chips)
struct ProviderIcon: View {
    let company: CardCompany

    private var logoHeight: CGFloat {
        switch company {
        case .visa: 14
        case .mastercard: 24
        case .rupay: 14
        case .amex: 30
        }
    }

    var body: some View {
        Image("provider-\(assetName)")
            .resizable()
            .scaledToFit()
            .frame(height: logoHeight)
    }

    private var assetName: String {
        switch company {
        case .visa: "visa"
        case .mastercard: "mastercard"
        case .rupay: "rupay"
        case .amex: "amex"
        }
    }
}

#Preview {
    AddWalletView()
}
