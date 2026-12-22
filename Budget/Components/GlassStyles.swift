//
//  GlassStyles.swift
//  Budget
//
//  Shared HIG building blocks: the page plane, opaque content cards,
//  sticky glass headers and glass chrome. Glass is for chrome only —
//  content is always opaque.
//

import SwiftUI

// MARK: - Page Plane
/// The single shared page background for every screen.
struct PlaneBackground: View {
    var body: some View {
        DesignTokens.Colors.planeFlat
            .ignoresSafeArea()
    }
}

// MARK: - Content Card (opaque)
private struct SurfaceCardModifier: ViewModifier {
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(DesignTokens.Colors.surface, in: shape)
            .clipShape(shape)
            // Subtle neumorphic depth — a soft paired shadow lifts the card off
            // the plane without borders or glows, keeping the flat palette intact.
            .shadow(color: DesignTokens.Neumorphic.darkShadow,
                    radius: DesignTokens.Neumorphic.radius, x: 0, y: DesignTokens.Neumorphic.offset)
            .shadow(color: DesignTokens.Neumorphic.lightShadow,
                    radius: DesignTokens.Neumorphic.radius, x: 0, y: -DesignTokens.Neumorphic.offset)
    }
}

extension View {
    /// Opaque content card: solid surface, 22pt continuous corners,
    /// no border, no shadow. (Name kept from the glass era — every content
    /// card in the app routes through here.)
    func glassCard(cornerRadius: CGFloat = DesignTokens.Radii.card,
                   material: Material = .ultraThinMaterial) -> some View {
        modifier(SurfaceCardModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Glass Capsule (chrome: chips, toasts, action bars)
private struct GlassCapsuleModifier: ViewModifier {
    var strong: Bool

    func body(content: Content) -> some View {
        content
            .background {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(strong ? DesignTokens.Colors.glassStrong : DesignTokens.Colors.glass)
            }
            .overlay {
                Capsule().strokeBorder(DesignTokens.Colors.glassBorder, lineWidth: 1)
            }
            .clipShape(Capsule())
    }
}

extension View {
    func glassCapsule(strong: Bool = false) -> some View {
        modifier(GlassCapsuleModifier(strong: strong))
    }
}

// MARK: - Glass Circle Button (chrome: Scan, header "+", scanner back)
struct GlassCircleButton: View {
    let systemImage: String
    var size: CGFloat = 44
    var iconSize: CGFloat = 17
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(DesignTokens.Colors.ink)
                .frame(width: size, height: size)
                .background {
                    Circle().fill(.ultraThinMaterial)
                    Circle().fill(DesignTokens.Colors.glass)
                }
                .overlay {
                    Circle().strokeBorder(DesignTokens.Colors.glassBorder, lineWidth: 1)
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Accent Icon Tile (scan entry card, avatar) — flat accent
struct AccentIconTile: View {
    let systemImage: String
    var size: CGFloat = 42
    var cornerRadius: CGFloat = 12
    var iconSize: CGFloat = 18

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        Image(systemName: systemImage)
            .font(.system(size: iconSize, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(DesignTokens.Colors.accent, in: shape)
    }
}

// MARK: - Sticky Glass Header (chrome)
/// Pinned translucent title bar; content scrolls under it and shows through the blur.
struct StickyGlassHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack {
            Text(title)
                .font(DesignTokens.Typography.pageTitle)
                .foregroundStyle(DesignTokens.Colors.ink)
            Spacer()
            trailing
        }
        .padding(.horizontal, DesignTokens.Spacing.screenPadding)
        .padding(.vertical, 12)
        .background {
            Rectangle().fill(.regularMaterial)
            DesignTokens.Colors.glassPlane
        }
        .ignoresSafeArea(edges: .top)
    }
}

extension StickyGlassHeader where Trailing == EmptyView {
    init(title: String) {
        self.init(title: title, trailing: { EmptyView() })
    }
}

// MARK: - Category Icon Tile (transaction rows, top transactions) — flat
struct CategoryIconTile: View {
    let category: TransactionCategory
    var size: CGFloat = 46
    var cornerRadius: CGFloat = 13
    var iconSize: CGFloat = 18

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        Image(systemName: category.icon)
            .font(.system(size: iconSize, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(category.color, in: shape)
    }
}

// MARK: - Legend Dot — flat
struct CategoryDot: View {
    let category: TransactionCategory
    var size: CGFloat = 9

    var body: some View {
        Circle()
            .fill(category.color)
            .frame(width: size, height: size)
    }
}

// MARK: - Positive/Negative Pill Badge
struct DeltaPill: View {
    let text: String
    var positive: Bool = true

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(positive ? DesignTokens.Colors.positive : DesignTokens.Colors.negative)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                positive ? DesignTokens.Colors.positiveBackground : DesignTokens.Colors.negativeBackground,
                in: Capsule())
    }
}
