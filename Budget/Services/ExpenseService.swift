//
//  ExpenseService.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//

import Foundation

class ExpenseService {
    private let jsonDecoder: JSONDecoder

    init() {
        self.jsonDecoder = JSONDecoder()
        self.jsonDecoder.dateDecodingStrategy = .iso8601
    }

    func fetchExpenses() async throws -> ExpenseResponseData {
        let endpoint = APIConfig.Endpoints.expenses
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "GET")
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }

    func createExpense(request: ExpenseRequest) async throws -> Expense {
        let endpoint = APIConfig.Endpoints.expenses
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "POST", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }

    func updateExpense(id: String, request: ExpenseRequest) async throws -> Expense {
        let endpoint = APIConfig.Endpoints.expense(id: id)
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "PUT", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }

    func fetchExpenses(forWalletId walletId: String) async throws -> [Expense] {
        let endpoint = APIConfig.Endpoints.expensesByWallet(walletId: walletId)
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "GET")
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
}
