//
//  TiltMotionModel.swift
//  Budget
//
//  Device-tilt source for the wallet cards. @Observable so only the leaf
//  views that actually read tiltX/tiltY re-evaluate on each motion tick —
//  the card stack itself stays out of the 60Hz update path.
//

import SwiftUI
import CoreMotion

@Observable
final class TiltMotionModel {
    var tiltX: CGFloat = 0
    var tiltY: CGFloat = 0

    /// Low-pass tilt (~0.25s time constant) for the holographic sheen shader
    /// uniforms — the sheen is static at rest and eases behind device motion.
    /// Stops updating (and re-rendering its readers) once converged.
    var sheenTiltX: CGFloat = 0
    var sheenTiltY: CGFloat = 0

    /// Inert shared instance for static renders (previews, Add Wallet's
    /// live preview card) — never started, so the card sits at rest.
    static let still = TiltMotionModel()

    @ObservationIgnored private let motionManager = CMMotionManager()

    func start() {
        guard motionManager.isDeviceMotionAvailable else { return }

        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }

            let x = CGFloat(max(-1, min(1, motion.attitude.roll / .pi * 2)))
            let y = CGFloat(max(-1, min(1, motion.attitude.pitch / .pi * 2)))

            // alpha = dt / τ with dt = 1/60s, τ = 0.25s
            let alpha: CGFloat = (1.0 / 60.0) / 0.25
            let nextX = abs(x - self.sheenTiltX) < 0.001 ? x : self.sheenTiltX + (x - self.sheenTiltX) * alpha
            let nextY = abs(y - self.sheenTiltY) < 0.001 ? y : self.sheenTiltY + (y - self.sheenTiltY) * alpha
            if nextX != self.sheenTiltX { self.sheenTiltX = nextX }
            if nextY != self.sheenTiltY { self.sheenTiltY = nextY }

            withAnimation(.interactiveSpring(response: 0.15, dampingFraction: 0.8)) {
                self.tiltX = x
                self.tiltY = y
            }
        }
    }

    func stop() {
        motionManager.stopDeviceMotionUpdates()
    }
}
