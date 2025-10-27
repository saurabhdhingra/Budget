//
//  ImageModel.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import Foundation
import SwiftUI

struct WalletModel: Identifiable, Hashable {
    var id: UUID = .init()
    var type: CardType
    var cardNo: String?
    var expDate: String? 
    var bank: String?
    var company: CardCompany?
    var color: Color = .gray
}



enum CardCompany: String, CaseIterable {
    case visa = "Visa"
    case mastercard = "Mastercard"
    case rupay = "Rupay"
    case amex = "American Express"

    var icon: String {
        switch self {
        case .visa: return "visa"
        case .mastercard: return "mastercard"
        case .rupay: return "rupay"
        case .amex: return "amex"
        }
    }
}

enum CardType: String, CaseIterable, Identifiable, Hashable {
    case cash = "Cash"
    case debit = "Debit Card"
    case credit = "Credit Card"
    var id: String { self.rawValue }
    var icon: String {
        switch self {
        case .cash: return "banknote.fill"
        case .debit, .credit: return "creditcard.fill"
        }
    }
}
