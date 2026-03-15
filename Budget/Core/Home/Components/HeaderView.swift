//
//  HeaderView.swift
//  Budget
//
//  Created by Saurabh Dhingra on 07/10/25.
//

import SwiftUI

struct HeaderView: View {
    let name: String
    let balance: Double
    let distributions: [DistributionItem]
    let height: CGFloat
    let scrollOffset: CGFloat
    let isHorizontal: Bool

    var body: some View {
        Rectangle()
            .fill(Color(red: 247 / 255, green: 240 / 255, blue: 220 / 255))
            .overlay {
                VStack {
                    Rectangle()
                        .fill(
                            Color(
                                red: 247 / 255,
                                green: 240 / 255,
                                blue: 220 / 255
                            )
                        )
                        .frame(height: 80)

                    VStack(alignment: .leading) {

                        Text(name)
                            .font(.title)

                        if !isHorizontal {
                            Text("Expenses Distribution")
                                .font(.subheadline)
                        }

                        VstackToHstackAnimation(
                            isHorizontal: isHorizontal,
                            balance: balance,
                            distributions: distributions
                        )
                    }.padding(.horizontal)

                    VStack(alignment: .leading) {
                        HStack {
                            Spacer()

                            RoundedRectangle(cornerRadius: 5)
                                .frame(width: 120, height: 10)
                                .padding()

                            Spacer()
                        }

                        Text("Recent Activities")
                            .font(.system(size: 20, weight: .bold))
                            .padding(.leading)
                            .padding(.bottom)
                        

                    }
                    .background(
                        UnevenRoundedRectangle(
                            cornerRadii: .init(
                                topLeading: 20,
                                bottomLeading: 0,
                                bottomTrailing: 0,
                                topTrailing: 20
                            )
                        ).fill(Color(.systemBackground))
                    )
                }
            }
            .frame(height: height)

    }

}

#Preview {
    HeaderView(name: "Test User", balance: 1234.56, distributions: [], height: 330, scrollOffset: 0, isHorizontal: false)
}
