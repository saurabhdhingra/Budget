//
//  WalletService.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//

import Foundation

class WalletService {
    static let shared = WalletService()
    
    private let baseURL = "http://localhost:8080"
    
    private init() {}
    
    func createWallet(request: WalletRequest) async throws -> WalletModel {
        let endpoint = "\(baseURL)/wallets"
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "POST", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
    
    func fetchWallets() async throws -> [WalletModel] {
        let endpoint = "\(baseURL)/wallets"
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "GET")
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
    
    func updateWallet(id: String, request: WalletRequest) async throws -> WalletModel {
        let endpoint = "\(baseURL)/wallets/\(id)"
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "PUT", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
    
    func deleteWallet(id: String) async throws {
        let endpoint = "\(baseURL)/wallets/\(id)"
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

