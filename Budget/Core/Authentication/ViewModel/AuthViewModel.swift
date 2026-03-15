//
//  LoginViewModel.swift
//  Budget
//
//  Created by Saurabh Dhingra on 26/10/25.
//

import Foundation

import Combine

class AuthViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var email: String = ""
    @Published var password: String = ""

    
    @MainActor
    func login() async throws {
        try await AuthService.shared.login(
            email: email,
            password: password
        )
    }
    
    @MainActor
    func register() async throws {
        try await AuthService.shared.register(
            name: name,
            email: email,
            password: password
        )
    }
}
