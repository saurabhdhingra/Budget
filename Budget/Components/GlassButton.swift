//
//  GlassButton.swift
//  Budget
//
//  Liquid Glass design - Glass material buttons
//

import SwiftUI

// Type-erased Shape to allow switching between different concrete shapes
private struct AnyShape: Shape {
    private let _path: (CGRect) -> Path

    init<S: Shape>(_ shape: S) {
        self._path = { rect in
            shape.path(in: rect)
        }
    }

    func path(in rect: CGRect) -> Path {
        _path(rect)
    }
}

// MARK: - Glass Button Style
struct GlassButtonStyle: ButtonStyle {
    enum Style {
        case add       // "+" button
        case action    // Cancel/Save capsule
        case primary   // Accent gradient (azure → cyan)
    }

    let style: Style

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .modifier(GlassButtonModifier(style: style, isPressed: configuration.isPressed))
    }
}

struct GlassButtonModifier: ViewModifier {
    let style: GlassButtonStyle.Style
    let isPressed: Bool

    func body(content: Content) -> some View {
        content
            .font(.system(size: fontSize, weight: fontWeight))
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .frame(minWidth: minWidth, minHeight: minHeight)
            .background(background)
            .clipShape(shape)
            .overlay(highlight)
            .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowY)
            .scaleEffect(isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: isPressed)
    }

    // MARK: - Style Properties

    private var fontSize: CGFloat {
        switch style {
        case .add: return 22
        case .action: return 15
        case .primary: return 16
        }
    }

    private var fontWeight: Font.Weight {
        switch style {
        case .add: return .medium
        case .action: return .semibold
        case .primary: return .semibold
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .add: return DesignTokens.Colors.ink.opacity(0.8)
        case .action: return DesignTokens.Colors.ink.opacity(0.9)
        case .primary: return .white
        }
    }

    private var horizontalPadding: CGFloat {
        switch style {
        case .add: return 0
        case .action: return 16
        case .primary: return 24
        }
    }

    private var verticalPadding: CGFloat {
        switch style {
        case .add: return 0
        case .action: return 8
        case .primary: return 14
        }
    }

    private var minWidth: CGFloat {
        switch style {
        case .add: return 36
        case .action: return 0
        case .primary: return 0
        }
    }

    private var minHeight: CGFloat {
        switch style {
        case .add: return 36
        case .action: return 32
        case .primary: return 48
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .add:
            // Glass material background
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(.ultraThinMaterial)
        case .action:
            Capsule()
                .fill(.ultraThinMaterial)
        case .primary:
            RoundedRectangle(cornerRadius: DesignTokens.Radii.button, style: .continuous)
                .fill(DesignTokens.Gradients.accent)
        }
    }

    private var shape: AnyShape {
        switch style {
        case .add:
            return AnyShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        case .action:
            return AnyShape(Capsule())
        case .primary:
            return AnyShape(RoundedRectangle(cornerRadius: DesignTokens.Radii.button, style: .continuous))
        }
    }

    @ViewBuilder
    private var highlight: some View {
        switch style {
        case .add:
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.6), .white.opacity(0.1)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.5
                )
        case .action:
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.6), .white.opacity(0.1)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.5
                )
        case .primary:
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
    }

    private var shadowColor: Color {
        switch style {
        case .add, .action:
            return .black.opacity(0.1)
        case .primary:
            return DesignTokens.Shadows.accentButton.color
        }
    }

    private var shadowRadius: CGFloat {
        switch style {
        case .add, .action: return 4
        case .primary: return 14
        }
    }

    private var shadowY: CGFloat {
        switch style {
        case .add, .action: return 2
        case .primary: return 6
        }
    }
}

// MARK: - Convenience Extensions
extension Button {
    func glassStyle(_ style: GlassButtonStyle.Style) -> some View {
        self.buttonStyle(GlassButtonStyle(style: style))
    }
}

// MARK: - Glass Add Button
struct GlassAddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
        }
        .glassStyle(.add)
    }
}

// MARK: - Glass Action Button
struct GlassActionButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .glassStyle(.action)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        GlassAddButton { }

        GlassActionButton(title: "Cancel") { }

        Button("Add Transaction") { }
            .glassStyle(.primary)
            .frame(maxWidth: .infinity)
    }
    .padding()
    .background(PlaneBackground())
}
