//
//  InsightsViewModel.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//

import Foundation
import Combine

final class InsightsViewModel: ObservableObject {
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Filters (usually bound to UI picker/text fields)
    @Published var selectedInterval: AnalyticsInterval = .monthly
    @Published var selectedWalletId: String? = nil // nil means all wallets
    @Published var selectedCategory: String? = nil // nil means all categories
    
    // Data published to the View
    @Published var chartData: [BarChartDataPoint] = []
    @Published var topTransactions: [Expense] = []
    @Published var wallets: [WalletModel] = []

    // Computed total from chart data
    var totalAmount: Double {
        chartData.reduce(0) { $0 + $1.amount }
    }
    
    private let insightsService: InsightsService
    private let walletService = WalletService.shared
    
    init(insightsService: InsightsService = InsightsService()) {
        self.insightsService = insightsService
    }
    
    /// Performs the network request based on the currently selected filters.
    @MainActor
    func loadInsights() async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let insightsTask = fetchData()
            async let walletsTask = walletService.fetchWallets()
            
            let (response, fetchedWallets) = try await (insightsTask, walletsTask)
            
            self.chartData = response.chartData
            self.topTransactions = response.topTransactions
            self.wallets = fetchedWallets
            
        } catch {
            let localizedError = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            self.errorMessage = "Failed to load insights: \(localizedError)"
            print("Error loading insights: \(error)")
        }
        
        isLoading = false
    }

    private func fetchData() async throws -> InsightsResponse {
        let request = InsightsRequest(
            interval: selectedInterval,
            walletId: selectedWalletId,
            category: selectedCategory
        )
        return try await insightsService.fetchInsights(request: request)
    }
    
    // Helper function to trigger a reload when filters change (e.g., from a .onChange modifier in SwiftUI)
    @MainActor
    func filtersDidChange() {
        // Debounce or run immediately, depending on performance needs
        Task {
            await loadInsights()
        }
    }
}
