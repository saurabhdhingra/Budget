//
//  APIConfig.swift
//  Budget
//
//  Central configuration for API endpoints
//

import Foundation

enum APIConfig {
    // MARK: - Base URL Configuration

    /// Change this to your Mac's local IP when testing on a physical device
    /// Run `ipconfig getifaddr en0` in Terminal to get your IP
    ///
    /// Examples:
    /// - Simulator: "localhost"
    /// - Physical device: "192.168.1.100" (use your actual IP)
    #if targetEnvironment(simulator)
    private static let host = "localhost"
    #else
    private static let host = "192.168.29.189"  // Mac's LAN IP — update if it changes (run `ipconfig getifaddr en0`)
    #endif

    private static let port = "8080"

    // MARK: - Computed URLs

    static var baseURL: String {
        "http://\(host):\(port)"
    }

    static var analyticsURL: String {
        "\(baseURL)/analytics"
    }

    // MARK: - Endpoints

    enum Endpoints {
        // Auth
        static var login: String { "\(baseURL)/login" }
        static var register: String { "\(baseURL)/register" }
        static var refreshToken: String { "\(baseURL)/refreshToken" }
        static var me: String { "\(baseURL)/me" }

        // Wallets
        static var wallets: String { "\(baseURL)/wallets" }
        static func wallet(id: String) -> String { "\(baseURL)/wallets/\(id)" }

        // Expenses
        static var expenses: String { "\(baseURL)/expenses" }
        static func expense(id: String) -> String { "\(baseURL)/expenses/\(id)" }
        static func expensesByWallet(walletId: String) -> String { "\(baseURL)/expenses?wallet_id=\(walletId)" }
    }
}
