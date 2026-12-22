//
//  WalletsView.swift
//  Budget
//
//  Liquid Glass design - Wallets screen with 3D card stack
//

import SwiftUI

struct WalletsView: View {
    @StateObject private var viewModel = WalletsViewModel()

    // MARK: - State
    @State private var frontCardIndex: Int = 0
    @State private var showAddWalletSheet = false

    // MARK: - Computed Properties
    private var totalBalance: Double {
        // Credit balances are outstanding debt, not assets — exclude them
        viewModel.wallets
            .filter { $0.type != .credit }
            .reduce(0) { $0 + $1.balance }
    }

    private var currentWallet: WalletModel? {
        guard !viewModel.wallets.isEmpty else { return nil }
        let index = frontCardIndex % viewModel.wallets.count
        return viewModel.wallets[index]
    }

    var body: some View {
        ZStack {
            PlaneBackground()

            VStack(spacing: 0) {
                // Sticky Header
                headerView
                    .background {
                        ZStack {
                            Rectangle().fill(.regularMaterial)
                            DesignTokens.Colors.glassPlane
                        }
                        .ignoresSafeArea(edges: .top)
                    }

                // Content
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Card Stack
                        if viewModel.isLoading && viewModel.wallets.isEmpty {
                            loadingView
                        } else if viewModel.wallets.isEmpty {
                            emptyStateView
                        } else {
                            cardStackSection
                        }

                        // Recent Transactions
                        if !viewModel.wallets.isEmpty {
                            recentTransactionsSection
                        }
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 100) // Space for tab bar
                }
            }
        }
        .task {
            await viewModel.fetchWallets()
            // Initial RECENT load — onChange(of: frontCardIndex) never fires
            // for the front card the screen opens on
            if let wallet = currentWallet {
                await viewModel.fetchExpenses(forWalletId: wallet.id)
            }
        }
        .onChange(of: frontCardIndex) { _, newIndex in
            if let wallet = currentWallet {
                Task {
                    await viewModel.fetchExpenses(forWalletId: wallet.id)
                }
            }
        }
        .sheet(isPresented: $showAddWalletSheet) {
            AddWalletView()
        }
    }

    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: 4) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Wallets")
                        .font(.system(size: 32, weight: .heavy))
                        .tracking(-0.6)
                        .foregroundStyle(DesignTokens.Colors.ink)

                    HStack(spacing: 8) {
                        Text("Total balance")
                            .font(DesignTokens.Typography.small)
                            .foregroundStyle(DesignTokens.Colors.ink2)

                        Text("₹\(totalBalance, specifier: "%.0f")")
                            .font(.system(size: 18, weight: .bold).monospacedDigit())
                            .foregroundStyle(DesignTokens.Colors.ink)
                    }
                }

                Spacer()

                // Glass Add Button
                GlassAddButton {
                    showAddWalletSheet = true
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.vertical, 12)
        }
    }

    // MARK: - Card Stack Section
    private var cardStackSection: some View {
        CardStackView(
            wallets: viewModel.wallets,
            frontCardIndex: $frontCardIndex,
            onCardTap: { wallet in
                Task {
                    await viewModel.fetchExpenses(forWalletId: wallet.id)
                }
            }
        )
        .padding(.horizontal, DesignTokens.Spacing.screenPadding)
        .padding(.top, 10)
    }

    // MARK: - Recent Transactions Section
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section Header
            Text("Recent")
                .font(DesignTokens.Typography.subheading)
                .foregroundStyle(DesignTokens.Colors.ink)
                .padding(.horizontal, DesignTokens.Spacing.screenPadding + 4)

            // Transactions Card
            VStack(spacing: 0) {
                if viewModel.isLoadingExpenses {
                    HStack {
                        Spacer()
                        ProgressView()
                            .padding(.vertical, 40)
                        Spacer()
                    }
                } else if viewModel.walletExpenses.isEmpty {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "tray")
                                .font(.system(size: 32))
                                .foregroundStyle(DesignTokens.Colors.ink3)
                            Text("No transactions yet")
                                .font(DesignTokens.Typography.body)
                                .foregroundStyle(DesignTokens.Colors.ink2)
                        }
                        .padding(.vertical, 40)
                        Spacer()
                    }
                } else {
                    ForEach(Array(viewModel.walletExpenses.prefix(10).enumerated()), id: \.element.id) { index, expense in
                        TransactionRow(expense: expense)

                        if index < min(viewModel.walletExpenses.count - 1, 9) {
                            Divider()
                                .background(DesignTokens.Colors.divider)
                                .padding(.leading, 60)
                        }
                    }
                }
            }
            .glassCard()
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
        }
    }

    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("Loading wallets...")
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Colors.ink2)
        }
        .frame(height: 300)
    }

    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "wallet.pass")
                .font(.system(size: 56))
                .foregroundStyle(DesignTokens.Colors.ink3)

            VStack(spacing: 8) {
                Text("No Wallets Yet")
                    .font(DesignTokens.Typography.heading)
                    .foregroundStyle(DesignTokens.Colors.ink)

                Text("Add your first wallet to start tracking expenses")
                    .font(DesignTokens.Typography.body)
                    .foregroundStyle(DesignTokens.Colors.ink2)
                    .multilineTextAlignment(.center)
            }

            Button("Add Wallet") {
                showAddWalletSheet = true
            }
            .glassStyle(.primary)
        }
        .padding(.horizontal, 40)
        .frame(height: 300)
    }
}

#Preview {
    WalletsView()
}
