//
//  IntervalExpenses.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import Foundation

struct IntervalExpenses: Identifiable {
    var id: UUID = .init()
    var date: Date
    var value: Double
    var isAnimated: Bool = false
}

var monthlyExpenses: [IntervalExpenses] = [
    .init(date: .createDate(1, 1, 2025), value: 2500),
    .init(date: .createDate(1, 2, 2025), value: 3500),
    .init(date: .createDate(1, 3, 2025), value: 4500),
    .init(date: .createDate(1, 4, 2025), value: 3000),
    .init(date: .createDate(1, 5, 2025), value: 3500),
    .init(date: .createDate(1, 6, 2025), value: 4500),
    .init(date: .createDate(1, 7, 2025), value: 3000),
    .init(date: .createDate(1, 8, 2025), value: 4500),
    .init(date: .createDate(1, 9, 2025), value: 3000),

]

extension Date {
    static func createDate(_ day: Int, _ month: Int, _ year: Int) -> Date {
        var components = DateComponents()
        components.day = day
        components.month = month
        components.year = year

        return Calendar.current.date(from: components) ?? .init()
    }
}
