//
//  WalletModel.swift
//  Budget
//
//  Created by Saurabh Dhingra on 10/10/25.
//

import Foundation
import SwiftUI

struct WalletModel: Identifiable, Hashable, Codable {
    var id: String // Changed from UUID to String to match backend
    var name: String
    var currency: String
    var balance: Double
    var type: CardType
    var cardNo: String?
    var expDate: String?
    var bank: String?
    var company: CardCompany?
    var color: Color = .gray

    private enum CodingKeys: String, CodingKey {
        case id, name, currency, balance, type, bank, company
        case cardNo = "card_no"
        case expDate = "expiry"
    }

    init(id: String = UUID().uuidString,
         name: String = "",
         currency: String = "INR",
         balance: Double = 0.0,
         type: CardType = .cash,
         cardNo: String? = nil,
         expDate: String? = nil,
         bank: String? = nil,
         company: CardCompany? = nil,
         color: Color = .gray) {
        self.id = id
        self.name = name
        self.currency = currency
        self.balance = balance
        self.type = type
        self.cardNo = cardNo
        self.expDate = expDate
        self.bank = bank
        self.company = company
        self.color = color
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Handle ID which could be int or string from backend, but DTO sends string
        self.id = try container.decode(String.self, forKey: .id)
        
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? "Unnamed Wallet"
        self.currency = try container.decodeIfPresent(String.self, forKey: .currency) ?? "INR"
        self.balance = try container.decodeIfPresent(Double.self, forKey: .balance) ?? 0.0
        
        let typeRaw = try container.decode(String.self, forKey: .type)
        self.type = CardType(rawValue: typeRaw) ?? .cash
        
        self.cardNo = try container.decodeIfPresent(String.self, forKey: .cardNo)
        self.expDate = try container.decodeIfPresent(String.self, forKey: .expDate)
        self.bank = try container.decodeIfPresent(String.self, forKey: .bank)
        
        if let companyRaw = try container.decodeIfPresent(String.self, forKey: .company) {
            self.company = CardCompany(rawValue: companyRaw)
        } else {
            self.company = nil
        }
        
        // Color decoding (custom logic if needed, but for now defaulting based on color string maybe?)
        // Let's just keep it gray or based on type
        self.color = .gray
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(currency, forKey: .currency)
        try container.encode(balance, forKey: .balance)
        try container.encode(type.rawValue, forKey: .type)
        try container.encodeIfPresent(cardNo, forKey: .cardNo)
        try container.encodeIfPresent(expDate, forKey: .expDate)
        try container.encodeIfPresent(bank, forKey: .bank)
        try container.encodeIfPresent(company?.rawValue, forKey: .company)
    }
}

struct WalletRequest: Codable, Sendable {
    let name: String
    let currency: String
    let balance: Double // Changed from initialBalance to match backend CreateWallet
    let type: String
    let card_no: String?
    let expiry: String?
    let bank: String?
    let company: String?
    let color: String?
}


enum CardCompany: String, CaseIterable, Codable {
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

enum CardType: String, CaseIterable, Identifiable, Hashable, Codable {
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
