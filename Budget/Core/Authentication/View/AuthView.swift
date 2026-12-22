//
//  AuthView.swift
//  Budget
//
//  Liquid Glass design - Authentication screen with brand mark
//

import SwiftUI

struct AuthView: View {
    @StateObject var viewModel = AuthViewModel()

    // State for switching between Login and Register
    @State private var isLoginMode: Bool = true
    @State private var showPassword: Bool = false
    @State private var showConfirmPassword: Bool = false

    // State for loading and errors
    @State private var isLoading = false
    @State private var errorMessage: String?

    // Ambient glow drift
    @State private var glowDrift = false

    var body: some View {
        ZStack {
            // Shared plane (both themes)
            PlaneBackground()

            // Ambient azure/cyan conic glow, top-right corner
            ambientGlow
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 32) {
                    // Auth content starts 78pt below the top
                    Spacer().frame(height: 78)

                    // Brand Mark
                    brandMark

                    // Title & Subtitle
                    titleSection

                    // Form Fields
                    formFields

                    // Forgot Password
                    if isLoginMode {
                        Button {
                            // TODO: Handle forgot password
                        } label: {
                            Text("Forgot password?")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(DesignTokens.Colors.accent)
                        }
                    }

                    // Primary Button
                    primaryButton

                    // Divider
                    dividerSection

                    // Social Buttons
                    socialButtons

                    // Footer Toggle
                    footerToggle

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isLoginMode)
    }

    // MARK: - Ambient Glow (removed — plain plane background per spec)
    private var ambientGlow: some View {
        EmptyView()
    }

    // MARK: - Brand Mark (flat accent rounded square + wordmark)
    private var brandMark: some View {
        VStack(spacing: 12) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(DesignTokens.Colors.accent)
                    .frame(width: 78, height: 78)

                Text("₹")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white)
            }

            // Wordmark
            Text("LEDGER")
                .font(.system(size: 15, weight: .bold))
                .tracking(3)
                .foregroundStyle(DesignTokens.Colors.ink2)
        }
    }

    // MARK: - Title Section
    private var titleSection: some View {
        VStack(spacing: 8) {
            Text(isLoginMode ? "Welcome back" : "Create account")
                .font(.system(size: 30, weight: .heavy))
                .foregroundStyle(DesignTokens.Colors.ink)

            Text(isLoginMode ? "Sign in to continue tracking your expenses" : "Start tracking your expenses today")
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(DesignTokens.Colors.ink2)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Form Fields
    private var formFields: some View {
        VStack(spacing: 16) {
            // Name field (signup only)
            if !isLoginMode {
                AuthTextField(
                    placeholder: "Full Name",
                    text: $viewModel.name,
                    icon: "person"
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Email field
            AuthTextField(
                placeholder: "Email",
                text: $viewModel.email,
                icon: "envelope",
                keyboardType: .emailAddress
            )

            // Password field
            AuthTextField(
                placeholder: "Password",
                text: $viewModel.password,
                icon: "lock",
                isSecure: !showPassword,
                showToggle: true,
                isToggled: $showPassword
            )

            // Confirm password (signup only)
            if !isLoginMode {
                AuthTextField(
                    placeholder: "Confirm Password",
                    text: $viewModel.confirmPassword,
                    icon: "lock",
                    isSecure: !showConfirmPassword,
                    showToggle: true,
                    isToggled: $showConfirmPassword
                )
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            // Error message
            if let errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DesignTokens.Colors.negative)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
        }
    }

    // MARK: - Primary Button
    private var primaryButton: some View {
        Button {
            Task {
                isLoading = true
                errorMessage = nil
                do {
                    if isLoginMode {
                        try await viewModel.login()
                    } else {
                        try await viewModel.register()
                    }
                } catch {
                    errorMessage = error.localizedDescription
                }
                isLoading = false
            }
        } label: {
            HStack {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(isLoginMode ? "Sign In" : "Create Account")
                        .font(.system(size: 17, weight: .semibold))
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background {
                RoundedRectangle(cornerRadius: DesignTokens.Radii.button, style: .continuous)
                    .fill(DesignTokens.Gradients.accent)
            }
            .overlay {
                RoundedRectangle(cornerRadius: DesignTokens.Radii.button, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.3), .clear],
                            startPoint: .top,
                            endPoint: .center
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: DesignTokens.Shadows.accentButton.color,
                    radius: DesignTokens.Shadows.accentButton.radius,
                    x: 0, y: DesignTokens.Shadows.accentButton.y)
        }
        .disabled(isLoading)
    }

    // MARK: - Divider Section
    private var dividerSection: some View {
        HStack(spacing: 16) {
            Rectangle()
                .fill(DesignTokens.Colors.divider)
                .frame(height: 1)

            Text("or continue with")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(DesignTokens.Colors.ink2)

            Rectangle()
                .fill(DesignTokens.Colors.divider)
                .frame(height: 1)
        }
    }

    // MARK: - Social Buttons
    private var socialButtons: some View {
        HStack(spacing: 16) {
            SocialButton(
                title: "Apple",
                icon: "apple.logo"
            ) {
                // TODO: Apple Sign In
            }

            SocialButton(
                title: "Google",
                iconImage: "g.circle.fill"
            ) {
                // TODO: Google Sign In
            }
        }
    }

    // MARK: - Footer Toggle
    private var footerToggle: some View {
        HStack(spacing: 4) {
            Text(isLoginMode ? "Don't have an account?" : "Already have an account?")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(DesignTokens.Colors.ink2)

            Button {
                withAnimation {
                    isLoginMode.toggle()
                    errorMessage = nil
                }
            } label: {
                Text(isLoginMode ? "Sign up" : "Sign in")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.accent)
            }
        }
    }
}

// MARK: - Auth Text Field
struct AuthTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = ""
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    var showToggle: Bool = false
    @Binding var isToggled: Bool

    init(
        placeholder: String,
        text: Binding<String>,
        icon: String = "",
        keyboardType: UIKeyboardType = .default,
        isSecure: Bool = false,
        showToggle: Bool = false,
        isToggled: Binding<Bool> = .constant(false)
    ) {
        self.placeholder = placeholder
        self._text = text
        self.icon = icon
        self.keyboardType = keyboardType
        self.isSecure = isSecure
        self.showToggle = showToggle
        self._isToggled = isToggled
    }

    var body: some View {
        HStack(spacing: 14) {
            // Icon
            if !icon.isEmpty {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(DesignTokens.Colors.ink2)
                    .frame(width: 24)
            }

            // Text Field
            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(.never)
                }
            }
            .font(DesignTokens.Typography.body)
            .foregroundStyle(DesignTokens.Colors.ink)

            // Show/Hide Toggle
            if showToggle {
                Button {
                    isToggled.toggle()
                } label: {
                    Image(systemName: isToggled ? "eye" : "eye.slash")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(DesignTokens.Colors.ink2)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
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

// MARK: - Social Button
struct SocialButton: View {
    let title: String
    var icon: String = ""
    var iconImage: String = ""
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if !icon.isEmpty {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                } else if !iconImage.isEmpty {
                    Image(systemName: iconImage)
                        .font(.system(size: 20, weight: .medium))
                }

                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(DesignTokens.Colors.ink)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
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
        .buttonStyle(.plain)
    }
}

#Preview {
    AuthView()
}
