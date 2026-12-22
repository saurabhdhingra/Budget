//
//  HeaderView.swift
//  Budget
//
//  Home header — collapses continuously with the sheet drag progress.
//  Interaction and morph are unchanged; only the appearance is tokenized
//  (gradient pills + glow, NO animated sheen — static gradient capsules).
//

import SwiftUI

struct HeaderView: View {
    let name: String
    let balance: Double
    let distributions: [DistributionItem]
    let progress: CGFloat // 0 = collapsed (sheet down), 1 = expanded (sheet up)
    var onScan: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top section that collapses
            VStack(alignment: .leading, spacing: 4) {
                // Welcome text - fades out when expanded
                Text("Welcome back")
                    .font(.system(size: 15))
                    .foregroundStyle(DesignTokens.Colors.ink2)
                    .opacity(Double(1 - progress))
                    .frame(height: (1 - progress) * 20.0)

                // Name - always visible, glass Scan button trailing it
                HStack(alignment: .center) {
                    Text(name)
                        .font(.system(size: progress > 0.5 ? 24 : 30, weight: .bold))
                        .foregroundStyle(DesignTokens.Colors.ink)
                        .scalable()
                        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: progress > 0.5)

                    Spacer(minLength: 12)

                    GlassCircleButton(systemImage: "viewfinder", action: onScan)
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.top, 60)

            // Balance section
            VStack(alignment: .leading, spacing: 6) {
                // Label - fades out when expanded
                Text("Spent this month")
                    .font(.system(size: 15))
                    .foregroundStyle(DesignTokens.Colors.ink2)
                    .opacity(Double(1 - progress))
                    .frame(height: (1 - progress) * 18.0)

                HStack(alignment: .center, spacing: 16) {
                    // Amount
                    Text("₹\(Int(balance).formatted())")
                        .font(.system(size: progress > 0.5 ? 32 : 42, weight: .bold))
                        .foregroundStyle(DesignTokens.Colors.ink)
                        .monospacedDigit()
                        .scalable()
                        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: progress > 0.5)

                    // Badge - shows when expanded
                    if progress > 0.3 {
                        comparisonBadge
                            .transition(.opacity.combined(with: .scale(scale: 0.8)))
                    }

                    Spacer()

                    // Compact distribution bar when expanded
                    if progress > 0.5 {
                        compactDistributionBar
                            .transition(.opacity.combined(with: .move(edge: .trailing)))
                    }
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
            .padding(.top, 12)

            // Full distribution section - collapses when expanded
            if progress < 0.5 {
                VStack(alignment: .leading, spacing: 16) {
                    // Full distribution bar
                    fullDistributionBar
                        .padding(.top, 20)

                    // Category breakdown rows
                    categoryBreakdown
                }
                .padding(.horizontal, DesignTokens.Spacing.screenPadding)
                .opacity(Double(1 - (progress * 2)))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.spring(response: 0.4, dampingFraction: 0.86), value: progress > 0.5)
    }

    // MARK: - Comparison Badge
    private var comparisonBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "arrow.down")
                .font(.system(size: 10, weight: .bold))
            Text("12% vs May")
                .font(.system(size: 13, weight: .semibold))
        }
        .foregroundStyle(DesignTokens.Colors.positive)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background {
            Capsule()
                .fill(DesignTokens.Colors.positiveBackground)
        }
    }

    // MARK: - Pill Segment (flat category-colour capsule)
    private func pillSegment(for item: DistributionItem, cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(item.category.color)
    }

    // MARK: - Compact Distribution Bar (top 2 + Others)
    private var compactDistributionBar: some View {
        let topTwo = Array(distributions.prefix(2))
        let othersTotal = distributions.dropFirst(2).reduce(0) { $0 + $1.percentage }
        let total = max(distributions.reduce(0) { $0 + $1.percentage }, 0.001)
        let othersItem = DistributionItem(name: "Others", amount: 0, percentage: othersTotal, category: .others)

        return HStack(spacing: 3) {
            ForEach(topTwo) { item in
                pillSegment(for: item, cornerRadius: 12)
                    .frame(width: max(8, CGFloat(item.percentage / total) * 80))
            }
            if othersTotal > 0 {
                pillSegment(for: othersItem, cornerRadius: 12)
                    .frame(width: max(8, CGFloat(othersTotal / total) * 80))
            }
        }
        .frame(height: 24)
    }

    // MARK: - Full Distribution Bar (up to 5 gradient segments)
    private var fullDistributionBar: some View {
        let total = max(distributions.reduce(0) { $0 + $1.percentage }, 0.001)

        return GeometryReader { geometry in
            HStack(spacing: 5) {
                ForEach(distributions.prefix(5)) { item in
                    pillSegment(for: item, cornerRadius: 20)
                        .frame(width: max(16, CGFloat(item.percentage / total) * (geometry.size.width - CGFloat(distributions.prefix(5).count - 1) * 5)))
                }
            }
        }
        .frame(height: 40)
    }

    // MARK: - Category Breakdown (gradient dots + category text colours)
    private var categoryBreakdown: some View {
        let displayItems = Array(distributions.prefix(5))
        let total = max(distributions.reduce(0) { $0 + $1.percentage }, 0.001)

        return VStack(spacing: 12) {
            ForEach(displayItems) { item in
                HStack {
                    // Gradient dot + Category name
                    HStack(spacing: 8) {
                        CategoryDot(category: item.category)

                        Text(item.name)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(item.style.text)
                            .scalable(0.7)
                    }

                    Spacer(minLength: 8)

                    // Amount
                    Text("₹\(Int(item.amount).formatted())")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(DesignTokens.Colors.ink)
                        .monospacedDigit()
                        .scalable(0.7)

                    // Percentage
                    Text("\(Int(item.percentage / total * 100))%")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(item.style.text)
                        .frame(width: 40, alignment: .trailing)
                }
            }
        }
    }
}

#Preview {
    VStack {
        HeaderView(
            name: "Saurabh Dhingra",
            balance: 38400,
            distributions: [
                DistributionItem(name: "Rent", amount: 15000, percentage: 39, category: .rent),
                DistributionItem(name: "Groceries", amount: 8500, percentage: 22, category: .groceries),
                DistributionItem(name: "Electronics", amount: 6200, percentage: 16, category: .electronics),
                DistributionItem(name: "Leisure", amount: 5100, percentage: 13, category: .leisure),
                DistributionItem(name: "Others", amount: 3600, percentage: 10, category: .others)
            ],
            progress: 0
        )
        Spacer()
    }
    .background(PlaneBackground())
}
