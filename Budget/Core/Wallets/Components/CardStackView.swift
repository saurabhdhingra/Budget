//
//  CardStackView.swift
//  Budget
//
//  Liquid Glass design - 3D Card Stack with drag-to-cycle animation
//

import SwiftUI

// MARK: - Card Stack View
struct CardStackView: View {
    let wallets: [WalletModel]
    @Binding var frontCardIndex: Int
    let onCardTap: (WalletModel) -> Void

    // Motion state for device tilt — owned here, but only read by leaf
    // views (TiltRotation3D, the card sheen/texture overlays) so motion
    // ticks never re-evaluate the stack body itself
    @State private var tilt = TiltMotionModel()

    // Animation state - managed by the stack, rotation drives the order
    @State private var rotation: Int = 0

    var body: some View {
        VStack(spacing: 24) {
            // Card Stack using Group(subviews:) pattern from original
            TiltRotation3D(tilt: tilt) {
                GeometryReader { geometry in
                    let size = geometry.size

                    ZStack {
                        ForEach(Array(orderedWallets.enumerated().reversed()), id: \.element.id) { index, wallet in
                            CardInStack(
                                wallet: wallet,
                                index: index,
                                count: wallets.count,
                                tilt: tilt,
                                rotation: $rotation,
                                onCycled: {
                                    // Update frontCardIndex when card cycles
                                    frontCardIndex = (frontCardIndex + 1) % wallets.count
                                    if let newFront = orderedWallets.first {
                                        onCardTap(newFront)
                                    }
                                }
                            )
                            .zIndex(Double(wallets.count - index))
                        }
                    }
                    .frame(width: size.width, height: size.height)
                }
                .frame(height: DesignTokens.Card.height + 60)
            }

            // Caption and Position Dots
            if let frontCard = orderedWallets.first {
                VStack(spacing: 12) {
                    VStack(spacing: 4) {
                        Text(frontCard.name)
                            .font(DesignTokens.Typography.cardName)
                            .foregroundStyle(DesignTokens.Colors.ink)

                        Text(captionText(for: frontCard))
                            .font(DesignTokens.Typography.small)
                            .foregroundStyle(DesignTokens.Colors.ink2)
                    }

                    PositionDotsView(
                        totalCount: wallets.count,
                        currentIndex: frontCardIndex,
                        cardColor: frontCard.color == .gray ? DesignTokens.Colors.accent : frontCard.color
                    )
                }
            }
        }
        .onAppear {
            tilt.start()
        }
        .onDisappear {
            tilt.stop()
        }
        .onChange(of: frontCardIndex) { oldValue, newValue in
            // Sync rotation with frontCardIndex if changed externally
            rotation = newValue
        }
    }

    // MARK: - Computed Properties

    private var orderedWallets: [WalletModel] {
        guard !wallets.isEmpty else { return [] }
        let count = wallets.count
        var result: [WalletModel] = []
        let effectiveRotation = rotation % count
        for i in 0..<count {
            let index = (effectiveRotation + i) % count
            result.append(wallets[index])
        }
        return result
    }

    private func captionText(for wallet: WalletModel) -> String {
        switch wallet.type {
        case .cash, .debit:
            return "Balance ₹\(Int(wallet.balance).formatted())"
        case .credit:
            return "Outstanding ₹\(Int(wallet.balance).formatted())"
        }
    }

}

// MARK: - Tilt Rotation Wrapper
// Leaf that owns the 60Hz tilt dependency: only this body re-evaluates on
// motion ticks, re-applying cheap transforms to otherwise unchanged content.
private struct TiltRotation3D<Content: View>: View {
    let tilt: TiltMotionModel
    @ViewBuilder let content: Content

    var body: some View {
        content
            .rotation3DEffect(
                .degrees(Double(tilt.tiltY) * DesignTokens.Card.tiltXMultiplier),
                axis: (x: 1, y: 0, z: 0),
                perspective: 1 / 1300
            )
            .rotation3DEffect(
                .degrees(Double(tilt.tiltX) * DesignTokens.Card.tiltYMultiplier),
                axis: (x: 0, y: 1, z: 0),
                perspective: 1 / 1300
            )
    }
}

// MARK: - Card In Stack (with drag gesture like original LoopingStack)
struct CardInStack: View {
    let wallet: WalletModel
    let index: Int
    let count: Int
    let tilt: TiltMotionModel
    @Binding var rotation: Int
    let onCycled: () -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var cardSize: CGSize = .zero

    // Stack visual parameters
    private let stackOffsetY: CGFloat = 20
    private let scaleStep: CGFloat = 0.07
    private let brightnessStep: Double = 0.08

    var body: some View {
        let extraOffset = CGFloat(index) * stackOffsetY
        let scale = 1 - CGFloat(index) * scaleStep
        let brightness = -Double(index) * brightnessStep

        // 3D rotation based on drag (like original)
        let dragRotationDegree: CGFloat = -35
        let dragRotation = cardSize.width > 0
            ? max(min(-dragOffset / cardSize.width, 1), 0) * dragRotationDegree
            : 0

        WalletCardView(
            wallet: wallet,
            tilt: tilt
        )
        .background(
            GeometryReader { geo in
                Color.clear.onAppear { cardSize = geo.size }
            }
        )
        .offset(y: extraOffset)
        .offset(x: dragOffset)
        .scaleEffect(scale, anchor: .center)
        .brightness(brightness)
        .rotation3DEffect(
            .degrees(dragRotation),
            axis: (0, 1, 0),
            anchor: .center,
            perspective: 0.5
        )
        .animation(.smooth(duration: 0.25, extraBounce: 0), value: index)
        .allowsHitTesting(index == 0)
        .gesture(
            DragGesture()
                .onChanged { value in
                    // Only allow dragging left (negative x)
                    let xOffset = -max(-value.translation.width, 0)
                    dragOffset = xOffset
                }
                .onEnded { value in
                    let xVelocity = max(-value.velocity.width / 5, 0)

                    // If dragged far enough, cycle to next card
                    if cardSize.width > 0 && (-dragOffset + xVelocity) > (cardSize.width * 0.5) {
                        pushToBack()
                    } else {
                        // Snap back
                        withAnimation(.smooth(duration: 0.3, extraBounce: 0)) {
                            dragOffset = 0
                        }
                    }
                },
            including: index == 0 ? .all : .none
        )
    }

    private func pushToBack() {
        // Animate card off to the left
        withAnimation(.smooth(duration: 0.25, extraBounce: 0).logicallyComplete(after: 0.15),
                      completionCriteria: .logicallyComplete) {
            dragOffset = -cardSize.width
        } completion: {
            // Rotate the stack
            rotation += 1
            onCycled()

            // Reset offset for when this card comes back to front
            withAnimation(.smooth(duration: 0.25, extraBounce: 0)) {
                dragOffset = 0
            }
        }
    }
}

// MARK: - Position Dots View
struct PositionDotsView: View {
    let totalCount: Int
    let currentIndex: Int
    let cardColor: Color

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalCount, id: \.self) { index in
                if index == currentIndex {
                    // Active dot - elongated pill
                    Capsule()
                        .fill(cardColor)
                        .frame(width: 22, height: 7)
                } else {
                    // Inactive dot
                    Circle()
                        .fill(cardColor.opacity(0.35))
                        .frame(width: 7, height: 7)
                }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentIndex)
    }
}

// MARK: - Preview
#Preview {
    let sampleWallets = [
        WalletModel(
            id: "1",
            name: "Cash Wallet",
            balance: 15000,
            type: .cash,
            color: Color(hex: "3A2613")
        ),
        WalletModel(
            id: "2",
            name: "Saurabh Dhingra",
            balance: 8500,
            type: .credit,
            cardNo: "4532123456789012",
            expDate: "12/28",
            bank: "HDFC Sapphire",
            company: .visa,
            color: Color(hex: "403585")
        ),
        WalletModel(
            id: "3",
            name: "Saurabh Dhingra",
            balance: 45000,
            type: .debit,
            cardNo: "5234567890123456",
            expDate: "06/27",
            bank: "ICICI Platinum",
            company: .mastercard,
            color: Color(hex: "3A4049")
        )
    ]

    CardStackView(
        wallets: sampleWallets,
        frontCardIndex: .constant(0),
        onCardTap: { _ in }
    )
    .padding()
    .background(PlaneBackground())
}
