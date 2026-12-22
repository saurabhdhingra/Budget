//
//  HomeView.swift
//  Budget
//
//  Liquid Glass design - Home screen with draggable sheet
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    // Sheet drag state — plain @State, not @GestureState: @GestureState
    // resets to zero before .onEnded runs, which made the snap decision
    // ignore the drag distance (slow drags always rolled back)
    @State private var sheetOffset: CGFloat = 0
    @State private var sheetExpanded: Bool = false

    // Layout constants
    private let collapsedSheetTop: CGFloat = 420
    private let expandedSheetTop: CGFloat = 160

    private var currentSheetTop: CGFloat {
        let base = sheetExpanded ? expandedSheetTop : collapsedSheetTop
        return base + sheetOffset
    }

    private var progress: CGFloat {
        let range = collapsedSheetTop - expandedSheetTop
        let current = collapsedSheetTop - currentSheetTop
        return max(0, min(1, current / range))
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                // Shared page plane
                PlaneBackground()

                // Header (collapsing)
                HeaderView(
                    name: "Saurabh Dhingra",
                    balance: viewModel.totalBalance,
                    distributions: viewModel.distributions,
                    progress: progress,
                    onScan: { ScannerCoordinator.shared.present() }
                )

                // Draggable Sheet
                draggableSheet(geometry: geometry)
            }
        }
        .task {
            await viewModel.fetchData()
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }

    // MARK: - Draggable Sheet
    private func draggableSheet(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // Grabber
            grabber

            // Filter chips
            filterChips
                .padding(.top, 12)

            // Recent Activities header
            HStack {
                Text("Recent Activities")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(DesignTokens.Colors.ink)
                Spacer()
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.top, 16)
            .padding(.bottom, 8)

            // Transactions list
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    if viewModel.isLoading && viewModel.monthlyExpenses.isEmpty {
                        loadingState
                    } else if viewModel.monthlyExpenses.isEmpty {
                        emptyState
                    } else {
                        transactionsList
                    }
                }
                .padding(.bottom, 120) // Space for tab bar
            }
        }
        .frame(maxWidth: .infinity)
        .background {
            let shape = UnevenRoundedRectangle(
                cornerRadii: .init(topLeading: DesignTokens.Radii.sheet, topTrailing: DesignTokens.Radii.sheet)
            )
            ZStack {
                shape.fill(.ultraThinMaterial)
                shape.fill(DesignTokens.Colors.surface)
            }
            .overlay(alignment: .top) {
                // Hairline border on the top edge
                shape.strokeBorder(DesignTokens.Colors.border, lineWidth: 1)
            }
            .shadow(color: DesignTokens.Shadows.sheet.color,
                    radius: DesignTokens.Shadows.sheet.radius,
                    y: DesignTokens.Shadows.sheet.y)
            .ignoresSafeArea(edges: .bottom)
        }
        .offset(y: currentSheetTop)
        .gesture(sheetDragGesture)
    }

    // MARK: - Grabber
    private var grabber: some View {
        Capsule()
            .fill(DesignTokens.Colors.grabber)
            .frame(width: 36, height: 5)
            .padding(.top, 8)
    }

    // MARK: - Filter Chips
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All Wallets", isSelected: true)
                FilterChip(title: "All Categories", isSelected: false)
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
        }
    }

    // MARK: - Transactions List
    private var transactionsList: some View {
        ForEach(viewModel.monthlyExpenses, id: \.month) { group in
            VStack(alignment: .leading, spacing: 0) {
                // Month header
                Text(group.month)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.ink3)
                    .padding(.horizontal, DesignTokens.Spacing.screenPadding)
                    .padding(.top, 16)
                    .padding(.bottom, 8)

                // Transactions
                ForEach(Array(group.expenses.enumerated()), id: \.element.id) { index, expense in
                    VStack(spacing: 0) {
                        TransactionView(expense: expense)
                            .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                        if index < group.expenses.count - 1 {
                            Divider()
                                .background(DesignTokens.Colors.divider)
                                .padding(.leading, DesignTokens.Spacing.screenPadding + 58)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Loading State
    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Loading transactions...")
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Colors.ink2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 40))
                .foregroundStyle(DesignTokens.Colors.ink3)
            Text("No expenses found")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(DesignTokens.Colors.ink)
            Text("Add your first transaction to get started!")
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Colors.ink2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    // MARK: - Sheet Drag Gesture
    private var sheetDragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                // Track the finger, clamped to the sheet's travel range
                let base = sheetExpanded ? expandedSheetTop : collapsedSheetTop
                let proposed = base + value.translation.height
                sheetOffset = max(expandedSheetTop, min(collapsedSheetTop, proposed)) - base
            }
            .onEnded { value in
                let velocity = value.predictedEndTranslation.height - value.translation.height
                let projectedPosition = currentSheetTop + velocity * 0.3

                // Determine snap position based on projected position
                let midPoint = (collapsedSheetTop + expandedSheetTop) / 2

                withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                    sheetExpanded = projectedPosition < midPoint
                    sheetOffset = 0
                }
            }
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .medium))

            Image(systemName: "chevron.down")
                .font(.system(size: 10, weight: .semibold))
        }
        .foregroundStyle(isSelected ? DesignTokens.Colors.ink : DesignTokens.Colors.ink2)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassCapsule(strong: isSelected)
    }
}

#Preview {
    HomeView()
}
