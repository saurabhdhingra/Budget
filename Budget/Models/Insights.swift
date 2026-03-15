//
//  TimeInterval.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//

import Foundation

enum AnalyticsInterval: String, CaseIterable, Codable {
    case daily = "daily"     // Last 7 days
    case monthly = "monthly" // Last 12 months
    case yearly = "yearly"   // Last 5 years
    
    var displayTitle: String {
        switch self {
        case .daily: return "Last 7 Days"
        case .monthly: return "Last 12 Months"
        case .yearly: return "Last 5 Years"
        }
    }
}

struct InsightsRequest: Codable, Sendable {
    let interval: AnalyticsInterval
    let walletId: String?
    let category: String?
    
    enum CodingKeys: String, CodingKey {
        case interval, category
        case walletId = "wallet_id"
    }
}

struct BarChartDataPoint: Codable, Sendable, Identifiable {
    let id: String
    let label: String // e.g., "Mon", "Oct", "2024"
    let amount: Double
}

struct InsightsResponse: Codable, Sendable {
    let chartData: [BarChartDataPoint]
    let topTransactions: [Expense]
}
