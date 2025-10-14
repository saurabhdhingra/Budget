//
//  WalletsView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import Foundation
import SwiftUI

struct WalletsView: View {

    // MARK: Animation Properties
    @Namespace var animation
    @State var selectedCard: WalletModel?
    @State var showDetails: Bool = false
    @State var showDetailContent: Bool = false
    @State var showExpenses: Bool = false
    @State var addWallet: Bool = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .center) {
                CardsLoopingView()
                    .padding(.top, 50)
                    .padding(.horizontal, 33)
                    .opacity(showDetails ? 0 : 1.0)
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

                        }) {
                            Image(systemName: "plus")
                        }
                    }
            }
        }
    }

    // MARK: Cards Scrollview
    @ViewBuilder
        func CardsLoopingView() -> some View {
            GeometryReader { proxy in
                let size = proxy.size
                LoopingStack {
                    
                    ForEach(wallets) { wallet in
                        if selectedCard == wallet && showDetails {
                            Rectangle()
                                .fill(.clear)
                                .frame(width: size.width, height: size.height)
                        } else {
                            RoundedRectangle(cornerRadius: 35)
                                // FIX 2: Use the correct property name 'color' instead of 'actualColor'
                                .fill(wallet.color)
                                
                                .overlay {
                                    VStack(alignment: .leading, spacing: 2) {
                                        // Use 'cardNo' only for Card types
                                        if wallet.type != .cash {
                                            Text(wallet.cardNo ?? "")
                                            Text(wallet.expDate ?? "")
                                        } else {
                                            Text(wallet.name) // Display name for cash
                                            Text("CASH")
                                        }
                                    }  .rotationEffect(.init(degrees: -90))
                                }
                                .matchedGeometryEffect(id: wallet.id, in: animation)
                                .frame(width: 300, height: 500)
                                .clipShape(.rect(cornerRadius: 30))
                                .padding(5)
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
    }

    @ViewBuilder
    func ExpensesListView() -> some View {
        GeometryReader { proxy in
            let size = proxy.size

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    ForEach(expenses) { expense in
                        ExpenseCardView(expense: expense)
                    }
                }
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

struct ExpenseCardView: View {
    var expense: Expense
    @State var showView: Bool = false
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: expense.category.icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 45, height: 45)

            VStack(alignment: .leading, spacing: 8) {
                Text(expense.sentTo)
                    .fontWeight(.bold)
                Text(expense.category.name)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 8) {
                Text("₹ \(expense.amount)")
                    .fontWeight(.bold)
                Text(expense.date.formatted(date: .numeric, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
        }
        .opacity(showView ? 1 : 0)
        .offset(y: showView ? 0 : 20)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(
                    .easeInOut(duration: 0.3).delay(
                        Double(getIndex() ?? 20) * 0.1
                    )
                ) {
                    showView = true
                }
            }
        }
    }

    func getIndex() -> Int? {
        let index =
            expenses.firstIndex { C1 in
                return C1.id == expense.id
            } ?? 0

        return index < 20 ? index : 20
    }
}

#Preview {
    WalletsView()
}

let expenses: [Expense] = [
    .init(
        id: "001",
        amount: 10.0,
        sentTo: "Gagan",
        category: .rent,
        walletId: "001",
        date: Date()
    ),
    .init(
        id: "002",
        amount: 20.0,
        sentTo: "Sejal",
        category: .investment,
        walletId: "002",
        date: Date()
    ),
    .init(
        id: "003",
        amount: 40.0,
        sentTo: "Amrish",
        category: .groceries,
        walletId: "003",
        date: Date()
    ),
    .init(
        id: "004",
        amount: 80.0,
        sentTo: "Yash",
        category: .miscellaneous,
        walletId: "004",
        date: Date()
    ),
]
