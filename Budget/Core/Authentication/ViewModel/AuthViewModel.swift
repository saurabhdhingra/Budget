//
//  AuthViewModel.swift
//  Budget
//
//  ViewModel for authentication flow
//

import Foundation
import Combine

class AuthViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""

    @MainActor
    func login() async throws {
        try await AuthService.shared.login(
            email: email,
            password: password
        )
    }

    @MainActor
    func register() async throws {
        // Validate passwords match
        guard password == confirmPassword else {
            throw AuthError.passwordMismatch
        }

        try await AuthService.shared.register(
            name: name,
            email: email,
            password: password
        )
    }
}

// MARK: - Auth Errors
enum AuthError: LocalizedError {
    case passwordMismatch

    var errorDescription: String? {
        switch self {
        case .passwordMismatch:
            return "Passwords do not match"
        }
    }
}
