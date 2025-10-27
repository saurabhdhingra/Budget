//
//  LoopingCard.swift
//  Budget
//
//  Created by Saurabh Dhingra on 14/10/25.
//
import SwiftUI
import 

struct LoopingCard: View {
    let wallet: WalletModel
    let animation: NamespacedViewRepresentable.Animation

    var body: some View {
        RoundedRectangle(cornerRadius: 35)
            // FIX 2: Use the correct property name 'color' instead of 'actualColor'
            .fill(wallet.color)

            .overlay {
                VStack(alignment: .leading, spacing: 2) {
                    // Use 'cardNo' only for Card types
                    if wallet.type != .cash {
                        Text(wallet.cardNo ?? "")
                        Text(wallet.expDate ?? "")
                    } else {
                        // Display name for cash
                        Text("CASH")
                    }
                }.rotationEffect(.init(degrees: -90))
            }
            .matchedGeometryEffect(id: wallet.id, in: animation)
            .frame(width: 300, height: 500)
            .clipShape(.rect(cornerRadius: 30))
            .padding(5)
            
    }
}
