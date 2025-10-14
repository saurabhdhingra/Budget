//
//  SelectionRow.swift
//  Budget
//
//  Created by Saurabh Dhingra on 13/10/25.
//

import SwiftUI

// Reusable Selection Row
struct SelectionRow: View {
    let name: String
    let isSelected: Bool
    var color: Color?
    var iconName: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if let color = color {
                    Circle()
                        .fill(color)
                        .frame(width: 8, height: 8)
                } else if let iconName = iconName {
                    Image(systemName: iconName)
                        .frame(width: 8, height: 8)
                } else {
                    Spacer().frame(width: 8) // Alignment spacer
                }

                Text(name)
                    .font(.body)
                    .foregroundColor(.primary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            .padding(.leading, 15)
            .padding(.vertical, 5)
            .contentShape(Rectangle()) // Makes the whole row tappable
        }
        .buttonStyle(.plain) // Ensures it acts like a list row, not a button
    }
}
