//
//  NetworkError.swift
//  Budget
//
//  Created by Saurabh Dhingra on 27/10/25.
//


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
        case .apiError(let error): return error.message
        case .noData: return "The server returned no data."
        case .unknown: return "An unknown network error occurred."
        }
    }
}
