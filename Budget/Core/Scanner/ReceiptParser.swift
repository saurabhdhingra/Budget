//
//  ReceiptParser.swift
//  Budget
//
//  Real OCR for the Receipt Scanner: Vision text recognition
//  (with document segmentation when available) + heuristic parsing
//  into the ParsedReceipt model.
//

import Foundation
import UIKit
import Vision

enum ReceiptParser {

    enum ParserError: LocalizedError {
        case invalidImage
        case noTextFound

        var errorDescription: String? {
            switch self {
            case .invalidImage: return "The image could not be read."
            case .noTextFound: return "No readable text was found on the receipt."
            }
        }
    }

    // MARK: - Entry point
    static func parse(image: UIImage) async throws -> ParsedReceipt {
        guard let cgImage = image.cgImage else { throw ParserError.invalidImage }

        let corrected = (try? perspectiveCorrectedDocument(from: cgImage)) ?? cgImage
        let lines = try recognizeTextLines(in: corrected)
        guard !lines.isEmpty else { throw ParserError.noTextFound }
        return buildReceipt(from: lines)
    }

    // MARK: - Document segmentation / perspective correction
    private static func perspectiveCorrectedDocument(from cgImage: CGImage) throws -> CGImage? {
        let request = VNDetectDocumentSegmentationRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try handler.perform([request])

        guard let observation = request.results?.first, observation.confidence > 0.6 else { return nil }

        let ciImage = CIImage(cgImage: cgImage)
        let size = ciImage.extent.size
        let filter = CIFilter(name: "CIPerspectiveCorrection")!
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        filter.setValue(CIVector(cgPoint: scaled(observation.topLeft, size)), forKey: "inputTopLeft")
        filter.setValue(CIVector(cgPoint: scaled(observation.topRight, size)), forKey: "inputTopRight")
        filter.setValue(CIVector(cgPoint: scaled(observation.bottomLeft, size)), forKey: "inputBottomLeft")
        filter.setValue(CIVector(cgPoint: scaled(observation.bottomRight, size)), forKey: "inputBottomRight")

        guard let output = filter.outputImage else { return nil }
        return CIContext().createCGImage(output, from: output.extent)
    }

    private static func scaled(_ point: CGPoint, _ size: CGSize) -> CGPoint {
        CGPoint(x: point.x * size.width, y: point.y * size.height)
    }

    // MARK: - OCR
    private static func recognizeTextLines(in cgImage: CGImage) throws -> [String] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try handler.perform([request])

        let observations = request.results ?? []
        // Sort top-to-bottom (Vision Y is bottom-up)
        return observations
            .sorted { $0.boundingBox.midY > $1.boundingBox.midY }
            .compactMap { $0.topCandidates(1).first?.string }
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    // MARK: - Heuristic parsing
    private static func buildReceipt(from lines: [String]) -> ParsedReceipt {
        var merchant = "Receipt"
        var lineItems: [ParsedLineItem] = []
        var subtotal: Double?
        var tax: Double?
        var total: Double?
        var paymentMethod: String?
        var date: Date?

        // Merchant: first line that isn't an amount/date/address-ish artifact
        for line in lines.prefix(5) {
            if amount(in: line) == nil && parseDate(from: line) == nil && line.count >= 3 {
                merchant = titleCased(line)
                break
            }
        }

        for line in lines {
            let lower = line.lowercased()

            if date == nil, let parsed = parseDate(from: line) {
                date = parsed
            }

            if paymentMethod == nil {
                for keyword in ["visa", "mastercard", "amex", "rupay", "upi", "cash", "card"] where lower.contains(keyword) {
                    paymentMethod = keyword == "upi" ? "UPI" : keyword.capitalized
                    break
                }
            }

            guard let value = amount(in: line) else { continue }

            if lower.contains("subtotal") || lower.contains("sub total") {
                subtotal = value
            } else if lower.contains("tax") || lower.contains("gst") || lower.contains("vat") || lower.contains("cgst") || lower.contains("sgst") {
                tax = (tax ?? 0) + value
            } else if lower.contains("total") || lower.contains("amount due") || lower.contains("balance due") {
                total = max(total ?? 0, value)
            } else if lower.contains("change") || lower.contains("tender") || lower.contains("paid") {
                continue
            } else {
                let label = itemLabel(from: line)
                if !label.isEmpty {
                    lineItems.append(ParsedLineItem(label: titleCased(label), amount: value))
                }
            }
        }

        // Fallbacks
        let itemsSum = lineItems.reduce(0) { $0 + $1.amount }
        let resolvedTotal = total
            ?? (subtotal.map { $0 + (tax ?? 0) })
            ?? (itemsSum > 0 ? itemsSum + (tax ?? 0) : 0)

        return ParsedReceipt(
            merchant: merchant,
            category: guessCategory(merchant: merchant, lines: lines),
            date: date ?? Date(),
            paymentMethod: paymentMethod ?? "Card",
            lineItems: Array(lineItems.prefix(8)),
            subtotal: subtotal ?? (itemsSum > 0 ? itemsSum : nil),
            tax: tax,
            total: resolvedTotal
        )
    }

    /// Trailing money amount in a line, e.g. "Latte  ₹240.00" → 240.0
    private static func amount(in line: String) -> Double? {
        let pattern = #"(?:₹|rs\.?|inr|\$)?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)\s*$"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)),
              let range = Range(match.range(at: 1), in: line) else { return nil }
        let raw = line[range].replacingOccurrences(of: ",", with: "")
        guard let value = Double(raw), value > 0, value < 10_000_000 else { return nil }
        // A bare 1-4 digit integer with no currency mark could be a quantity/pin — require a decimal or currency hint for small numbers
        let hasCurrency = line.range(of: #"₹|rs\.?|inr|\$"#, options: [.regularExpression, .caseInsensitive]) != nil
        if !raw.contains("."), !hasCurrency, value < 10 { return nil }
        return value
    }

    private static func itemLabel(from line: String) -> String {
        let pattern = #"\s*(?:₹|rs\.?|inr|\$)?\s*[0-9][0-9,]*(?:\.[0-9]{1,2})?\s*$"#
        var label = line.replacingOccurrences(of: pattern, with: "", options: [.regularExpression, .caseInsensitive])
        // Strip leading quantities like "2 x"
        label = label.replacingOccurrences(of: #"^\d+\s*[xX]\s*"#, with: "", options: .regularExpression)
        label = label.trimmingCharacters(in: CharacterSet(charactersIn: " .-:*"))
        // Reject lines that are mostly digits (phone numbers, card digits)
        let digitCount = label.filter(\.isNumber).count
        if label.count < 2 || digitCount > label.count / 2 { return "" }
        return label
    }

    private static func parseDate(from line: String) -> Date? {
        let patterns: [(String, String)] = [
            (#"\d{1,2}[/-]\d{1,2}[/-]\d{4}"#, "dd/MM/yyyy"),
            (#"\d{4}[/-]\d{1,2}[/-]\d{1,2}"#, "yyyy/MM/dd"),
            (#"\d{1,2}[/-]\d{1,2}[/-]\d{2}"#, "dd/MM/yy"),
            (#"\d{1,2}\s+[A-Za-z]{3,9}\s+\d{4}"#, "d MMMM yyyy"),
            (#"[A-Za-z]{3,9}\s+\d{1,2},?\s+\d{4}"#, "MMMM d yyyy"),
        ]
        // One formatter per parse call, reconfigured per candidate format —
        // allocating inside the loop churned an instance per pattern
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        for (pattern, format) in patterns {
            guard let range = line.range(of: pattern, options: .regularExpression) else { continue }
            let raw = String(line[range])
                .replacingOccurrences(of: "-", with: "/")
                .replacingOccurrences(of: ",", with: "")
            for candidate in [format, format.replacingOccurrences(of: "MMMM", with: "MMM")] {
                formatter.dateFormat = candidate.replacingOccurrences(of: "-", with: "/")
                if let date = formatter.date(from: raw) { return date }
            }
        }
        return nil
    }

    private static func guessCategory(merchant: String, lines: [String]) -> TransactionCategory {
        let haystack = (merchant + " " + lines.prefix(10).joined(separator: " ")).lowercased()
        let rules: [(TransactionCategory, [String])] = [
            (.groceries, ["grocery", "supermarket", "mart", "bazaar", "fresh", "market", "kirana", "bigbasket", "produce"]),
            (.leisure, ["cafe", "coffee", "restaurant", "starbucks", "cinema", "movie", "bar", "brew", "pizza", "burger", "diner", "bakery"]),
            (.electronics, ["electronics", "croma", "apple", "samsung", "digital", "computer", "mobile"]),
            (.health, ["pharmacy", "chemist", "medical", "clinic", "hospital", "apollo", "medplus"]),
            (.clothing, ["apparel", "fashion", "clothing", "wear", "textile", "boutique"]),
            (.utilities, ["electricity", "water", "gas", "broadband", "internet", "utility", "recharge"]),
            (.rent, ["rent", "lease", "landlord"]),
        ]
        for (category, keywords) in rules where keywords.contains(where: haystack.contains) {
            return category
        }
        return .others
    }

    private static func titleCased(_ string: String) -> String {
        // Receipts are often ALL CAPS; normalize for display
        guard string == string.uppercased() else { return string }
        return string.lowercased().split(separator: " ")
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
            .joined(separator: " ")
    }
}
