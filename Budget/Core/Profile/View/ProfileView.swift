//
//  ProfileView.swift
//  Budget
//
//  Liquid Glass design - Profile screen with identity card and stat tiles
//

import SwiftUI

struct ProfileView: View {
    // MARK: - User State
    @State private var currentUserName: String = ""
    @State private var currentUserEmail: String = ""
    @State private var isLoading: Bool = true

    // MARK: - Sheet State
    @State private var showEditProfile: Bool = false
    @State private var showChangePassword: Bool = false
    @State private var isShowingPrivacyPolicy: Bool = false
    @State private var showingLogoutAlert: Bool = false

    // MARK: - Theme State (drives the app-wide colour scheme via BudgetApp)
    @EnvironmentObject private var themeManager: ThemeManager

    // Sample stats (would come from ViewModel in real app)
    private let totalSpent: Double = 38400
    private let walletCount: Int = 3
    private let transactionCount: Int = 42

    var body: some View {
        ZStack(alignment: .top) {
            PlaneBackground()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // Spacer for header
                    Color.clear.frame(height: 60)

                    // Identity Card
                    identityCard
                        .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                    // Stat Tiles
                    statTiles
                        .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                    // Account Section
                    sectionCard(title: "Account") {
                        SettingsRow(
                            icon: "person.crop.circle",
                            title: "Update Profile",
                            showChevron: true
                        ) {
                            showEditProfile = true
                        }

                        Divider().background(DesignTokens.Colors.divider)

                        SettingsRow(
                            icon: "lock.shield",
                            title: "Change Password",
                            showChevron: true
                        ) {
                            showChangePassword = true
                        }
                    }
                    .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                    // Appearance Section
                    sectionCard(title: "Appearance") {
                        SettingsToggleRow(
                            icon: "circle.lefthalf.filled",
                            title: "Follow System Theme",
                            isOn: $themeManager.followSystemTheme
                        )

                        Divider().background(DesignTokens.Colors.divider)

                        SettingsToggleRow(
                            icon: "moon.fill",
                            title: "Dark Mode",
                            isOn: $themeManager.darkMode,
                            isDisabled: themeManager.followSystemTheme
                        )
                    }
                    .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                    // Information Section
                    sectionCard(title: "Information") {
                        SettingsRow(
                            icon: "doc.text",
                            title: "Privacy Policy",
                            showChevron: true
                        ) {
                            isShowingPrivacyPolicy = true
                        }
                    }
                    .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                    // Log Out Button
                    logoutButton
                        .padding(.horizontal, DesignTokens.Spacing.screenPadding)
                        .padding(.bottom, 120) // Tab bar space
                }
            }

            // Sticky Header
            stickyHeader
        }
        .task {
            await fetchUserProfile()
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileSheet(name: $currentUserName, email: $currentUserEmail)
                .presentationDetents([.medium])
                .presentationCornerRadius(DesignTokens.Radii.sheet)
        }
        .sheet(isPresented: $showChangePassword) {
            ChangePasswordSheet()
                .presentationDetents([.medium])
                .presentationCornerRadius(DesignTokens.Radii.sheet)
        }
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

    // MARK: - Sticky Header
    private var stickyHeader: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Profile")
                    .font(DesignTokens.Typography.pageTitle)
                    .tracking(-0.6)
                    .foregroundStyle(DesignTokens.Colors.ink)
                Spacer()
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
        .background {
            ZStack {
                Rectangle().fill(.regularMaterial)
                DesignTokens.Colors.glassPlane
            }
            .ignoresSafeArea(edges: .top)
        }
    }

    // MARK: - Identity Card
    private var identityCard: some View {
        Button {
            showEditProfile = true
        } label: {
            HStack(spacing: 16) {
                // Avatar — flat accent circle
                ZStack {
                    Circle()
                        .fill(DesignTokens.Colors.accent)
                        .frame(width: 62, height: 62)

                    Text(initials)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                }

                // Info
                VStack(alignment: .leading, spacing: 4) {
                    if isLoading {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(DesignTokens.Colors.inert)
                            .frame(width: 120, height: 20)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(DesignTokens.Colors.inert)
                            .frame(width: 160, height: 16)
                    } else {
                        Text(currentUserName)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(DesignTokens.Colors.ink)

                        Text(currentUserEmail)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(DesignTokens.Colors.ink2)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.ink2)
            }
            .padding(16)
            .glassCard()
        }
        .buttonStyle(.plain)
    }

    private var initials: String {
        let components = currentUserName.split(separator: " ")
        let firstInitial = components.first?.prefix(1) ?? "U"
        let lastInitial = components.count > 1 ? components.last?.prefix(1) ?? "" : ""
        return "\(firstInitial)\(lastInitial)".uppercased()
    }

    // MARK: - Stat Tiles
    private var statTiles: some View {
        HStack(spacing: 12) {
            StatTile(
                title: "Spent",
                value: "₹\(formatAmount(totalSpent))",
                icon: "indianrupeesign.circle.fill",
                color: TransactionCategory.rent.style.text
            )

            StatTile(
                title: "Wallets",
                value: "\(walletCount)",
                icon: "creditcard.fill",
                color: DesignTokens.Colors.accent
            )

            StatTile(
                title: "Txns",
                value: "\(transactionCount)",
                icon: "arrow.left.arrow.right",
                color: TransactionCategory.groceries.style.text
            )
        }
    }

    private func formatAmount(_ amount: Double) -> String {
        if amount >= 1000 {
            return String(format: "%.1fk", amount / 1000)
        }
        return "\(Int(amount))"
    }

    // MARK: - Section Card
    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sectionBottom) {
            Text(title)
                .font(DesignTokens.Typography.subheading)
                .foregroundStyle(DesignTokens.Colors.ink)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                content()
            }
            .glassCard()
        }
    }

    // MARK: - Log Out Button
    private var logoutButton: some View {
        Button {
            showingLogoutAlert = true
        } label: {
            HStack {
                Spacer()
                Text("Log Out")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.negative)
                Spacer()
            }
            .padding(.vertical, 16)
            .glassCard(cornerRadius: DesignTokens.Radii.cardSmall)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Fetch Profile
    private func fetchUserProfile() async {
        isLoading = true
        do {
            let endpoint = APIConfig.Endpoints.me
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

// MARK: - Stat Tile
struct StatTile: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(DesignTokens.Colors.ink)
                .monospacedDigit()

            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(DesignTokens.Colors.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .glassCard(cornerRadius: DesignTokens.Radii.cardSmall)
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    var showChevron: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(DesignTokens.Colors.ink2)
                    .frame(width: 24)

                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(DesignTokens.Colors.ink)

                Spacer()

                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(DesignTokens.Colors.ink2)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Settings Toggle Row
struct SettingsToggleRow: View {
    let icon: String
    let title: String
    @Binding var isOn: Bool
    var isDisabled: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(DesignTokens.Colors.ink2)
                .frame(width: 24)

            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(DesignTokens.Colors.ink)

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(DesignTokens.Colors.accent)
                .disabled(isDisabled)
                .opacity(isDisabled ? 0.5 : 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

// MARK: - Edit Profile Sheet
struct EditProfileSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var name: String
    @Binding var email: String

    @State private var editedName: String = ""
    @State private var editedEmail: String = ""

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                GlassActionButton(title: "Cancel") { dismiss() }
                Spacer()
                Text("Edit Profile")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.ink)
                Spacer()
                GlassActionButton(title: "Save") {
                    name = editedName
                    email = editedEmail
                    dismiss()
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.vertical, 16)

            // Form
            VStack(spacing: 16) {
                FormTextField(placeholder: "Full Name", text: $editedName, icon: "person")
                FormTextField(placeholder: "Email", text: $editedEmail, icon: "envelope", keyboardType: .emailAddress)
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.top, 20)

            Spacer()
        }
        .background(PlaneBackground())
        .onAppear {
            editedName = name
            editedEmail = email
        }
    }
}

// MARK: - Change Password Sheet
struct ChangePasswordSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentPassword: String = ""
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                GlassActionButton(title: "Cancel") { dismiss() }
                Spacer()
                Text("Change Password")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.ink)
                Spacer()
                GlassActionButton(title: "Save") {
                    // TODO: Implement password change
                    dismiss()
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.vertical, 16)

            // Form
            VStack(spacing: 16) {
                FormTextField(placeholder: "Current Password", text: $currentPassword, icon: "lock", isSecure: true)
                FormTextField(placeholder: "New Password", text: $newPassword, icon: "lock.fill", isSecure: true)
                FormTextField(placeholder: "Confirm Password", text: $confirmPassword, icon: "lock.fill", isSecure: true)
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.top, 20)

            Spacer()
        }
        .background(PlaneBackground())
    }
}

// MARK: - Form Text Field
struct FormTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = ""
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            if !icon.isEmpty {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(DesignTokens.Colors.ink2)
                    .frame(width: 24)
            }

            if isSecure {
                SecureField(placeholder, text: $text)
                    .font(DesignTokens.Typography.body)
                    .foregroundStyle(DesignTokens.Colors.ink)
            } else {
                TextField(placeholder, text: $text)
                    .font(DesignTokens.Typography.body)
                    .foregroundStyle(DesignTokens.Colors.ink)
                    .keyboardType(keyboardType)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: DesignTokens.Radii.cardSmall, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: DesignTokens.Radii.cardSmall, style: .continuous)
                .fill(DesignTokens.Colors.surface)
        }
        .overlay {
            RoundedRectangle(cornerRadius: DesignTokens.Radii.cardSmall, style: .continuous)
                .strokeBorder(DesignTokens.Colors.border, lineWidth: 1)
        }
    }
}

struct UserProfile: Codable {
    let id: Int
    let name: String
    let email: String
}

// MARK: - Privacy Policy Sheet View
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Privacy Policy Summary")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(DesignTokens.Colors.ink)

                    Text("Effective Date: October 2025")
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(DesignTokens.Colors.ink2)

                    policySection(title: "Data Collection", content: "We collect only the essential data (Name, Email) required for account management and security. We do not share your personal information with third-party advertisers.")

                    policySection(title: "Data Usage", content: "Your data is used solely to improve application performance, personalize your experience, and provide security measures for your account.")

                    policySection(title: "Security Measures", content: "We use industry-standard encryption and security protocols to protect your password and transaction data.")

                    Spacer()
                }
                .padding(DesignTokens.Spacing.screenPadding)
            }
            .background(PlaneBackground())
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(DesignTokens.Colors.accent)
                }
            }
        }
    }

    private func policySection(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(DesignTokens.Colors.ink)
            Text(content)
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Colors.ink2)
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(ThemeManager.shared)
}
