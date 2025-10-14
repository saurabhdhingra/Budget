//
//  TransactionView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 13/10/25.
//

import SwiftUI

struct TransactionView: View {
    var body: some View {
        HStack {
            Image(systemName: "indianrupeesign.ring")
                .font(.title)
            VStack(alignment: .leading) {
                Text("Groceries")
                    .font(.system(size: 20, weight: .semibold))
                Text("Today")
                    .font(.caption)
            }
            Spacer()
            Text("₹ 100")
        }
        .padding(.vertical, 6)
    }
}
