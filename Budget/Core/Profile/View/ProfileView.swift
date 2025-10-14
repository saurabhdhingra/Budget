//
//  ProfileView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 13/10/25.
//


import SwiftUI

struct ProfileView: View {
    // MARK: - Mock User State
    @State private var currentUserName: String = "Alex Johnson"
    @State private var currentUserEmail: String = "alex.j@example.com"
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""

    // MARK: - UI State
    @State private var isAccountExpanded: Bool = false
    @State private var isPasswordExpanded: Bool = false
    @State private var isShowingPrivacyPolicy: Bool = false

    // MARK: - Theme State (Requirement 3)
    @AppStorage("followSystemTheme") private var followSystemTheme: Bool = true
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            List {
                // MARK: 1. Account Options (Name and Email)
                Section("Account Details") {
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
                                // Logic to save name/email changes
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
                    .foregroundColor(.primary) // Ensure DisclosureGroup label color is readable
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
                                // Logic to validate and change password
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
                            // If switching back to system theme, apply it immediately.
                            if newValue {
                                applyTheme()
                            }
                        }

                    // This toggle is disabled when 'Follow System Theme' is true.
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
                        // Implement actual log out functionality here
                        print("User logged out.")
                    }
                    .foregroundColor(.red)
                }

            }
            .navigationTitle("Profile Settings")
            .sheet(isPresented: $isShowingPrivacyPolicy) {
                PrivacyPolicyView()
            }
        }
        // Apply the initial theme settings on load
        .onAppear {
            applyTheme()
        }
    }

    // Function to apply the theme based on state
    private func applyTheme() {
        // In a real app, this function would update the global environment
        // or appearance settings of the window.
        if followSystemTheme {
            print("Theme: Following System")
        } else if isDarkMode {
            print("Theme: Dark Mode Selected")
        } else {
            print("Theme: Light Mode Selected")
        }
    }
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
