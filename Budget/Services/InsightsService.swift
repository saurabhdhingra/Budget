//
//  InsightsService.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//

import Foundation

class InsightsService {
    
    private let baseURL = "http://localhost:8080/analytics"
    private let jsonDecoder: JSONDecoder
    
    init() {
        self.jsonDecoder = JSONDecoder()
        self.jsonDecoder.dateDecodingStrategy = .iso8601
    }

    func fetchInsights(request: InsightsRequest) async throws -> InsightsResponse {
        let urlRequest = try await AuthService.shared.createAuthorizedRequest(endpoint: baseURL, method: "POST", body: request)
        return try await AuthService.shared.executeRequest(request: urlRequest)
    }
}
