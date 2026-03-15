//
//  ExpenseService.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//

import Foundation

class ExpenseService {
    private let baseURL = "http://localhost:8080"
    private let jsonDecoder: JSONDecoder
    
    init() {
        self.jsonDecoder = JSONDecoder()
        self.jsonDecoder.dateDecodingStrategy = .iso8601
    }
    
    func fetchExpenses() async throws -> ExpenseResponseData {
        let endpoint = "\(baseURL)/expenses"
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "GET")
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
    
    func createExpense(request: ExpenseRequest) async throws -> Expense {
        let endpoint = "\(baseURL)/expenses"
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "POST", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
    
    func updateExpense(id: String, request: ExpenseRequest) async throws -> Expense {
        let endpoint = "\(baseURL)/expenses/\(id)"
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "PUT", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }

    func fetchExpenses(forWalletId walletId: String) async throws -> [Expense] {
        let endpoint = "\(baseURL)/expenses?wallet_id=\(walletId)"
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "GET")
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
}
