//
//  AuthModels.swift
//  Budget
//
//  Created by Saurabh Dhingra on 26/10/25.
//

import Foundation

struct LoginRequest:  Sendable, Codable {
    let email : String
    let password : String
}

struct RegistrationRequest: Sendable,  Codable {
    let name : String
    let email : String
    let password : String
}

struct RefreshTokenRequest:  Sendable, Codable {
    let oldToken: String
}

struct AuthResponse:  Sendable, Codable {
    let token: String
}

struct RefreshTokenResponse:  Sendable, Codable {
    let newToken: String
    let expiryTime: Int
}
