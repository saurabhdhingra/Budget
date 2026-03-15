//
//  WalletsView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import Foundation
import SwiftUI

struct WalletsView: View {
    @StateObject private var viewModel = WalletsViewModel()
    // MARK: Animation Properties
    @Namespace var animation
    @State var selectedCard: WalletModel?
    @State var showDetails: Bool = false
    @State var showDetailContent: Bool = false
    @State var showExpenses: Bool = false
    @State var addWallet: Bool = false
    @State private var showAddWalletSheet = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .center) {
                if viewModel.isLoading && viewModel.wallets.isEmpty {
                    ProgressView()
                } else if viewModel.wallets.isEmpty {
                    Text("No wallets found")
                        .foregroundColor(.secondary)
                } else {
                    CardsLoopingView
                        .padding(.top, 50)
                        .padding(.horizontal, 33)
                        .opacity(showDetails ? 0 : 1.0)
                }
            }
            .task {
                await viewModel.fetchWallets()
            }
            .sheet(isPresented: $showAddWalletSheet) {
                AddWalletView()
            }
            .background {
                Rectangle()
                    .fill(.gray.opacity(0.12))
                    .ignoresSafeArea()
            }
            .overlay {
                if let selectedCard, showDetails {
                    DetailView(wallet: selectedCard)
                }
            }
            .navigationTitle(showDetails ? "" : "Wallets")
            .toolbar {
                showDetails
                    ? nil
                    : ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            showAddWalletSheet = true
                        }) {
                            Image(systemName: "plus")
                        }
                    }
            }
        }
    }

    // MARK: Cards Scrollview
    @ViewBuilder
    var CardsLoopingView: some View {
        GeometryReader { proxy in
            let size = proxy.size
            LoopingStack {
                ForEach(viewModel.wallets) { wallet in
                    if selectedCard?.id == wallet.id && showDetails {
                        Rectangle()
                            .fill(.clear)
                            .frame(width: size.width, height: size.height)
                    } else {
                        LoopingCard(wallet: wallet, animation: animation)
                            .onTapGesture {
                                withAnimation(
                                    .interactiveSpring(
                                        response: 0.7,
                                        dampingFraction: 0.8,
                                        blendDuration: 0.8
                                    )
                                ) {
                                    selectedCard = wallet
                                    showDetails = true
                                }
                            }
                    }
                }
            }
        }
    }

    @ViewBuilder
    func DetailView(wallet: WalletModel) -> some View {
        VStack {
            HStack {
                Button {

                    withAnimation(.easeInOut(duration: 0.4)) {
                        showDetailContent = false
                        showExpenses = false
                    }
                    withAnimation(.easeInOut(duration: 0.5).delay(0.05)) {
                        showDetails = false
                    }
                } label: {
                    Text("Back")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.bottom, 15)

            RoundedRectangle(cornerRadius: 35)
                .fill(wallet.color)
                .overlay {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(wallet.cardNo ?? "**** **** **** ****")
                        Text(wallet.expDate ?? "")
                    }
                }
                .matchedGeometryEffect(id: wallet.id, in: animation)
                .frame(width: 350, height: 200)
                .clipShape(.rect(cornerRadius: 30))
                .padding(5)
                .rotationEffect(.init(degrees: showDetailContent ? 0 : -90))

            ExpensesListView()
        }
        .padding(15)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.4)) {
                showDetailContent = true
            }
            withAnimation(.easeInOut(duration: 0.5).delay(0.05)) {
                showExpenses = true
            }
        }
        .task {
            await viewModel.fetchExpenses(forWalletId: wallet.id)
        }
    }

    @ViewBuilder
    func ExpensesListView() -> some View {
        GeometryReader { proxy in
            let size = proxy.size

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 12) {
                    if viewModel.isLoadingExpenses {
                        ProgressView()
                            .padding()
                    } else if viewModel.walletExpenses.isEmpty {
                        Text("No transactions for this wallet")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        ForEach(viewModel.walletExpenses) { expense in
                            HStack {
                                Image(systemName: expense.category.icon)
                                    .foregroundColor(.blue)
                                    .frame(width: 32, height: 32)
                                    .background(Color.blue.opacity(0.1))
                                    .clipShape(Circle())

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(expense.description)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Text(expense.category.name)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Text("₹\(expense.amount, specifier: "%.0f")")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                        }
                    }
                }
                .padding(.vertical, 12)
            }
            .frame(width: size.width, height: size.height)
            .background {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(.white)
            }
            .offset(y: showExpenses ? 0 : size.height + 50)
        }

        .padding(.top)
        .padding(.horizontal, 10)
    }
}

#Preview {
    WalletsView()
}
