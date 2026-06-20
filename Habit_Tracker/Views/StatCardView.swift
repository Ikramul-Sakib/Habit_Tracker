//
//  StatCardView.swift
//  Habit_Tracker
//

import SwiftUI

/// A reusable card displaying a single statistic with icon and label.
struct StatCardView: View {
    let icon: String
    let value: String
    let label: String
    let accentColor: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(accentColor)

            Text(value)
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(minWidth: 80, maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(accentColor.opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(accentColor.opacity(0.2), lineWidth: 1)
                }
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        StatCardView(
            icon: "flame.fill",
            value: "7",
            label: "Current\nStreak",
            accentColor: .orange
        )
        StatCardView(
            icon: "checkmark.circle.fill",
            value: "42",
            label: "Total\nDone",
            accentColor: .green
        )
        StatCardView(
            icon: "chart.line.uptrend.xyaxis",
            value: "85%",
            label: "Completion\nRate",
            accentColor: .blue
        )
    }
    .padding()
}
