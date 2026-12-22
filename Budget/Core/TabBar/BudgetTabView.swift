//
//  BudgetTabView.swift
//  Budget
//
//  Liquid Glass design - Floating capsule tab bar
//

import SwiftUI

struct BudgetTabView: View {
    @State private var selectedTab: Tab = .wallets // TEMP: perf measurement — revert to .home
    @State private var showAddTransaction: Bool = false
    @ObservedObject private var scanner = ScannerCoordinator.shared

    enum Tab: Int, CaseIterable {
        case home = 0
        case insights = 1
        case add = 2
        case wallets = 3
        case profile = 4

        var icon: String {
            switch self {
            case .home: return "house"
            case .insights: return "chart.bar"
            case .add: return "plus"
            case .wallets: return "creditcard"
            case .profile: return "person"
            }
        }

        var filledIcon: String {
            switch self {
            case .home: return "house.fill"
            case .insights: return "chart.bar.fill"
            case .add: return "plus"
            case .wallets: return "creditcard.fill"
            case .profile: return "person.fill"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Content
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .insights:
                    InsightsView()
                case .add:
                    Color.clear // Placeholder, sheet handles this
                case .wallets:
                    WalletsView()
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Floating Tab Bar
            floatingTabBar

            // Confirmation toast — only mounted while visible (insertion transition)
            if let message = scanner.toastMessage {
                confirmationToast(message)
                    .padding(.bottom, 106)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(2)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: scanner.toastMessage)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sheet(isPresented: $showAddTransaction) {
            CreateTransactionView()
                .presentationDetents([.large])
                .presentationCornerRadius(DesignTokens.Radii.sheet)
        }
        .fullScreenCover(isPresented: $scanner.isPresented) {
            ReceiptScannerView()
        }
        .onChange(of: scanner.pendingPrefill) { _, prefill in
            // Edit on the scanner result → open Add Expense pre-filled
            guard prefill != nil else { return }
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.4))
                showAddTransaction = true
            }
        }
    }

    // MARK: - Confirmation Toast
    private func confirmationToast(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(DesignTokens.Gradients.accent, in: Circle())

            Text(message)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(DesignTokens.Colors.ink)
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .glassCapsule(strong: true)
        .shadow(color: DesignTokens.Shadows.soft.color,
                radius: DesignTokens.Shadows.soft.radius,
                y: DesignTokens.Shadows.soft.y)
    }

    // MARK: - Floating Tab Bar
    private var floatingTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.rawValue) { tab in
                if tab == .add {
                    // Center Add Button
                    addButton
                } else {
                    tabButton(for: tab)
                }
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 66)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
        }
        .overlay {
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [DesignTokens.Colors.glassHighlight, DesignTokens.Colors.glassBorder.opacity(0.3)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.5
                )
        }
        .shadow(color: DesignTokens.Shadows.tabBar.color,
                radius: DesignTokens.Shadows.tabBar.radius,
                x: 0, y: DesignTokens.Shadows.tabBar.y)
        .padding(.horizontal, 18)
        .padding(.bottom, 20)
    }

    // MARK: - Tab Button
    private func tabButton(for tab: Tab) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            ZStack {
                // Active pill: glassStrong capsule with inner top highlight
                if selectedTab == tab {
                    Capsule()
                        .fill(DesignTokens.Colors.glassStrong)
                        .overlay {
                            Capsule()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [DesignTokens.Colors.glassHighlight, .clear],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ),
                                    lineWidth: 0.5
                                )
                        }
                }

                Image(systemName: selectedTab == tab ? tab.filledIcon : tab.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(selectedTab == tab ? DesignTokens.Colors.accent : DesignTokens.Colors.ink2)
            }
            .frame(width: 50, height: 44)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Add Button
    private var addButton: some View {
        Button {
            showAddTransaction = true
        } label: {
            ZStack {
                // Solid accent circle + inner white top line
                Circle()
                    .fill(DesignTokens.Colors.accent)
                    .overlay {
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.45), .clear],
                                    startPoint: .top,
                                    endPoint: .center
                                ),
                                lineWidth: 1
                            )
                    }

                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 52, height: 52)
            .shadow(color: .black.opacity(0.28), radius: 8, x: 0, y: 6)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    BudgetTabView()
}
