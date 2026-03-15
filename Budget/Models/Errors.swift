//
//  NetworkError.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//

import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case badStatusCode(Int)
    case decodingFailed(Error)
    case apiError(APIError)
    case noData
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The URL provided was invalid."
        case .invalidResponse: return "The server returned an invalid response."
        case .badStatusCode(let code): return "Request failed with status code: \(code)."
        case .decodingFailed(let error): return "Failed to decode response: \(error.localizedDescription)"
        case .apiError(let error): return error.errorDescription
        case .noData: return "The server returned no data."
        case .unknown: return "An unknown network error occurred."
        }
    }
}

struct APIError: Decodable, Sendable, LocalizedError {
    let error: String?
    let details: String?
    let message: String? // Some handlers might use message
    
    var errorDescription: String? {
        if let details = details {
            return "\(error ?? "Error"): \(details)"
        }
        return error ?? message ?? "Unknown API Error"
    }
}
