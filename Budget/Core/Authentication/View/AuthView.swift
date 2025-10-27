//
//  LoginView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 26/10/25.
//

import SwiftUI

struct LoginView: View {
    @StateObject var viewModel = LoginViewModel()
    
    // State for switching between Login and Register
    private enum AuthMode {
        case login, register
    }
    @State private var authMode: AuthMode = .login
    
    // Form fields
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    
    // State for loading and errors
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 20) {
            Text(authMode == .login ? "Log In" : "Register")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Picker("Mode", selection: $authMode) {
                Text("Log In").tag(AuthMode.login)
                Text("Register").tag(AuthMode.register)
            }
            .pickerStyle(.segmented)
            
            // Name field only shows in register mode
            if authMode == .register {
                TextField("Name", text: $name)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
            
            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            if isLoading {
                ProgressView()
            } else {
                Button(authMode == .login ? "Log In" : "Create Account") {
                    performAuthAction()
                }
                .buttonStyle(.borderedProminent)
            }
            
            if let errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .animation(.easeInOut, value: authMode)
    }
    
}
