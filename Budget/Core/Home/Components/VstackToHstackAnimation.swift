//
//  VstackToHstackAnimation.swift
//  Budget
//
//  Created by Saurabh Dhingra on 07/10/25.
//

import SwiftUI

struct VstackToHstackAnimation: View {
    let isHorizontal: Bool
    let balance: Double
    let distributions: [DistributionItem]

    @Namespace private var shapeNamespace

    var body: some View {
        VStack {
            if isHorizontal {
                HStack (alignment: .center, spacing: 12){
                   
                    content
                    
                }
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    content
                }
            }
        }
        .background{
            Rectangle()
                .fill(Color(red: 247 / 255, green: 240 / 255, blue: 220 / 255))
        }
    }

    // A computed property for the shared subviews to avoid code repetition
    @ViewBuilder
    private var content: some View {

        Text("₹ \(balance.formatted())")
            .font(.largeTitle)
            .fontWeight(.bold)
            .matchedGeometryEffect(id: "title", in: shapeNamespace)

        PillDistributionView(data: distributions, showList: !isHorizontal)
            .matchedGeometryEffect(id: "distribution", in: shapeNamespace)
    }
}
