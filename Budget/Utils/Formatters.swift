//
//  Formatters.swift
//  Budget
//
//  Shared cached date formatters — allocating a DateFormatter inside a view
//  body re-runs on every evaluation and hitches fast list scrolls.
//  Main-thread use only (DateFormatter is not thread-safe).
//

import Foundation

enum Formatters {
    /// "4 Oct" — transaction rows.
    static let dayMonth: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return formatter
    }()

    /// "4 Oct 2026" — Create Transaction date chip.
    static let dayMonthYear: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter
    }()

    /// "6:30 PM" — Create Transaction time chip.
    static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter
    }()
}
