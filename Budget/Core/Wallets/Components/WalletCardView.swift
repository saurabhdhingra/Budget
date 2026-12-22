//
//  WalletCardView.swift
//  Budget
//
//  Liquid Glass design - Wallet card faces
//  Cash: leather texture with grain
//  Credit/Debit: holographic with rainbow sheen
//

import SwiftUI

// MARK: - Wallet Card View
struct WalletCardView: View {
    let wallet: WalletModel
    // Tilt is passed as the model, not raw values — the card body never
    // reads tiltX/tiltY itself, so motion ticks only re-evaluate the small
    // sheen/texture leaves that do.
    var tilt: TiltMotionModel = .still

    private let cardWidth: CGFloat = DesignTokens.Card.width
    private let cardHeight: CGFloat = DesignTokens.Card.height

    var body: some View {
        // Each face clips itself: cash uses the asymmetric fold shape
        // (5pt left / 16pt right), credit/debit are 15pt.
        Group {
            switch wallet.type {
            case .cash:
                CashWalletCard(wallet: wallet, tilt: tilt)
            case .debit, .credit:
                HolographicCard(wallet: wallet, tilt: tilt)
            }
        }
        .frame(width: cardWidth, height: cardHeight)
        .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 6)
    }
}

// MARK: - Cash Wallet Card (Folded Leather)
struct CashWalletCard: View {
    let wallet: WalletModel
    let tilt: TiltMotionModel

    /// Asymmetric corners: 5pt on the left (fold edge), 16pt on the right
    /// (open edge).
    private var foldShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            cornerRadii: .init(topLeading: 5, bottomLeading: 5, bottomTrailing: 16, topTrailing: 16),
            style: .continuous
        )
    }

    private var leatherColor: Color {
        // Use wallet color or default brown leather
        if wallet.color == .gray || wallet.color == Color(hex: "3A2A1A") {
            return DesignTokens.Colors.leatherBase
        }
        return wallet.color
    }

    var body: some View {
        ZStack {
            // Base leather color with texture
            foldShape
                .fill(leatherColor)
                .overlay {
                    // Leather grain overlay
                    LeatherTextureOverlay(tilt: tilt)
                }

            // Worn inner edge shadow (inset 0 0 46 rgba(20,10,2,.6))
            foldShape
                .strokeBorder(Color(hex: "140A02").opacity(0.6), lineWidth: 30)
                .blur(radius: 20)

            // Fold spine — 22pt crease band on the left
            HStack(spacing: 0) {
                ZStack(alignment: .leading) {
                    LinearGradient(
                        stops: [
                            .init(color: Color(hex: "140A02").opacity(0.5), location: 0),
                            .init(color: Color(hex: "FFE6BC").opacity(0.26), location: 0.16),
                            .init(color: Color(hex: "140A02").opacity(0.46), location: 0.40),
                            .init(color: Color(hex: "140A02").opacity(0.16), location: 0.72),
                            .init(color: .clear, location: 1),
                        ],
                        startPoint: .leading, endPoint: .trailing
                    )

                    // Highlight line 4pt in from the fold edge
                    Rectangle()
                        .fill(Color(hex: "FFE6BC").opacity(0.22))
                        .frame(width: 1.5)
                        .offset(x: 4)
                }
                .frame(width: 22)

                Spacer(minLength: 0)
            }

            // Content
            VStack(alignment: .leading, spacing: 0) {
                // Top section - CASH label
                HStack {
                    Text("CASH")
                        .font(.system(size: 13, weight: .semibold))
                        .tracking(4)
                        .foregroundStyle(DesignTokens.Colors.leatherText)
                        .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 1)
                    Spacer()
                }

                Spacer()

                // Bottom section - Balance
                VStack(alignment: .leading, spacing: 4) {
                    Text(wallet.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(DesignTokens.Colors.leatherText.opacity(0.8))

                    Text("₹\(wallet.balance, specifier: "%.0f")")
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundStyle(DesignTokens.Colors.leatherTextLight)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                }
            }
            .padding(20)
            .padding(.leading, 14) // clear the fold spine

            // Embossed monogram (initials)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text(getInitials(from: wallet.name))
                        .font(.system(size: 46, weight: .black, design: .serif))
                        .foregroundStyle(Color(hex: "140B02").opacity(0.32))
                        .shadow(color: .white.opacity(0.1), radius: 0, x: 1, y: 1)
                        .shadow(color: .black.opacity(0.4), radius: 0, x: -1, y: -1)
                        .padding(.trailing, 20)
                        .padding(.bottom, 15)
                }
            }

            // Stitching on top/right/bottom only — runs off the left edge,
            // continuing over the fold onto the back. No stitch on the spine.
            ThreeEdgeStitch()
                .stroke(
                    Color(hex: "E4C496").opacity(0.32),
                    style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])
                )
        }
        .clipShape(foldShape)
    }

    private func getInitials(from name: String) -> String {
        let components = name.split(separator: " ")
        let initials = components.prefix(2).compactMap { $0.first }.map { String($0).uppercased() }
        return initials.joined()
    }
}

// MARK: - Three-Edge Stitch
// Open path along top, right and bottom edges (inset 12pt, 9pt corner
// radius on the right); both ends extend past the left edge so the stitch
// visually runs over the fold.
private struct ThreeEdgeStitch: Shape {
    func path(in rect: CGRect) -> Path {
        let inset: CGFloat = 12
        let radius: CGFloat = 9

        var path = Path()
        path.move(to: CGPoint(x: rect.minX - 6, y: rect.minY + inset))
        path.addLine(to: CGPoint(x: rect.maxX - inset - radius, y: rect.minY + inset))
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX - inset, y: rect.minY + inset),
            tangent2End: CGPoint(x: rect.maxX - inset, y: rect.minY + inset + radius),
            radius: radius
        )
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY - inset - radius))
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX - inset, y: rect.maxY - inset),
            tangent2End: CGPoint(x: rect.maxX - inset - radius, y: rect.maxY - inset),
            radius: radius
        )
        path.addLine(to: CGPoint(x: rect.minX - 6, y: rect.maxY - inset))
        return path
    }
}

// MARK: - Leather Texture Overlay
struct LeatherTextureOverlay: View {
    let tilt: TiltMotionModel

    var body: some View {
        // Grain and sheen are separate leaves: the grain never changes, the
        // sheen is the only part that re-evaluates on motion ticks.
        LeatherGrainCanvas()
        LeatherSheenGradient(tilt: tilt)
    }
}

// MARK: - Leather Grain Canvas
private struct LeatherGrainCanvas: View {
    private struct Speck {
        let x: CGFloat
        let y: CGFloat
        let opacity: Double
        let size: CGFloat
    }

    // Fixed-seed positions, generated once — re-randomizing inside the draw
    // closure made the texture shimmer on every redraw and wasted CPU.
    private static let specks: [Speck] = {
        var rng = SplitMix64(seed: 0x1EA7_5EED)
        return (0..<200).map { _ in
            Speck(
                x: CGFloat(Double.random(in: 0...1, using: &rng)),
                y: CGFloat(Double.random(in: 0...1, using: &rng)),
                opacity: Double.random(in: 0.02...0.08, using: &rng),
                size: CGFloat(Double.random(in: 1...3, using: &rng))
            )
        }
    }()

    var body: some View {
        Canvas { context, size in
            for speck in Self.specks {
                context.fill(
                    Path(ellipseIn: CGRect(
                        x: speck.x * size.width,
                        y: speck.y * size.height,
                        width: speck.size,
                        height: speck.size
                    )),
                    with: .color(.black.opacity(speck.opacity))
                )
            }
        }
        .blendMode(.multiply)
    }
}

// Deterministic RNG so the grain layout is identical across draws and launches.
private struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

// MARK: - Leather Sheen (tilt leaf)
// Warm light-following radial sheen (rgba(255,226,180,.34)) — its centre
// tracks device tilt.
private struct LeatherSheenGradient: View {
    let tilt: TiltMotionModel

    var body: some View {
        let tiltX = tilt.tiltX
        let tiltY = tilt.tiltY

        RadialGradient(
            colors: [Color(hex: "FFE2B4").opacity(0.34), .clear],
            center: UnitPoint(x: 0.32 - tiltX * 0.25, y: 0.28 - tiltY * 0.25),
            startRadius: 0,
            endRadius: 280
        )
        .blendMode(.overlay)
    }
}

// MARK: - Holographic Card (Credit/Debit)
struct HolographicCard: View {
    let wallet: WalletModel
    let tilt: TiltMotionModel

    private var baseGradient: LinearGradient {
        let baseColor = wallet.color == .gray ? Color(hex: "3A4049") : wallet.color
        return LinearGradient(
            colors: [
                baseColor.lighten(by: 0.28),
                baseColor,
                baseColor.darken(by: 0.42)
            ],
            startPoint: UnitPoint(x: 0, y: 0),
            endPoint: UnitPoint(x: 0.5, y: 1)
        )
    }

    var body: some View {
        ZStack {
            MetalSheenFace(gradient: baseGradient, tilt: tilt)

            // Card content
            VStack(alignment: .leading, spacing: 0) {
                // Top row - Bank name and network logo
                HStack {
                    if let bank = wallet.bank, !bank.isEmpty {
                        Text(bank.uppercased())
                            .font(.system(size: 11, weight: .bold))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Spacer()
                    NetworkLogo(company: wallet.company)
                }

                Spacer()

                // Card number
                Text(formatCardNumber(wallet.cardNo))
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.95))
                    .padding(.bottom, 12)

                // Bottom row - Chip, holder name, expiry
                HStack(alignment: .bottom) {
                    // Chip
                    CardChip()
                        .padding(.trailing, 12)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("CARD HOLDER")
                            .font(.system(size: 8, weight: .medium))
                            .foregroundStyle(.white.opacity(0.5))
                        Text(wallet.name.uppercased())
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    }

                    Spacer()

                    if let expiry = wallet.expDate {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("VALID THRU")
                                .font(.system(size: 8, weight: .medium))
                                .foregroundStyle(.white.opacity(0.5))
                            Text(expiry)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                        }
                    }
                }
            }
            .padding(20)

            // Inner highlight
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.3), .clear, .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
    }

    private func formatCardNumber(_ cardNo: String?) -> String {
        guard let number = cardNo, !number.isEmpty else {
            return "•••• •••• •••• ••••"
        }
        // Show first 4 and last 4, mask middle
        let cleaned = number.replacingOccurrences(of: " ", with: "")
        if cleaned.count >= 16 {
            let first = String(cleaned.prefix(4))
            let last = String(cleaned.suffix(4))
            return "\(first) •••• •••• \(last)"
        }
        return number
    }
}

// MARK: - Metal Sheen Face (shader leaf)
// Base gradient with the holographic sheen composited by the Metal fragment
// shader. No idle animation: the sheen is static at rest — the only uniforms
// are the low-pass tilt values, so this leaf re-renders only while the
// device is actually moving.
private struct MetalSheenFace: View {
    let gradient: LinearGradient
    let tilt: TiltMotionModel

    var body: some View {
        let tiltX = tilt.sheenTiltX
        let tiltY = tilt.sheenTiltY

        RoundedRectangle(cornerRadius: 15, style: .continuous)
            .fill(gradient)
            .visualEffect { [tiltX, tiltY] content, proxy in
                content.colorEffect(ShaderLibrary.holographicSheen(
                    .float2(proxy.size),
                    .float(tiltX),
                    .float(tiltY)
                ))
            }
    }
}

// MARK: - Card Chip
struct CardChip: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color(hex: "D4AF37"),
                        Color(hex: "F5E6C8"),
                        Color(hex: "D4AF37"),
                        Color(hex: "AA8C2C")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 36, height: 28)
            .overlay {
                // Chip lines
                VStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { _ in
                        Rectangle()
                            .fill(Color(hex: "AA8C2C").opacity(0.5))
                            .frame(height: 1)
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 6)
            }
    }
}

// MARK: - Network Logo (official marks — on-card treatment per spec)
struct NetworkLogo: View {
    let company: CardCompany?

    var body: some View {
        switch company {
        case .visa:
            // White template with a soft shadow so it reads on any card colour
            Image("provider-visa")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(height: 18)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.25), radius: 2, y: 1)

        case .mastercard:
            Image("provider-mastercard")
                .resizable()
                .scaledToFit()
                .frame(height: 28)

        case .amex:
            Image("provider-amex")
                .resizable()
                .scaledToFit()
                .frame(height: 34)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))

        case .rupay:
            // Dark wordmark fails on dark cards — sits on a white plate
            Image("provider-rupay")
                .resizable()
                .scaledToFit()
                .frame(height: 13)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))

        case .none:
            EmptyView()
        }
    }
}

// MARK: - Color Extensions for Gradient
extension Color {
    func lighten(by amount: CGFloat) -> Color {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return Color(hue: Double(h), saturation: Double(max(0, s - amount * 0.3)), brightness: Double(min(1, b + amount)))
    }

    func darken(by amount: CGFloat) -> Color {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return Color(hue: Double(h), saturation: Double(min(1, s + amount * 0.2)), brightness: Double(max(0, b - amount)))
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        WalletCardView(
            wallet: WalletModel(
                id: "1",
                name: "My Cash",
                balance: 15000,
                type: .cash
            )
        )

        WalletCardView(
            wallet: WalletModel(
                id: "2",
                name: "Saurabh Dhingra",
                balance: 50000,
                type: .credit,
                cardNo: "4532123456789012",
                expDate: "12/28",
                bank: "HDFC",
                company: .visa,
                color: Color(hex: "403585")
            )
        )
    }
    .padding()
    .background(PlaneBackground())
}
