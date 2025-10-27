//
//  LoginViewModel.swift
//  Budget
//
//  Created by Saurabh Dhingra on 26/10/25.
//

import Foundation

import Combine

class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""

    
    @MainActor
    func login() async throws {
        try await AuthService.shared.login(
            email: email,
            password: password,
        )
    }
}
