//
//  BudgetTabView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 06/10/25.
//

import SwiftUI

struct BudgetTabView: View {
    @State private var selectedTab = 0
    @State  private var showAddTransaction: Bool = false
    
    var body: some View {
        TabView(selection: $selectedTab){
            HomeView()
                .tabItem {
                    Image(systemName : selectedTab == 0 ? "house.fill" : "house")
                        .environment(\.symbolVariants, selectedTab == 0 ? .fill : .none)
                }
                .onAppear { selectedTab = 0}
                .tag(0)
            
            InsightsView()
                .tabItem {
                    Image(systemName : selectedTab == 1 ? "chart.bar.fill" : "chart.bar")
                        .environment(\.symbolVariants, selectedTab == 1 ? .fill : .none)
                }
                .onAppear { selectedTab = 1}
                .tag(1)
            
            Text("")
                .tabItem {
                        Image(systemName: "plus")
                }
                .onAppear { selectedTab = 2 }
                .tag(2)

            WalletsView()
                .tabItem {
                    Image(systemName : selectedTab == 3 ? "wallet.bifold.fill" : "wallet.bifold")
                        .environment(\.symbolVariants, selectedTab == 3 ? .fill : .none)
                }
                .onAppear { selectedTab = 3 }
                .tag(3)

          ProfileView()
                .tabItem {
                    Image(systemName : selectedTab == 4 ? "person.fill" : "person")
                        .environment(\.symbolVariants, selectedTab == 4 ? .fill : .none)
                }
                .onAppear { selectedTab = 4 }
                .tag(4)
        } .onChange(of: selectedTab,  {
            showAddTransaction = selectedTab == 2
        }).sheet(isPresented: $showAddTransaction, onDismiss: {
            selectedTab = 0
        }, content :{
            CreateTransactionView()
        })
        .tint(.green)
    }
}

#Preview {
    BudgetTabView()
}
