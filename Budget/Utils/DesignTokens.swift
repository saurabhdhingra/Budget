//
//  DesignTokens.swift
//  Budget
//
//  Semantic design tokens — Apple HIG spec (Health-app model, Liquid Glass
//  chrome). Tokens map to system semantic colours wherever one exists; the
//  only hard-coded hex left is for wallet card faces, receipt paper and the
//  glass chrome values the spec defines explicitly.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Design Tokens
enum DesignTokens {

    // MARK: Colors (system semantic — dynamic light/dark for free)
    enum Colors {

        // Plane (page background) — single flat system colour.
        // The gradient stops are kept as aliases so existing callers compile.
        static let planeTop = Color(.systemGroupedBackground)
        static let planeMid = Color(.systemGroupedBackground)
        static let planeBottom = Color(.systemGroupedBackground)
        static let planeFlat = Color(.systemGroupedBackground)

        // Ink (text)
        static let ink = Color(.label)
        static let ink2 = Color(.secondaryLabel)
        static let ink3 = Color(.tertiaryLabel)
        static let ink4 = Color(.quaternaryLabel)

        // Surfaces (opaque — content cards sit solid on the plane)
        static let surface = Color(.secondarySystemGroupedBackground)
        static let surface2 = Color(.tertiarySystemGroupedBackground)

        // Glass (chrome only — tab bar, sticky headers, chips, toast)
        static let glass = Color(light: .white.opacity(0.56), dark: Color(hex: "787880").opacity(0.30))
        static let glassStrong = Color(light: .white.opacity(0.74), dark: Color(hex: "787880").opacity(0.42))
        static let glassBorder = Color(light: .white.opacity(0.50), dark: .white.opacity(0.16))
        static let glassHighlight = Color(light: .white.opacity(0.65), dark: .white.opacity(0.22))
        static let glassPlane = Color(light: Color(hex: "F2F2F7").opacity(0.72), dark: .black.opacity(0.6))

        // Hairlines
        static let border = Color(.separator)
        static let divider = Color(.separator)
        static let grabber = Color(light: Color(hex: "C6C6C8"), dark: Color(hex: "48484A"))

        // Controls
        static let segTrack = Color(light: Color(hex: "767680").opacity(0.12), dark: Color(hex: "767680").opacity(0.24))
        static let segThumb = Color(light: .white, dark: Color(hex: "636366"))
        static let inert = Color(.systemGray5)
        static let trackOff = Color(light: Color(hex: "E9E9EB"), dark: Color(hex: "39393D"))

        // Semantics
        static let positive = Color(.systemGreen)
        static let positiveBackground = Color(light: Color(.systemGreen).opacity(0.12), dark: Color(.systemGreen).opacity(0.16))
        static let negative = Color(.systemRed)
        static let negativeBackground = Color(light: Color(.systemRed).opacity(0.12), dark: Color(.systemRed).opacity(0.16))

        // Accent — flat system blue. The cyan/glow aliases are kept so old
        // call sites compile; glow is clear (no glows on content).
        static let accent = Color(.systemBlue)
        static let accentCyan = Color(.systemBlue)
        static let accentGlow = Color.clear
        static let accentButtonShadow = Color.black.opacity(0.28)

        // Scanner — camera plane (always dark, both themes)
        static let camera1 = Color(hex: "3A3A3C")
        static let camera2 = Color(hex: "1C1C1E")
        static let camera3 = Color.black
        static let cameraVignette = Color.black.opacity(0.58)
        static let cameraAurora = Color.clear
        static let cameraAurora2 = Color.clear
        static let cameraInk = Color.white
        static let cameraInk2 = Color(hex: "EBEBF5").opacity(0.6)
        static let cameraBracket = Color.white.opacity(0.92)
        static let cameraChrome = Color(hex: "787880").opacity(0.32)
        static let cameraChromeBorder = Color.white.opacity(0.16)
        static let cameraTitle1 = Color.white.opacity(0.96)
        static let cameraTitle2 = Color(hex: "EBEBF5").opacity(0.6)

        // Scanner — result plane (plain grouped background, both themes)
        static let resultPlane1 = Color(.systemGroupedBackground)
        static let resultPlane2 = Color(.systemGroupedBackground)
        static let resultPlane3 = Color(.systemGroupedBackground)
        static let resultPlane4 = Color(.systemGroupedBackground)

        // Receipt paper (opaque white in both themes — exempt from tokens)
        static let paper = Color.white
        static let paperInk = Color.black
        static let receiptSecondary = Color(hex: "6C7488")
        static let receiptItemLabel = Color(hex: "414A60")

        // Card Colors (Add Wallet presets)
        static let cardIndigo = Color(hex: "4F46E5")
        static let cardSlate = Color(hex: "3A4049")
        static let cardEmerald = Color(hex: "0E7C5A")
        static let cardRose = Color(hex: "B3123C")
        static let cardNavy = Color(hex: "1E3A8A")
        static let cardAmber = Color(hex: "9A6B1F")
        static let cardFuchsia = Color(hex: "A21CAF")
        static let cardTeal = Color(hex: "0D6E6E")

        // Cash Leather (wallet card faces — exempt from tokens)
        static let cashLeatherBlack = Color(hex: "1C1C1E")
        static let cashLeatherBrown = Color(hex: "3A2A1A")
        static let leatherBase = Color(hex: "3A2613")
        static let leatherBaseAlt = Color(hex: "4A3018")
        static let leatherText = Color(hex: "ECD6B3")
        static let leatherTextLight = Color(hex: "F6E9D2")

        // Holographic Card Bases (exempt)
        static let sapphireStart = Color(hex: "403585")
        static let sapphireMid = Color(hex: "2A2363")
        static let sapphireEnd = Color(hex: "171243")

        static let platinumStart = Color(hex: "6A727F")
        static let platinumMid = Color(hex: "3A4049")
        static let platinumEnd = Color(hex: "202329")
    }

    // MARK: Gradients (kept as a compile-compatible surface; values are flat)
    enum Gradients {
        /// Flat accent — gradients are gone from content; this alias keeps
        /// old call sites compiling while rendering solid system blue.
        static let accent = LinearGradient(
            colors: [Colors.accent, Colors.accent],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        /// Flat page plane.
        static let plane = LinearGradient(
            colors: [Colors.planeFlat, Colors.planeFlat],
            startPoint: .top, endPoint: .bottom
        )

        /// Scanner result plane — plain grouped background per spec §9c.
        static let resultPlane = RadialGradient(
            colors: [Colors.resultPlane1, Colors.resultPlane1],
            center: .center, startRadius: 0, endRadius: 900
        )
    }

    // MARK: Category styling (flat system hues — no gradients, no glows)
    struct CategoryStyle {
        let gradientStart: Color
        let gradientEnd: Color
        let glow: Color
        let text: Color

        init(fill: Color, text: Color) {
            self.gradientStart = fill
            self.gradientEnd = fill
            self.glow = .clear
            self.text = text
        }

        /// Flat fill (kept as a gradient type for old call sites).
        var gradient: LinearGradient {
            LinearGradient(colors: [gradientStart, gradientEnd],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    static func categoryStyle(for category: TransactionCategory) -> CategoryStyle {
        switch category {
        case .rent:
            return CategoryStyle(
                fill: Color(light: Color(hex: "5856D6"), dark: Color(hex: "5E5CE6")),
                text: Color(light: Color(hex: "4B49C4"), dark: Color(hex: "7D7BFF")))
        case .groceries:
            return CategoryStyle(
                fill: Color(light: Color(hex: "FF9500"), dark: Color(hex: "FF9F0A")),
                text: Color(light: Color(hex: "B26A00"), dark: Color(hex: "FFB340")))
        case .electronics:
            return CategoryStyle(fill: Colors.accent, text: Colors.accent)
        case .leisure:
            return CategoryStyle(
                fill: Color(light: Color(hex: "AF52DE"), dark: Color(hex: "BF5AF2")),
                text: Color(light: Color(hex: "9038C4"), dark: Color(hex: "DA8FFF")))
        case .clothing:
            return CategoryStyle(fill: Color(.systemPink), text: Color(.systemPink))
        case .utilities:
            return CategoryStyle(fill: Color(.systemTeal), text: Color(.systemTeal))
        case .health:
            return CategoryStyle(fill: Color(.systemRed), text: Color(.systemRed))
        case .investment:
            return CategoryStyle(fill: Color(.systemGreen), text: Color(.systemGreen))
        case .miscellaneous, .others:
            return CategoryStyle(
                fill: Color(light: Color(hex: "8E8E93"), dark: Color(hex: "98989E")),
                text: Color(light: Color(hex: "6C6C70"), dark: Color(hex: "AEAEB2")))
        }
    }

    // MARK: Typography — SF Pro, tabular numerals for currency
    enum Typography {
        static let pageTitle: Font = .system(size: 34, weight: .bold)
        static let largeTitle: Font = .system(size: 30, weight: .bold)
        static let currencyLarge: Font = .system(size: 42, weight: .bold).monospacedDigit()
        static let currencyMedium: Font = .system(size: 26, weight: .bold).monospacedDigit()
        static let heading: Font = .system(size: 21, weight: .bold)
        static let subheading: Font = .system(size: 20, weight: .bold)
        static let cardTitle: Font = .system(size: 18, weight: .bold)
        static let cardName: Font = .system(size: 17, weight: .bold)
        static let body: Font = .system(size: 16, weight: .semibold)
        static let bodyBold: Font = .system(size: 16, weight: .bold)
        static let caption: Font = .system(size: 15, weight: .regular)
        static let small: Font = .system(size: 14, weight: .regular)
        static let label: Font = .system(size: 13, weight: .semibold)
        static let labelBold: Font = .system(size: 13, weight: .bold)
        static let tiny: Font = .system(size: 12, weight: .semibold)
        static let micro: Font = .system(size: 11, weight: .regular)
    }

    // MARK: Spacing
    enum Spacing {
        static let screenPadding: CGFloat = 22
        static let cardPadding: CGFloat = 18
        static let cardPaddingLarge: CGFloat = 20
        static let rowVerticalPadding: CGFloat = 15
        static let rowVerticalPaddingLarge: CGFloat = 17
        static let interCardGap: CGFloat = 12
        static let interCardGapLarge: CGFloat = 28
        /// Section headers: 28pt above, 10pt below, 4pt horizontal inset.
        static let sectionTop: CGFloat = 28
        static let sectionBottom: CGFloat = 10
        /// Divider insets: 18–20pt plain rows, 66pt for rows with icon tiles.
        static let dividerInset: CGFloat = 20
        static let dividerInsetIconRow: CGFloat = 66
    }

    // MARK: Radii
    enum Radii {
        static let card: CGFloat = 22
        static let cardSmall: CGFloat = 13
        static let sheet: CGFloat = 28
        static let tabBar: CGFloat = 33
        static let tabPill: CGFloat = 22
        static let chip: CGFloat = 999
        static let segment: CGFloat = 999
        static let button: CGFloat = 999
        static let pill: CGFloat = 999
    }

    // MARK: Shadows — content cards have NONE; shadows are chrome-only
    enum Shadows {
        /// Content cards: no shadow (kept so old call sites compile).
        static let card = Shadow(color: .clear, radius: 0, y: 0)
        /// Toast / receipt action bar / floating chrome.
        static let soft = Shadow(color: .black.opacity(0.14), radius: 7, y: 4)
        static let tabBar = Shadow(color: .black.opacity(0.28), radius: 15, y: 10)
        static let sheet = Shadow(color: .black.opacity(0.18), radius: 24, y: -12)
        static let accentButton = Shadow(color: .black.opacity(0.28), radius: 8, y: 6)
        /// Glows are gone from content.
        static let accentGlow = Shadow(color: .clear, radius: 0, y: 0)
    }

    struct Shadow {
        let color: Color
        let radius: CGFloat
        let y: CGFloat
        var x: CGFloat = 0
    }

    // MARK: Card Dimensions (wallet stack — unchanged)
    enum Card {
        static let aspectRatio: CGFloat = 1.586  // ~336/212
        static let width: CGFloat = 336
        static let height: CGFloat = 212

        // Stack transforms
        static let stackOffsetY: CGFloat = 26
        static let stackOffsetZ: CGFloat = 60
        static let stackScale: CGFloat = 0.045
        static let stackBrightness: CGFloat = 0.1

        // Tilt
        static let tiltXMultiplier: CGFloat = 4  // degrees
        static let tiltYMultiplier: CGFloat = 7  // degrees

        // Animation
        static let sendToBackDuration: CGFloat = 0.58
    }
}

// MARK: - Color Helpers
extension Color {
    /// Dynamic colour resolving per trait collection (light/dark).
    init(light: Color, dark: Color) {
        #if canImport(UIKit)
        self.init(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
        #else
        self = light
        #endif
    }

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Category Convenience
extension TransactionCategory {
    var style: DesignTokens.CategoryStyle { DesignTokens.categoryStyle(for: self) }

    /// Flat category colour.
    var color: Color { style.gradientStart }
}
