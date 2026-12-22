//
//  WalletService.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//

import Foundation

class WalletService {
    static let shared = WalletService()

    private init() {}

    func createWallet(request: WalletRequest) async throws -> WalletModel {
        let endpoint = APIConfig.Endpoints.wallets
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "POST", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
    
    func fetchWallets() async throws -> [WalletModel] {
        let endpoint = APIConfig.Endpoints.wallets
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "GET")
        // Older servers serialize an empty wallet list as JSON null — treat it as [].
        let wallets: [WalletModel]? = try await AuthService.shared.executeRequest(request: urlRequest)
        return wallets ?? []
    }

    func updateWallet(id: String, request: WalletRequest) async throws -> WalletModel {
        let endpoint = APIConfig.Endpoints.wallet(id: id)
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "PUT", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }

    func deleteWallet(id: String) async throws {
        let endpoint = APIConfig.Endpoints.wallet(id: id)
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "DELETE")
        
        let (_, response) = try await URLSession.shared.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        let statusCode = httpResponse.statusCode
        
        guard (200...204).contains(statusCode) else {
            throw NetworkError.badStatusCode(statusCode)
        }
    }
}

