//
//  Neumorphism.swift
//  Budget
//
//  Soft-UI (neumorphic) surface + a scalable-text helper. Neumorphism gives
//  content a gentle extruded feel with a paired light/dark shadow, while staying
//  minimal — it layers under the existing flat surfaces without changing colours.
//

import SwiftUI

// MARK: - Neumorphic shadow tokens
extension DesignTokens {
    enum Neumorphic {
        /// Lower-right (ambient depth) shadow.
        static let darkShadow = Color(light: Color.black.opacity(0.10), dark: Color.black.opacity(0.45))
        /// Upper-left (key light) highlight.
        static let lightShadow = Color(light: Color.white.opacity(0.90), dark: Color.white.opacity(0.06))
        static let radius: CGFloat = 10
        static let offset: CGFloat = 6
    }
}

// MARK: - Neumorphic surface
private struct NeumorphicModifier: ViewModifier {
    var cornerRadius: CGFloat
    var fill: Color

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(fill, in: shape)
            .clipShape(shape)
            // Dual shadows: dark lower-right + light upper-left = soft extrusion.
            .shadow(color: DesignTokens.Neumorphic.darkShadow,
                    radius: DesignTokens.Neumorphic.radius,
                    x: DesignTokens.Neumorphic.offset,
                    y: DesignTokens.Neumorphic.offset)
            .shadow(color: DesignTokens.Neumorphic.lightShadow,
                    radius: DesignTokens.Neumorphic.radius,
                    x: -DesignTokens.Neumorphic.offset,
                    y: -DesignTokens.Neumorphic.offset)
    }
}

extension View {
    /// A soft, minimal neumorphic card surface.
    func neumorphic(cornerRadius: CGFloat = DesignTokens.Radii.card,
                    fill: Color = DesignTokens.Colors.surface) -> some View {
        modifier(NeumorphicModifier(cornerRadius: cornerRadius, fill: fill))
    }
}

// MARK: - Dynamic / scalable text
extension View {
    /// Prevents clipping: allows text to shrink to fit before truncating.
    /// Use on titles, names and currency amounts that can run long.
    func scalable(_ minimumScale: CGFloat = 0.6, lineLimit: Int = 1) -> some View {
        self
            .lineLimit(lineLimit)
            .minimumScaleFactor(minimumScale)
    }
}
