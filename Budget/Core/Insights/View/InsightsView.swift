//
//  InsightsView.swift
//  Budget
//
//  Utopian Glass — Insights: glass segmented control, capsule bar chart with
//  dashed average rule + accent-gradient active bar, Top Transactions with deltas.
//

import Charts
import SwiftUI

struct InsightsView: View {
    @StateObject private var viewModel = InsightsViewModel()
    @State private var rawSelectedLabel: String?

    // Filter state (mutually exclusive pickers)
    @State private var isWalletsExpanded: Bool = false
    @State private var isCategoriesExpanded: Bool = false

    var selectedPoint: BarChartDataPoint? {
        guard let label = rawSelectedLabel else { return nil }
        return viewModel.chartData.first(where: { $0.label == label })
    }

    /// The bar carrying the accent gradient + value chip: the selected one, else the latest.
    private var activeLabel: String? {
        rawSelectedLabel ?? viewModel.chartData.last?.label
    }

    private var averageAmount: Double {
        guard !viewModel.chartData.isEmpty else { return 0 }
        return viewModel.totalAmount / Double(viewModel.chartData.count)
    }

    var body: some View {
        ZStack(alignment: .top) {
            PlaneBackground()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Spacer for header
                    Color.clear.frame(height: 60)

                    // Glass Segmented Control
                    glassSegmentedControl
                        .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                    // Filter Chips
                    filterSection
                        .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                    // Chart Card
                    chartCard
                        .padding(.horizontal, DesignTokens.Spacing.screenPadding)

                    // Top Transactions (with ± delta line)
                    topTransactionsCard
                        .padding(.horizontal, DesignTokens.Spacing.screenPadding)
                        .padding(.bottom, 120) // Tab bar space
                }
            }

            // Sticky Header
            stickyHeader
        }
        .task {
            await viewModel.loadInsights()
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

    // MARK: - Sticky Header
    private var stickyHeader: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Insights")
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

    // MARK: - Glass Segmented Control
    private var glassSegmentedControl: some View {
        HStack(spacing: 4) {
            ForEach(AnalyticsInterval.allCases, id: \.self) { interval in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        viewModel.selectedInterval = interval
                        viewModel.filtersDidChange()
                    }
                } label: {
                    Text(interval.rawValue.capitalized)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            viewModel.selectedInterval == interval
                            ? DesignTokens.Colors.ink
                            : DesignTokens.Colors.ink2
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background {
                            if viewModel.selectedInterval == interval {
                                // System-segmented look: plain thumb, subtle shadow
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(DesignTokens.Colors.segThumb)
                                    .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background {
            RoundedRectangle(cornerRadius: DesignTokens.Radii.segment, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: DesignTokens.Radii.segment, style: .continuous)
                .fill(DesignTokens.Colors.segTrack)
        }
    }

    // MARK: - Filter Section
    private var filterSection: some View {
        HStack(alignment: .top, spacing: 12) {
            // Wallet Filter
            FilterDropdown(
                title: viewModel.wallets.first(where: { $0.id == viewModel.selectedWalletId })?.name ?? "All Wallets",
                isExpanded: $isWalletsExpanded,
                options: [("All Wallets", nil as String?)] + viewModel.wallets.map { ($0.name, $0.id) },
                selectedId: viewModel.selectedWalletId,
                onSelect: { id in
                    viewModel.selectedWalletId = id
                    viewModel.filtersDidChange()
                    isWalletsExpanded = false
                }
            )
            .onChange(of: isWalletsExpanded) { _, expanded in
                if expanded { isCategoriesExpanded = false }
            }

            // Category Filter
            FilterDropdown(
                title: viewModel.selectedCategory ?? "All Categories",
                isExpanded: $isCategoriesExpanded,
                categoryOptions: [("All Categories", nil as String?)] + TransactionCategory.allCases.map { ($0.name, $0.rawValue) },
                selectedCategory: viewModel.selectedCategory,
                onSelectCategory: { category in
                    viewModel.selectedCategory = category
                    viewModel.filtersDidChange()
                    isCategoriesExpanded = false
                }
            )
            .onChange(of: isCategoriesExpanded) { _, expanded in
                if expanded { isWalletsExpanded = false }
            }

            Spacer()
        }
    }

    // MARK: - Chart Card
    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total · \(viewModel.selectedInterval.displayTitle)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(DesignTokens.Colors.ink2)

                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("₹\(Int(viewModel.totalAmount).formatted())")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(DesignTokens.Colors.ink)
                            .monospacedDigit()

                        // Comparison badge
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down")
                                .font(.system(size: 10, weight: .bold))
                            Text("12%")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundStyle(DesignTokens.Colors.positive)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background {
                            Capsule()
                                .fill(DesignTokens.Colors.positiveBackground)
                        }
                    }
                }
                Spacer()
            }

            // Chart
            if viewModel.isLoading && viewModel.chartData.isEmpty {
                ProgressView()
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            } else if viewModel.chartData.isEmpty {
                emptyChartState
            } else {
                barChart
            }
        }
        .padding(DesignTokens.Spacing.cardPadding)
        .glassCard()
    }

    // MARK: - Bar Chart (capsule bars, trailing axis, flat accent active bar)

    /// Rounded y-axis top so the gridlines land on tidy values and the
    /// tallest bar stays below the top rule.
    private var yAxisTop: Double {
        let maxValue = viewModel.chartData.map(\.amount).max() ?? 0
        guard maxValue > 0 else { return 1 }
        if maxValue < 1000 { return (maxValue * 1.15).rounded(.up) }
        return (maxValue * 1.15 / 1000).rounded(.up) * 1000
    }

    private var barChart: some View {
        Chart {
            ForEach(viewModel.chartData) { point in
                BarMark(
                    x: .value("Period", point.label),
                    y: .value("Expenses", point.amount)
                )
                .clipShape(Capsule())
                .foregroundStyle(
                    point.label == activeLabel
                    ? DesignTokens.Colors.accent
                    : DesignTokens.Colors.inert
                )
                .annotation(position: .leading, alignment: .top, spacing: 6) {
                    // Value label to the left of the active bar's top
                    if point.label == activeLabel {
                        Text(compactCurrency(point.amount))
                            .font(.system(size: 15, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(DesignTokens.Colors.accent)
                    }
                }
                .opacity(rawSelectedLabel == nil || rawSelectedLabel == point.label ? 1 : 0.4)
            }
        }
        .chartXSelection(value: $rawSelectedLabel)
        .chartYScale(domain: 0...yAxisTop)
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let label = value.as(String.self) {
                        Text(label)
                            .font(.system(size: 12, weight: label == activeLabel ? .bold : .semibold))
                            .foregroundStyle(
                                label == activeLabel
                                ? DesignTokens.Colors.ink
                                : DesignTokens.Colors.ink2
                            )
                    }
                }
            }
        }
        .chartYAxis {
            // Trailing right-aligned labels; solid top and baseline,
            // dashed midline — all 1pt divider colour.
            AxisMarks(position: .trailing, values: [0, yAxisTop / 2, yAxisTop]) { value in
                if let amount = value.as(Double.self) {
                    AxisGridLine(stroke: StrokeStyle(
                        lineWidth: 1,
                        dash: amount == yAxisTop / 2 ? [4, 4] : []
                    ))
                    .foregroundStyle(DesignTokens.Colors.divider)

                    AxisValueLabel(horizontalSpacing: 10) {
                        Text(compactCurrency(amount))
                            .font(.system(size: 13))
                            .monospacedDigit()
                            .foregroundStyle(DesignTokens.Colors.ink2)
                    }
                }
            }
        }
        .frame(height: 190)
    }

    private func compactCurrency(_ amount: Double) -> String {
        if amount >= 1000 {
            let value = amount / 1000
            let formatted = value.formatted(.number.precision(.fractionLength(value < 100 ? 1 : 0)))
            return "₹\(formatted)k"
        }
        return "₹\(Int(amount).formatted())"
    }

    // MARK: - Empty Chart State
    private var emptyChartState: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 32))
                .foregroundStyle(DesignTokens.Colors.ink3)
            Text("No data for this period")
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Colors.ink2)
        }
        .frame(height: 190)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Top Transactions
    private var topTransactionsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Top transactions")
                .font(DesignTokens.Typography.subheading)
                .foregroundStyle(DesignTokens.Colors.ink)
                .padding(.leading, 4)
                .padding(.top, DesignTokens.Spacing.sectionTop - 10)

            VStack(spacing: 0) {
                if viewModel.topTransactions.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "tray")
                            .font(.system(size: 28))
                            .foregroundStyle(DesignTokens.Colors.ink3)
                        Text("No transactions")
                            .font(DesignTokens.Typography.body)
                            .foregroundStyle(DesignTokens.Colors.ink2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(Array(viewModel.topTransactions.enumerated()), id: \.element.id) { index, expense in
                        TopTransactionRow(expense: expense)
                            .padding(.horizontal, 16)

                        if index < viewModel.topTransactions.count - 1 {
                            Divider()
                                .background(DesignTokens.Colors.divider)
                                .padding(.leading, 74)
                        }
                    }
                }
            }
            .glassCard()
        }
    }
}

// MARK: - Top Transaction Row (amount + period-over-period delta beneath it)
struct TopTransactionRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 14) {
            CategoryIconTile(category: expense.category, size: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(expense.description)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.ink)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Text(expense.category.name)
                    Text("·")
                    Text(formattedDate)
                }
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(DesignTokens.Colors.ink2)
                .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("₹\(Int(expense.amount).formatted())")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(DesignTokens.Colors.ink)
                    .monospacedDigit()

                deltaLabel
            }
        }
        .padding(.vertical, 12)
    }

    // 0% in ink2; increases (spending more) in negative, decreases in positive.
    private var deltaLabel: some View {
        let delta = expense.deltaPercent ?? 0
        let text: String
        let color: Color
        if delta > 0 {
            text = "+\(Int(delta.rounded()))%"
            color = DesignTokens.Colors.negative
        } else if delta < 0 {
            text = "−\(Int(abs(delta).rounded()))%"
            color = DesignTokens.Colors.positive
        } else {
            text = "0%"
            color = DesignTokens.Colors.ink2
        }
        return Text(text)
            .font(.system(size: 12, weight: .bold))
            .monospacedDigit()
            .foregroundStyle(color)
    }

    private var formattedDate: String {
        Formatters.dayMonth.string(from: expense.date)
    }
}

// MARK: - Filter Dropdown (glass chip + inline glass picker)
struct FilterDropdown: View {
    let title: String
    @Binding var isExpanded: Bool
    var options: [(String, String?)] = []
    var selectedId: String? = nil
    var onSelect: ((String?) -> Void)? = nil
    var categoryOptions: [(String, String?)] = []
    var selectedCategory: String? = nil
    var onSelectCategory: ((String?) -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Chip button
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                        .lineLimit(1)

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundStyle(DesignTokens.Colors.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .glassCapsule(strong: isExpanded)
            }
            .buttonStyle(.plain)

            // Dropdown content
            if isExpanded {
                VStack(alignment: .leading, spacing: 0) {
                    if !options.isEmpty {
                        ForEach(options, id: \.0) { option in
                            Button {
                                onSelect?(option.1)
                            } label: {
                                HStack {
                                    Text(option.0)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(DesignTokens.Colors.ink)
                                    Spacer()
                                    if selectedId == option.1 {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(DesignTokens.Colors.accent)
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)

                            if option.0 != options.last?.0 {
                                Divider().background(DesignTokens.Colors.divider)
                            }
                        }
                    } else if !categoryOptions.isEmpty {
                        ForEach(categoryOptions, id: \.0) { option in
                            Button {
                                onSelectCategory?(option.1)
                            } label: {
                                HStack {
                                    Text(option.0)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(DesignTokens.Colors.ink)
                                    Spacer()
                                    if selectedCategory == option.1 {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(DesignTokens.Colors.accent)
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)

                            if option.0 != categoryOptions.last?.0 {
                                Divider().background(DesignTokens.Colors.divider)
                            }
                        }
                    }
                }
                .glassCard(cornerRadius: DesignTokens.Radii.cardSmall)
                .padding(.top, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

#Preview {
    InsightsView()
}
