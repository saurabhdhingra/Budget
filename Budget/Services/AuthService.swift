//
//  AuthService.swift
//  Budget
//
//  Created by Saurabh Dhingra on 26/10/25.
//

import Combine
import Foundation

@MainActor
class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var isAuthenticated: Bool = false

    // Base URL for your API
    private let baseURL = "http://localhost:8080"

    // Define keys for UserDefaults
    private let accessTokenKey = "accessToken"
    private let expiryDateKey = "expiryDate"

    // JSON Encoder/Decoder
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
    
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        // Custom date decoding to handle ISO8601 with and without fractional seconds
        let formatterWithFractional = ISO8601DateFormatter()
        formatterWithFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let formatterWithoutFractional = ISO8601DateFormatter()
        formatterWithoutFractional.formatOptions = [.withInternetDateTime]

        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)

            if let date = formatterWithFractional.date(from: dateString) {
                return date
            }
            if let date = formatterWithoutFractional.date(from: dateString) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Cannot decode date: \(dateString)"
            )
        }
        return decoder
    }()

    // Computed properties for token storage (⚠️ Use Keychain in production)
    var accessToken: String? {
        get { UserDefaults.standard.string(forKey: accessTokenKey) }
        set { UserDefaults.standard.setValue(newValue, forKey: accessTokenKey) }
    }

    var expiryDate: Date? {
        get { UserDefaults.standard.object(forKey: expiryDateKey) as? Date }
        set { UserDefaults.standard.setValue(newValue, forKey: expiryDateKey) }
    }

    init() {
        // Check token validity on app start
        checkTokenValidity()
    }

    // Checks if a valid, non-expired token exists
    private func checkTokenValidity() {
        guard let token = accessToken, let date = expiryDate else {
            self.isAuthenticated = false
            return
        }

        // Check if the token is still valid
        if Date() < date {
            self.isAuthenticated = true
        } else {
            self.isAuthenticated = false
            // Token is expired, try to refresh it
            Task {
                try? await refreshAccessToken()
            }
        }
    }

    // Call this when your app enters the foreground
    func refreshIfNeeded() {
        guard let expiry = expiryDate, accessToken != nil else { return }

        let oneHourFromNow = Calendar.current.date(
            byAdding: .hour,
            value: 1,
            to: Date()
        )!

        // Proactively refresh if the token expires within the next hour
        if expiry < oneHourFromNow {
            Task {
                do {
                    print("Token expiring soon, refreshing proactively...")
                    try await refreshAccessToken()
                } catch {
                    print(
                        "Proactive token refresh failed: \(error.localizedDescription)"
                    )
                    logout()
                }
            }
        }
    }

    // MARK: - Public API (with URLSession)

    func login(email: String, password: String) async throws {
        let endpoint = "\(baseURL)/login"
        let parameters = LoginRequest(email: email, password: password)

        do {
            let authResponse: AuthResponse = try await postRequest(
                endpoint: endpoint,
                parameters: parameters
            )

            // Per your spec, login doesn't return expiry. We assume 24 hours.
            let expiryInSeconds = 86400
            saveToken(
                token: authResponse.token,
                expiryInSeconds: expiryInSeconds
            )

        } catch {
            print("Login failed: \(error.localizedDescription)")
            throw error
        }
    }

    func register(name: String, email: String, password: String) async throws {
        let endpoint = "\(baseURL)/register"
        let parameters = RegistrationRequest(
            name: name,
            email: email,
            password: password
        )

        do {
            let authResponse: AuthResponse = try await postRequest(
                endpoint: endpoint,
                parameters: parameters
            )

            // Assume 24-hour expiry for new registration
            let expiryInSeconds = 86400
            saveToken(
                token: authResponse.token,
                expiryInSeconds: expiryInSeconds
            )

        } catch {
            print("Registration failed: \(error.localizedDescription)")
            throw error
        }
    }

    func refreshAccessToken() async throws {
        guard let oldToken = accessToken else {
            throw AuthError.notLoggedIn
        }

        let endpoint = "\(baseURL)/refreshToken"
        let parameters = RefreshTokenRequest(oldToken: oldToken)

        do {
            let refreshResponse: RefreshTokenResponse = try await postRequest(
                endpoint: endpoint,
                parameters: parameters
            )

            // This time, we use the expiry time from the server
            saveToken(
                token: refreshResponse.newToken,
                expiryInSeconds: refreshResponse.expiryTime
            )
            print("Token refresh successful.")

        } catch {
            print("Token refresh failed: \(error.localizedDescription)")
            // If refresh fails, log the user out completely
            logout()
            throw error
        }
    }

    func logout() {
        print("Logging out.")
        accessToken = nil
        expiryDate = nil
        isAuthenticated = false
    }

    // MARK: - Private Helpers

    /// A generic, reusable POST function using URLSession
    private func postRequest<T: Codable, U: Codable>(
        endpoint: String,
        parameters: T
    ) async throws -> U {
        guard let url = URL(string: endpoint) else {
            throw AuthError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Encode the parameters into JSON data
        request.httpBody = try encoder.encode(parameters)

        // Make the network call
        let (data, response) = try await URLSession.shared.data(for: request)

        // Check for a valid HTTP response
        guard let httpResponse = response as? HTTPURLResponse,
            (200...299).contains(httpResponse.statusCode)
        else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw AuthError.invalidResponse(statusCode: statusCode)
        }

        // Decode the successful response
        do {
            return try decoder.decode(U.self, from: data)
        } catch {
            throw AuthError.decodingError(error)
        }
    }

    private func saveToken(token: String, expiryInSeconds: Int) {
        let now = Date()
        let expiry = Calendar.current.date(
            byAdding: .second,
            value: expiryInSeconds,
            to: now
        )!

        self.accessToken = token
        self.expiryDate = expiry
        self.isAuthenticated = true
    }

    func createAuthorizedRequest<T: Encodable>(
        endpoint: String,
        method: String,
        body: T?
    ) async throws -> URLRequest {
        guard let url = URL(string: endpoint) else {
            throw NetworkError.invalidURL
        }

        let token = accessToken

        var request = URLRequest(url: url)
        request.httpMethod = method

        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = token {
            request.setValue(
                "Bearer \(token)",
                forHTTPHeaderField: "Authorization"
            )
        }

        if let body = body {
            request.httpBody = try encoder.encode(body)
        }

        return request
    }
    
    // Overload for no body
    func createAuthorizedRequest(
        endpoint: String,
        method: String
    ) async throws -> URLRequest {
        try await createAuthorizedRequest(endpoint: endpoint, method: method, body: nil as String?)
    }

    func executeRequest<T: Decodable>(request: URLRequest) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        let statusCode = httpResponse.statusCode

        guard (200...299).contains(statusCode) else {
            if let apiError = try? decoder.decode(
                APIError.self,
                from: data
            ) {
                throw NetworkError.apiError(apiError)
            }
            throw NetworkError.badStatusCode(statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }

    // Custom errors for better debugging
    enum AuthError: Error, LocalizedError {
        case notLoggedIn
        case invalidURL
        case invalidResponse(statusCode: Int)
        case decodingError(Error)

        var errorDescription: String? {
            switch self {
            case .notLoggedIn:
                return "You are not logged in."
            case .invalidURL:
                return "Invalid server URL."
            case .invalidResponse(let statusCode):
                if statusCode == 409 {
                    return "This email is already registered. Please log in."
                } else if statusCode == 401 {
                    return "Invalid email or password."
                }
                return "Server error (Status: \(statusCode))."
            case .decodingError(let error):
                return "Failed to parse server response: \(error.localizedDescription)"
            }
        }
    }
}

