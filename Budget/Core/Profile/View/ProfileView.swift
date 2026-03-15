//
//  ProfileView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 13/10/25.
//


import SwiftUI

struct ProfileView: View {
    // MARK: - User State
    @State private var currentUserName: String = ""
    @State private var currentUserEmail: String = ""
    @State private var isLoading: Bool = true
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""

    // MARK: - UI State
    @State private var isAccountExpanded: Bool = false
    @State private var isPasswordExpanded: Bool = false
    @State private var isShowingPrivacyPolicy: Bool = false
    @State private var showingLogoutAlert: Bool = false

    // MARK: - Theme State
    @AppStorage("followSystemTheme") private var followSystemTheme: Bool = true
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            List {
                // MARK: 1. Account Options (Name and Email)
                Section("Account Details") {
                    if isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    } else {
                        DisclosureGroup("Update Profile", isExpanded: $isAccountExpanded) {
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Current Name: **\(currentUserName)**")
                                TextField("New Name", text: $currentUserName)
                                    .textFieldStyle(.roundedBorder)

                                Text("Current Email: **\(currentUserEmail)**")
                                TextField("New Email", text: $currentUserEmail)
                                    .textFieldStyle(.roundedBorder)
                                    .keyboardType(.emailAddress)

                                Button("Save Account Changes") {
                                    // TODO: Implement save profile API
                                    print("Account changes saved.")
                                    isAccountExpanded = false
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                            }
                            .padding(.top, 5)
                        }
                        .foregroundColor(.primary)
                    }
                }

                // MARK: 2. Change Password
                Section("Security") {
                    DisclosureGroup("Change Password", isExpanded: $isPasswordExpanded) {
                        VStack(spacing: 15) {
                            SecureField("New Password", text: $newPassword)
                                .textFieldStyle(.roundedBorder)
                            SecureField("Confirm Password", text: $confirmPassword)
                                .textFieldStyle(.roundedBorder)

                            Button("Update Password") {
                                // TODO: Implement change password API
                                print("Password updated.")
                                newPassword = ""
                                confirmPassword = ""
                                isPasswordExpanded = false
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                            .disabled(newPassword.isEmpty || newPassword != confirmPassword)
                        }
                        .padding(.top, 5)
                    }
                }

                // MARK: 3. Theme Settings
                Section("Theme Settings") {
                    Toggle("Follow System Theme", isOn: $followSystemTheme)
                        .onChange(of: followSystemTheme) { oldValue, newValue in
                            if newValue {
                                applyTheme()
                            }
                        }

                    Toggle("Dark Mode", isOn: $isDarkMode)
                        .disabled(followSystemTheme)
                        .opacity(followSystemTheme ? 0.5 : 1.0)
                        .onChange(of: isDarkMode) {
                            applyTheme()
                        }
                }

                // MARK: 4. Privacy Policy
                Section("Information") {
                    Button("Review Privacy Policy") {
                        isShowingPrivacyPolicy = true
                    }
                    .foregroundColor(.primary)
                }

                // MARK: 5. Log Out
                Section {
                    Button("Log Out") {
                        showingLogoutAlert = true
                    }
                    .foregroundColor(.red)
                }

            }
            .navigationTitle("Profile Settings")
            .sheet(isPresented: $isShowingPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .alert("Log Out", isPresented: $showingLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Log Out", role: .destructive) {
                    AuthService.shared.logout()
                }
            } message: {
                Text("Are you sure you want to log out?")
            }
        }
        .task {
            await fetchUserProfile()
        }
        .onAppear {
            applyTheme()
        }
        .preferredColorScheme(colorScheme)
    }

    private var colorScheme: ColorScheme? {
        if followSystemTheme {
            return nil // Follow system
        }
        return isDarkMode ? .dark : .light
    }

    private func applyTheme() {
        // The preferredColorScheme modifier handles the actual theme change
        // This is just for any additional logic needed
    }

    private func fetchUserProfile() async {
        isLoading = true
        do {
            let endpoint = "http://localhost:8080/me"
            let request = try await AuthService.shared.createAuthorizedRequest(endpoint: endpoint, method: "GET")
            let profile: UserProfile = try await AuthService.shared.executeRequest(request: request)
            currentUserName = profile.name
            currentUserEmail = profile.email
        } catch {
            print("Failed to fetch profile: \(error)")
        }
        isLoading = false
    }
}

struct UserProfile: Codable {
    let id: Int
    let name: String
    let email: String
}

// MARK: - Privacy Policy Sheet View (Requirement 4)
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    Text("Privacy Policy Summary")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Effective Date: October 2025")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("Data Collection")
                        .font(.headline)
                    Text("We collect only the essential data (Name, Email) required for account management and security. We do not share your personal information with third-party advertisers.")

                    Text("Data Usage")
                        .font(.headline)
                    Text("Your data is used solely to improve application performance, personalize your experience, and provide security measures for your account.")

                    Text("Security Measures")
                        .font(.headline)
                    Text("We use industry-standard encryption and security protocols to protect your password and transaction data.")

                    // Add more policy text here...
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileView()
}
