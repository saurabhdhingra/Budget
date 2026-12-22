//
//  ReceiptScannerView.swift
//  Budget
//
//  Receipt Scanner (fullScreenCover): camera → reading → result.
//

import PhotosUI
import SwiftUI

struct ReceiptScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var coordinator = ScannerCoordinator.shared
    @StateObject private var camera = ReceiptCameraController()

    enum ScanState { case camera, reading, result }

    @State private var scanState: ScanState = .camera
    @State private var parsedReceipt: ParsedReceipt?
    @State private var photoPickerItem: PhotosPickerItem?
    @State private var errorMessage: String?
    @State private var isCommitting = false

    private let frameSize = CGSize(width: 252, height: 340)

    var body: some View {
        ZStack {
            switch scanState {
            case .camera:
                cameraState
                    .transition(.opacity)
            case .reading:
                readingState
                    .transition(.opacity)
            case .result:
                resultState
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: scanState)
        .task {
            await camera.start()
        }
        .onDisappear {
            camera.stop()
        }
        .onChange(of: photoPickerItem) { _, item in
            guard let item else { return }
            Task { await importPhoto(item) }
        }
        .alert("Scan Failed", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { scanState = .camera }
        } message: {
            Text(errorMessage ?? "")
        }
        .statusBarHidden()
    }

    // MARK: - 8a. Camera / Viewfinder
    private var cameraState: some View {
        ZStack {
            // Radial camera plane
            RadialGradient(
                stops: [
                    .init(color: DesignTokens.Colors.camera1, location: 0),
                    .init(color: DesignTokens.Colors.camera2, location: 0.6),
                    .init(color: DesignTokens.Colors.camera3, location: 1),
                ],
                center: UnitPoint(x: 0.26, y: 0.14),
                startRadius: 0, endRadius: 720
            )
            .ignoresSafeArea()

            // Drifting aurora layer
            auroraLayer
                .ignoresSafeArea()

            // Vignette
            RadialGradient(
                stops: [
                    .init(color: .clear, location: 0.4),
                    .init(color: DesignTokens.Colors.cameraVignette, location: 1),
                ],
                center: .center, startRadius: 0, endRadius: 500
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer()

                // Detected-document frame with live feed + brackets + laser
                documentFrame

                // Headline
                VStack(spacing: 10) {
                    Text("Scan & Add\nYour Receipt!")
                        .font(.system(size: 36, weight: .heavy))
                        .kerning(-1.2)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [DesignTokens.Colors.cameraTitle1, DesignTokens.Colors.cameraTitle2],
                                startPoint: .top, endPoint: .bottom))

                    Text("Hold steady — edges snap automatically")
                        .font(.system(size: 13))
                        .foregroundStyle(DesignTokens.Colors.cameraInk2)
                }
                .padding(.top, 28)

                Spacer()

                // Controls row
                controlsRow
                    .padding(.bottom, 30)
            }
            .padding(.horizontal, DesignTokens.Spacing.screenPadding)
        }
    }

    private var auroraLayer: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let phase = sin(t * .pi * 2 / 15) // 15s ease-in-out loop
            AngularGradient(
                colors: [
                    DesignTokens.Colors.cameraAurora,
                    DesignTokens.Colors.cameraAurora2,
                    .clear,
                    DesignTokens.Colors.cameraAurora,
                ],
                center: UnitPoint(x: 0.68, y: 0.78),
                angle: .degrees(210)
            )
            .scaleEffect(1 + 0.18 * (phase + 1) / 2)
            .offset(x: 20 * phase, y: 16 * phase)
            .blur(radius: 28)
        }
        .allowsHitTesting(false)
    }

    private var documentFrame: some View {
        ZStack {
            // Live camera feed (clipped to the frame)
            Group {
                if camera.isRunning {
                    CameraPreviewView(session: camera.session)
                } else {
                    // No camera (simulator / denied): quiet placeholder inside the brackets
                    ZStack {
                        DesignTokens.Colors.planeFlat
                        VStack(spacing: 10) {
                            Image(systemName: "doc.text.viewfinder")
                                .font(.system(size: 40, weight: .light))
                                .foregroundStyle(DesignTokens.Colors.cameraInk2)
                            Text(camera.isAuthorized ? "Camera unavailable" : "Allow camera access\nor import from Photos")
                                .font(.system(size: 12, weight: .semibold))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(DesignTokens.Colors.cameraInk2)
                        }
                    }
                }
            }
            .frame(width: frameSize.width, height: frameSize.height)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            // Laser scan line (2.6s ease-in-out sweep, fades at the ends)
            laserLine

            // Corner brackets
            CornerBrackets(armLength: 46, lineWidth: 3, cornerRadius: 14)
                .stroke(DesignTokens.Colors.cameraBracket,
                        style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: frameSize.width, height: frameSize.height)
        }
        .frame(width: frameSize.width, height: frameSize.height)
    }

    private var laserLine: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { context in
            let period = 2.6
            let raw = context.date.timeIntervalSinceReferenceDate
                .truncatingRemainder(dividingBy: period) / period
            // ease-in-out
            let t = raw * raw * (3 - 2 * raw)
            let y = (frameSize.height * 0.92) * t + frameSize.height * 0.04
            let opacity: Double = raw < 0.12 ? raw / 0.12 : (raw > 0.88 ? (1 - raw) / 0.12 : 1)

            LinearGradient(
                colors: [.clear,
                         DesignTokens.Colors.accent,
                         Color(hex: "7FE7FF"),
                         DesignTokens.Colors.accent,
                         .clear],
                startPoint: .leading, endPoint: .trailing
            )
            .frame(width: frameSize.width - 16, height: 2)
            .shadow(color: Color(hex: "4396FF").opacity(0.55), radius: 12, y: 0)
            .opacity(opacity)
            .offset(y: y - frameSize.height / 2)
        }
        .allowsHitTesting(false)
    }

    private var controlsRow: some View {
        HStack {
            // Back / dismiss
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.cameraInk)
                    .frame(width: 52, height: 52)
                    .background {
                        Circle().fill(.ultraThinMaterial)
                        Circle().fill(DesignTokens.Colors.cameraChrome)
                    }
                    .overlay { Circle().strokeBorder(DesignTokens.Colors.cameraChromeBorder, lineWidth: 1) }
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            // Capture + import capsule
            HStack(spacing: 6) {
                Button {
                    Task { await captureAndRead() }
                } label: {
                    Image(systemName: "viewfinder")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 52)
                        .background(
                            DesignTokens.Gradients.accent,
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: DesignTokens.Shadows.accentGlow.color, radius: 11)
                }
                .buttonStyle(.plain)
                .disabled(!camera.isRunning)
                .opacity(camera.isRunning ? 1 : 0.45)

                PhotosPicker(selection: $photoPickerItem, matching: .images) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(DesignTokens.Colors.cameraInk)
                        .frame(width: 56, height: 52)
                }
            }
            .padding(5)
            .background {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(DesignTokens.Colors.cameraChrome)
            }
            .overlay { Capsule().strokeBorder(DesignTokens.Colors.cameraChromeBorder, lineWidth: 1) }
            .clipShape(Capsule())

            Spacer()

            // Symmetry spacer
            Color.clear.frame(width: 52, height: 52)
        }
    }

    // MARK: - 8b. Reading
    private var readingState: some View {
        ZStack {
            PlaneBackground()

            VStack(spacing: 24) {
                ZStack {
                    // Spinning conic ring
                    TimelineView(.animation) { context in
                        let angle = context.date.timeIntervalSinceReferenceDate
                            .truncatingRemainder(dividingBy: 1.1) / 1.1 * 360
                        Circle()
                            .fill(
                                AngularGradient(
                                    colors: [.clear, DesignTokens.Colors.accentCyan, DesignTokens.Colors.accent, .clear],
                                    center: .center)
                            )
                            .frame(width: 112, height: 112)
                            .rotationEffect(.degrees(angle))
                    }

                    // Inner disc with breathing receipt glyph
                    Circle()
                        .fill(DesignTokens.Colors.planeFlat)
                        .frame(width: 112 - 14, height: 112 - 14)

                    TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                        let t = context.date.timeIntervalSinceReferenceDate
                        let breathe = 1 + 0.06 * (sin(t * .pi * 2 / 1.6) + 1) / 2
                        Image(systemName: "doc.plaintext")
                            .font(.system(size: 34, weight: .medium))
                            .foregroundStyle(TransactionCategory.electronics.style.text)
                            .scaleEffect(breathe)
                    }
                }

                VStack(spacing: 6) {
                    Text("Reading receipt…")
                        .font(.system(size: 22, weight: .heavy))
                        .foregroundStyle(DesignTokens.Colors.ink)
                    Text("Merchant, items and total")
                        .font(.system(size: 14))
                        .foregroundStyle(DesignTokens.Colors.ink2)
                }
            }
        }
    }

    // MARK: - 8c. Result — receipt paper
    private var resultState: some View {
        ZStack {
            // Bright azure plane — intentionally identical in both themes
            DesignTokens.Gradients.resultPlane
                .ignoresSafeArea()

            // Watermark
            VStack {
                Text("Receipt")
                    .font(.system(size: 76, weight: .heavy))
                    .foregroundStyle(.white.opacity(0.16))
                    .padding(.top, 40)
                Spacer()
            }

            if let receipt = parsedReceipt {
                ScrollView(showsIndicators: false) {
                    receiptPaper(receipt)
                        .padding(.horizontal, 34)
                        .padding(.top, 90)
                        .padding(.bottom, 140)
                }
            }

            // Floating action bar
            VStack {
                Spacer()
                actionBar
                    .padding(.horizontal, 20)
                    .padding(.bottom, 26)
            }
        }
    }

    private func receiptPaper(_ receipt: ParsedReceipt) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Merchant + category
            VStack(alignment: .leading, spacing: 4) {
                Text(receipt.merchant)
                    .font(.system(size: 34, weight: .heavy))
                    .foregroundStyle(DesignTokens.Colors.paperInk)
                Text(receipt.category.name)
                    .font(.system(size: 15))
                    .foregroundStyle(DesignTokens.Colors.receiptSecondary)
            }

            // Date / Payment method pair
            HStack {
                receiptMeta(label: "Date", value: receipt.date.formatted(date: .abbreviated, time: .omitted))
                Spacer()
                receiptMeta(label: "Payment Method", value: receipt.paymentMethod, alignment: .trailing)
            }

            receiptDivider

            // Line items
            if receipt.lineItems.isEmpty {
                Text("No line items detected")
                    .font(.system(size: 14))
                    .foregroundStyle(DesignTokens.Colors.receiptSecondary)
            } else {
                VStack(spacing: 10) {
                    ForEach(receipt.lineItems) { item in
                        HStack {
                            Text(item.label)
                                .font(.system(size: 15))
                                .foregroundStyle(DesignTokens.Colors.receiptItemLabel)
                                .lineLimit(1)
                            Spacer()
                            Text(currency(item.amount))
                                .font(.system(size: 15, weight: .semibold))
                                .monospacedDigit()
                                .foregroundStyle(DesignTokens.Colors.paperInk)
                        }
                    }
                }
            }

            receiptDivider

            // Subtotal / Tax
            VStack(spacing: 8) {
                if let subtotal = receipt.subtotal {
                    HStack {
                        Text("Subtotal").font(.system(size: 15))
                            .foregroundStyle(DesignTokens.Colors.receiptItemLabel)
                        Spacer()
                        Text(currency(subtotal)).font(.system(size: 15, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(DesignTokens.Colors.paperInk)
                    }
                }
                if let tax = receipt.tax {
                    HStack {
                        Text("Tax").font(.system(size: 15))
                            .foregroundStyle(DesignTokens.Colors.receiptItemLabel)
                        Spacer()
                        Text(currency(tax)).font(.system(size: 15, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(DesignTokens.Colors.paperInk)
                    }
                }
            }

            receiptDivider

            // Total
            HStack(alignment: .firstTextBaseline) {
                Text("Total")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(DesignTokens.Colors.paperInk)
                Spacer()
                Text(currency(receipt.total))
                    .font(.system(size: 30, weight: .heavy))
                    .monospacedDigit()
                    .foregroundStyle(DesignTokens.Colors.paperInk)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 34)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            TornEdgeShape(toothPitch: 24, toothHeight: 12)
                .fill(DesignTokens.Colors.paper)
                .shadow(color: Color(hex: "0C1A46").opacity(0.55), radius: 30, y: 18)
        }
    }

    private var receiptDivider: some View {
        Rectangle()
            .fill(DesignTokens.Colors.paperInk.opacity(0.10))
            .frame(height: 1)
    }

    private func receiptMeta(label: String, value: String, alignment: HorizontalAlignment = .leading) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(label.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.6)
                .foregroundStyle(DesignTokens.Colors.receiptSecondary)
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(DesignTokens.Colors.paperInk)
        }
    }

    private var actionBar: some View {
        HStack(spacing: 18) {
            // Back → camera
            Button {
                scanState = .camera
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.paperInk)
                    .frame(width: 48, height: 48)
                    .background(Circle().fill(.white.opacity(0.65)))
            }
            .buttonStyle(.plain)

            Spacer()

            // Edit → dismiss + Add Expense pre-filled
            Button {
                coordinator.pendingPrefill = parsedReceipt
                dismiss()
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "pencil")
                        .font(.system(size: 15, weight: .semibold))
                    Text("Edit")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundStyle(DesignTokens.Colors.paperInk)
            }
            .buttonStyle(.plain)

            Spacer()

            // Confirm → commit the transaction
            Button {
                Task { await confirmReceipt() }
            } label: {
                Group {
                    if isCommitting {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "checkmark")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(width: 52, height: 52)
                .background(Circle().fill(Color(hex: "0A1024")))
            }
            .buttonStyle(.plain)
            .disabled(isCommitting)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background {
            Capsule().fill(.ultraThinMaterial)
            Capsule().fill(.white.opacity(0.9))
        }
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.25), radius: 18, y: 10)
    }

    // MARK: - Flow
    private func captureAndRead() async {
        do {
            let image = try await camera.capturePhoto()
            await read(image: image)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func importPhoto(_ item: PhotosPickerItem) async {
        defer { photoPickerItem = nil }
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else {
            errorMessage = "Could not load that photo."
            return
        }
        await read(image: image)
    }

    private func read(image: UIImage) async {
        scanState = .reading
        camera.stop()

        // Real OCR, with the reading UI shown for at least ~1.3s
        async let minimumDelay: Void = (try? await Task.sleep(for: .seconds(1.3))) ?? ()
        do {
            let receipt = try await ReceiptParser.parse(image: image)
            _ = await minimumDelay
            parsedReceipt = receipt
            scanState = .result
        } catch {
            _ = await minimumDelay
            errorMessage = error.localizedDescription
            Task { await camera.start() }
        }
    }

    private func confirmReceipt() async {
        guard let receipt = parsedReceipt else { return }
        isCommitting = true
        defer { isCommitting = false }

        do {
            let wallets = try await WalletService.shared.fetchWallets()
            // Prefer a wallet matching the detected payment method, else the first
            let wallet = wallets.first(where: {
                $0.name.localizedCaseInsensitiveContains(receipt.paymentMethod)
                || (receipt.paymentMethod == "Cash" && $0.type == .cash)
            }) ?? wallets.first

            guard let wallet else {
                errorMessage = "Add a wallet first to save this transaction."
                return
            }

            _ = try await ExpenseService().createExpense(request: ExpenseRequest(
                amount: receipt.total,
                description: receipt.merchant,
                category: receipt.category.rawValue,
                walletId: wallet.id,
                date: receipt.date
            ))

            coordinator.showToast("\(receipt.merchant) \(currency(receipt.total)) added")
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func currency(_ value: Double) -> String {
        "₹" + Int(value.rounded()).formatted()
    }
}

// MARK: - Corner Brackets Shape
struct CornerBrackets: Shape {
    var armLength: CGFloat = 46
    var lineWidth: CGFloat = 3
    var cornerRadius: CGFloat = 14

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r = cornerRadius
        let a = armLength

        // Top-left
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + a))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        path.addArc(center: CGPoint(x: rect.minX + r, y: rect.minY + r), radius: r,
                    startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX + a, y: rect.minY))

        // Top-right
        path.move(to: CGPoint(x: rect.maxX - a, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        path.addArc(center: CGPoint(x: rect.maxX - r, y: rect.minY + r), radius: r,
                    startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + a))

        // Bottom-right
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - a))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        path.addArc(center: CGPoint(x: rect.maxX - r, y: rect.maxY - r), radius: r,
                    startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX - a, y: rect.maxY))

        // Bottom-left
        path.move(to: CGPoint(x: rect.minX + a, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        path.addArc(center: CGPoint(x: rect.minX + r, y: rect.maxY - r), radius: r,
                    startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - a))

        return path
    }
}

// MARK: - Torn Edge Shape (zig-zag top and bottom, straight sides)
struct TornEdgeShape: Shape {
    var toothPitch: CGFloat = 24
    var toothHeight: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let teeth = max(1, Int((rect.width / toothPitch).rounded()))
        let pitch = rect.width / CGFloat(teeth)

        // Top edge: valleys at toothHeight, peaks at 0
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + toothHeight))
        for i in 0..<teeth {
            let x0 = rect.minX + CGFloat(i) * pitch
            path.addLine(to: CGPoint(x: x0 + pitch / 2, y: rect.minY))
            path.addLine(to: CGPoint(x: x0 + pitch, y: rect.minY + toothHeight))
        }

        // Right side
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - toothHeight))

        // Bottom edge (right to left)
        for i in (0..<teeth).reversed() {
            let x0 = rect.minX + CGFloat(i) * pitch
            path.addLine(to: CGPoint(x: x0 + pitch / 2, y: rect.maxY))
            path.addLine(to: CGPoint(x: x0, y: rect.maxY - toothHeight))
        }

        path.closeSubpath()
        return path
    }
}

#Preview {
    ReceiptScannerView()
}
