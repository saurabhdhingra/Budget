//
//  ImageModel.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import Foundation
import SwiftUI



struct WalletModel: Identifiable, Equatable {
    var id: UUID = .init()
    var type: CardType
    var cardNo: String?
    var expDate: String? 
    var bank: String?
    var company: CardCompany?
    var color: Color = .gray

 
}

let wallets: [WalletModel] = [
    .init(
        type: .debit,
        cardNo: "8312 2653 5592 0000",
        expDate: "02/30",
        bank: "Standard Chartered",
        company: CardCompany.mastercard,
        color: .green
    ),
    .init(
        type: .debit,
        cardNo: "8312 2653 5592 0220",

        expDate: "04/29",
        bank: "American Express",
        company: CardCompany.visa,
        color: .blue
    ),
    .init(
        type: .debit,
        cardNo: "3322 2653 5542 0210",

        expDate: "04/29",
        bank: "State Bank of India",
        company: CardCompany.rupay,
        color: .yellow
    ),
    .init(
        type: .debit,
        cardNo: "8312 2451 9392 0220",

        expDate: "07/27",
        bank: "IndusInd Bank",
        company: CardCompany.visa,
        color: .red
    ),
]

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
