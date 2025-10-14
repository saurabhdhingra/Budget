//
//  FilterHeader.swift
//  Budget
//
//  Created by Saurabh Dhingra on 13/10/25.
//

import SwiftUI

// Custom Header for the Disclosure Group
struct FilterHeader: View {
    let title: String
    let selectionName: String
    var color: Color?
    var iconName: String?

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)

            Spacer()

            if let color = color {
                // Wallet Display
                HStack(spacing: 4) {
                    Circle()
                        .fill(color)
                        .frame(width: 10, height: 10)
                    Text(selectionName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            } else if let iconName = iconName {
                // Category Display
                HStack(spacing: 4) {
                    Image(systemName: iconName)
                        .foregroundColor(.gray)
                    Text(selectionName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            } else {
                Text(selectionName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}
