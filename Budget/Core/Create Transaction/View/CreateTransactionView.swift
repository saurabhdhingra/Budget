//
//  CreateTransactionView.swift
//  Budget
//
//  Liquid Glass design - Add Expense bottom sheet
//

import SwiftUI

struct CreateTransactionView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CreateTransactionViewModel()

    // MARK: - Input State
    @State private var amount: String = ""
    @State private var recipient: String = ""
    @State private var selectedCategory: TransactionCategory = .groceries
    @State private var selectedWallet: WalletModel?
    @State private var transactionDate: Date = Date()

    // MARK: - Sheet State
    @State private var showCategoryPicker = false
    @State private var showWalletPicker = false
    @State private var showDatePicker = false

    private var isFormValid: Bool {
        !amount.isEmpty && Double(amount) != nil && !recipient.isEmpty && selectedWallet != nil
    }

    var body: some View {
        ZStack {
            PlaneBackground()

            VStack(spacing: 0) {
                // Grabber
                grabberView

                // Header
                headerView

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Scan a receipt entry card
                        scanReceiptCard

                        // Transaction Details Card
                        transactionDetailsCard

                        // Wallet & Category Card
                        walletCategoryCard

                        // Add Transaction Button
                        addButton
                            .padding(.top, 12)
                            .padding(.bottom, 40)
                    }
                    .padding(.horizontal, DesignTokens.Spacing.screenPadding)
                    .padding(.top, 20)
                }
            }
        }
        .task {
            // Pre-fill from a scanned receipt (Edit action on the scanner result)
            if let receipt = ScannerCoordinator.shared.pendingPrefill {
                amount = receipt.total.formatted(.number.precision(.fractionLength(receipt.total.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2)).grouping(.never))
                recipient = receipt.merchant
                selectedCategory = receipt.category
                transactionDate = receipt.date
                ScannerCoordinator.shared.pendingPrefill = nil
            }

            await viewModel.fetchWallets()
            if selectedWallet == nil {
                selectedWallet = viewModel.wallets.first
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
        .sheet(isPresented: $showCategoryPicker) {
            CategoryPickerSheet(selectedCategory: $selectedCategory)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showWalletPicker) {
            WalletPickerSheet(
                wallets: viewModel.wallets,
                selectedWallet: $selectedWallet
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Grabber
    private var grabberView: some View {
        Capsule()
            .fill(DesignTokens.Colors.grabber)
            .frame(width: 36, height: 5)
            .padding(.top, 8)
            .padding(.bottom, 4)
    }

    // MARK: - Scan a Receipt Entry Card
    private var scanReceiptCard: some View {
        Button {
            dismiss()
            // Present after the sheet has started dismissing to avoid a presentation clash.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.35))
                ScannerCoordinator.shared.present()
            }
        } label: {
            HStack(spacing: 14) {
                AccentIconTile(systemImage: "viewfinder", size: 42, cornerRadius: 12)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Scan a receipt")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(DesignTokens.Colors.ink)
                    Text("Fills everything in for you")
                        .font(.system(size: 13))
                        .foregroundStyle(DesignTokens.Colors.ink2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DesignTokens.Colors.ink2)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .glassCard(cornerRadius: 18)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Header
    private var headerView: some View {
        HStack {
            GlassActionButton(title: "Cancel") {
                dismiss()
            }

            Spacer()

            Text("New Expense")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(DesignTokens.Colors.ink)

            Spacer()

            // Invisible spacer to balance the header
            Color.clear
                .frame(width: 70, height: 32)
        }
        .padding(.horizontal, DesignTokens.Spacing.screenPadding)
        .padding(.vertical, 10)
    }

    // MARK: - Transaction Details Card
    private var transactionDetailsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Transaction details")
                .font(DesignTokens.Typography.subheading)
                .foregroundStyle(DesignTokens.Colors.ink)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                // Amount Field
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("₹")
                        .font(.system(size: 44, weight: .heavy))
                        .foregroundStyle(amount.isEmpty ? DesignTokens.Colors.ink4 : DesignTokens.Colors.ink)

                    TextField("0.00", text: $amount)
                        .font(.system(size: 44, weight: .heavy).monospacedDigit())
                        .foregroundStyle(DesignTokens.Colors.ink)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 20)

                Divider().background(DesignTokens.Colors.divider)

                // Recipient Field
                TextField("Sent to (e.g. Landlord, Starbucks, Netflix)", text: $recipient)
                    .font(DesignTokens.Typography.body)
                    .foregroundStyle(DesignTokens.Colors.ink)
                    .padding(.vertical, 16)
            }
            .padding(.horizontal, 16)
            .glassCard()
        }
    }

    // MARK: - Wallet & Category Card
    private var walletCategoryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("WALLET & CATEGORY")
                .font(DesignTokens.Typography.labelBold)
                .tracking(0.5)
                .foregroundStyle(DesignTokens.Colors.ink2)

            VStack(spacing: 0) {
                // Category Row
                Button {
                    showCategoryPicker = true
                } label: {
                    HStack(spacing: 14) {
                        // Category Icon (gradient tile)
                        CategoryIconTile(category: selectedCategory, size: 40, cornerRadius: 10, iconSize: 16)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Category")
                                .font(DesignTokens.Typography.label)
                                .foregroundStyle(DesignTokens.Colors.ink2)
                            Text(selectedCategory.name)
                                .font(DesignTokens.Typography.body)
                                .foregroundStyle(DesignTokens.Colors.ink)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(DesignTokens.Colors.ink2)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                }
                .buttonStyle(.plain)

                Divider().background(DesignTokens.Colors.divider).padding(.leading, 70)

                // Wallet Row
                Button {
                    showWalletPicker = true
                } label: {
                    HStack(spacing: 14) {
                        // Wallet Color Swatch
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(selectedWallet?.color ?? .gray)
                            .frame(width: 40, height: 40)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Wallet")
                                .font(DesignTokens.Typography.label)
                                .foregroundStyle(DesignTokens.Colors.ink2)
                            Text(selectedWallet?.name ?? "Select Wallet")
                                .font(DesignTokens.Typography.body)
                                .foregroundStyle(DesignTokens.Colors.ink)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(DesignTokens.Colors.ink2)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                }
                .buttonStyle(.plain)

                Divider().background(DesignTokens.Colors.divider).padding(.leading, 70)

                // Date Row
                HStack(spacing: 14) {
                    // Calendar Icon
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(DesignTokens.Colors.inert)
                            .frame(width: 40, height: 40)

                        Image(systemName: "calendar")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(DesignTokens.Colors.ink2)
                    }

                    Text("Date")
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(DesignTokens.Colors.ink)

                    Spacer()

                    // Date Pills
                    HStack(spacing: 8) {
                        DatePill(text: formattedDate)
                        DatePill(text: formattedTime)
                    }
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .overlay {
                    DatePicker("", selection: $transactionDate)
                        .labelsHidden()
                        .colorMultiply(.clear)
                }
            }
            .glassCard()
        }
    }

    // MARK: - Date Formatting
    private var formattedDate: String {
        Formatters.dayMonthYear.string(from: transactionDate)
    }

    private var formattedTime: String {
        Formatters.time.string(from: transactionDate)
    }

    // MARK: - Add Button
    private var addButton: some View {
        Button {
            saveTransaction()
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Add Transaction")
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

    // MARK: - Save Logic
    private func saveTransaction() {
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

// MARK: - Date Pill
struct DatePill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(DesignTokens.Colors.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(DesignTokens.Colors.inert)
            }
    }
}

// MARK: - Category Picker Sheet
struct CategoryPickerSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedCategory: TransactionCategory

    var body: some View {
        NavigationView {
            List {
                ForEach(TransactionCategory.allCases) { category in
                    Button {
                        selectedCategory = category
                        dismiss()
                    } label: {
                        HStack(spacing: 14) {
                            CategoryIconTile(category: category, size: 40, cornerRadius: 10, iconSize: 16)

                            Text(category.name)
                                .font(DesignTokens.Typography.body)
                                .foregroundStyle(DesignTokens.Colors.ink)

                            Spacer()

                            if selectedCategory == category {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(DesignTokens.Colors.accent)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Select Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Wallet Picker Sheet
struct WalletPickerSheet: View {
    @Environment(\.dismiss) var dismiss
    let wallets: [WalletModel]
    @Binding var selectedWallet: WalletModel?

    var body: some View {
        NavigationView {
            Group {
                if wallets.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "wallet.pass")
                            .font(.system(size: 48))
                            .foregroundStyle(DesignTokens.Colors.ink3)
                        Text("No wallets available")
                            .font(DesignTokens.Typography.body)
                            .foregroundStyle(DesignTokens.Colors.ink2)
                        Text("Add a wallet first to create transactions")
                            .font(DesignTokens.Typography.small)
                            .foregroundStyle(DesignTokens.Colors.ink2)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(wallets) { wallet in
                            Button {
                                selectedWallet = wallet
                                dismiss()
                            } label: {
                                HStack(spacing: 14) {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(wallet.color)
                                        .frame(width: 40, height: 40)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(wallet.name)
                                            .font(DesignTokens.Typography.body)
                                            .foregroundStyle(DesignTokens.Colors.ink)
                                        Text(wallet.type.rawValue)
                                            .font(DesignTokens.Typography.label)
                                            .foregroundStyle(DesignTokens.Colors.ink2)
                                    }

                                    Spacer()

                                    if selectedWallet?.id == wallet.id {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(DesignTokens.Colors.accent)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Select Wallet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    CreateTransactionView()
}
