//
//  HabitRowView.swift
//  Habit_Tracker
//

import SwiftUI
import SwiftData

/// A single row in the habit list showing icon, name, streak, and completion toggle.
struct HabitRowView: View {
    @Bindable var habit: Habit
    let onToggleCompletion: () -> Void

    @State private var animateCheck = false

    var body: some View {
        HStack(spacing: 14) {
            // Colored icon
            ZStack {
                Circle()
                    .fill(habit.color.opacity(0.15))
                    .frame(width: 44, height: 44)

                Image(systemName: habit.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(habit.color)
            }

            // Name and details
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundStyle(.primary)

                HStack(spacing: 8) {
                    // Frequency badge
                    Label(habit.frequency.displayName, systemImage: habit.frequency.symbolName)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // Streak
                    if habit.currentStreak > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "flame.fill")
                                .foregroundStyle(.orange)
                            Text("\(habit.currentStreak)")
                                .fontWeight(.medium)
                        }
                        .font(.caption)
                        .foregroundStyle(.orange)
                    }
                }
            }

            Spacer()

            // Completion toggle button
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    animateCheck.toggle()
                    onToggleCompletion()
                }
            } label: {
                ZStack {
                    Circle()
                        .strokeBorder(
                            habit.isCompletedToday ? habit.color : Color(.systemGray3),
                            lineWidth: 2.5
                        )
                        .frame(width: 32, height: 32)

                    if habit.isCompletedToday {
                        Circle()
                            .fill(habit.color)
                            .frame(width: 32, height: 32)

                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .scaleEffect(animateCheck ? 1.0 : 0.8)
                    }
                }
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.impact(flexibility: .solid), trigger: habit.isCompletedToday)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .contentShape(Rectangle())
    }
}

#Preview {
    List {
        HabitRowView(
            habit: {
                let h = Habit(name: "Morning Meditation", colorHex: "#00BCD4", icon: "brain.head.profile.fill")
                return h
            }(),
            onToggleCompletion: {}
        )
        HabitRowView(
            habit: {
                let h = Habit(name: "Exercise", colorHex: "#FF6B6B", icon: "figure.run")
                return h
            }(),
            onToggleCompletion: {}
        )
    }
    .modelContainer(previewContainer)
}
