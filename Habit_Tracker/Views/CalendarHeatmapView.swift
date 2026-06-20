//
//  CalendarHeatmapView.swift
//  Habit_Tracker
//

import SwiftUI

/// A calendar-style grid showing completion patterns over the past N days.
struct CalendarHeatmapView: View {
    let habit: Habit
    let dayCount: Int

    init(habit: Habit, dayCount: Int = 14) {
        self.habit = habit
        self.dayCount = dayCount
    }

    private var days: [Date] {
        (0..<dayCount).reversed().map { Date.now.daysAgo($0) }
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last \(dayCount) Days")
                .font(.headline)
                .foregroundStyle(.primary)

            // Weekday header
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(days.prefix(7), id: \.self) { date in
                    Text(date.shortWeekdaySymbol)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            // Day cells
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(days, id: \.self) { date in
                    DayCellView(
                        date: date,
                        isCompleted: habit.isCompleted(on: date),
                        isToday: date.isToday,
                        accentColor: habit.color
                    )
                }
            }
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        }
    }
}

// MARK: - Day Cell

/// A single day cell in the calendar heatmap.
private struct DayCellView: View {
    let date: Date
    let isCompleted: Bool
    let isToday: Bool
    let accentColor: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(date.dayNumber)
                .font(.system(.caption2, design: .rounded, weight: isToday ? .bold : .regular))
                .foregroundStyle(isToday ? accentColor : .secondary)

            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(isCompleted ? accentColor : accentColor.opacity(0.08))
                .frame(height: 28)
                .overlay {
                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    }
                }
                .overlay {
                    if isToday {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(accentColor, lineWidth: 2)
                    }
                }
        }
    }
}

#Preview {
    CalendarHeatmapView(
        habit: {
            let h = Habit(name: "Test", colorHex: "#4ECDC4", icon: "star.fill")
            return h
        }()
    )
    .padding()
    //.modelContainer(previewContainer)
}
