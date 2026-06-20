//
//  Habit.swift
//  Habit_Tracker
//

import Foundation
import SwiftData
import SwiftUI

/// The primary model representing a trackable habit.
@Model
final class Habit {
    var id: UUID
    var name: String
    var colorHex: String
    var icon: String
    var createdAt: Date
    var frequencyRaw: String

    @Relationship(deleteRule: .cascade, inverse: \HabitLog.habit)
    var logs: [HabitLog]

    // MARK: - Initialization

    init(
        name: String,
        colorHex: String = "#FF6B6B",
        icon: String = "circle.fill",
        frequency: HabitFrequency = .daily,
        createdAt: Date = .now
    ) {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
        self.icon = icon
        self.frequencyRaw = frequency.rawValue
        self.createdAt = createdAt
        self.logs = []
    }

    // MARK: - Computed Properties

    /// The habit's frequency as a typed enum.
    var frequency: HabitFrequency {
        get { HabitFrequency(rawValue: frequencyRaw) ?? .daily }
        set { frequencyRaw = newValue.rawValue }
    }

    /// Converts the stored hex string to a SwiftUI Color.
    var color: Color {
        Color(hex: colorHex)
    }

    /// Whether this habit has been completed today.
    var isCompletedToday: Bool {
        logs.contains { $0.completedAt.isSameDay(as: Date.now) }
    }

    /// The current consecutive-day streak (ending today or yesterday).
    var currentStreak: Int {
        let calendar = Calendar.current
        let sortedDates = logs
            .map { calendar.startOfDay(for: $0.completedAt) }
            .sorted(by: >)

        // Remove duplicates (multiple logs same day)
        var uniqueDates: [Date] = []
        for date in sortedDates {
            if uniqueDates.last != date {
                uniqueDates.append(date)
            }
        }

        guard !uniqueDates.isEmpty else { return 0 }

        let today = calendar.startOfDay(for: .now)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        // Streak must start from today or yesterday
        guard let firstDate = uniqueDates.first,
              firstDate == today || firstDate == yesterday else {
            return 0
        }

        var streak = 1
        for i in 1..<uniqueDates.count {
            let expected = calendar.date(byAdding: .day, value: -i, to: uniqueDates[0])!
            if uniqueDates[i] == expected {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }

    /// The longest streak ever achieved for this habit.
    var bestStreak: Int {
        let calendar = Calendar.current
        let sortedDates = logs
            .map { calendar.startOfDay(for: $0.completedAt) }
            .sorted()

        // Remove duplicates
        var uniqueDates: [Date] = []
        for date in sortedDates {
            if uniqueDates.last != date {
                uniqueDates.append(date)
            }
        }

        guard !uniqueDates.isEmpty else { return 0 }

        var best = 1
        var current = 1

        for i in 1..<uniqueDates.count {
            let expected = calendar.date(byAdding: .day, value: 1, to: uniqueDates[i - 1])!
            if uniqueDates[i] == expected {
                current += 1
                best = max(best, current)
            } else {
                current = 1
            }
        }
        return best
    }

    /// Total number of completions.
    var totalCompletions: Int {
        logs.count
    }

    /// Completion rate as a percentage (based on days since creation).
    var completionRate: Double {
        let calendar = Calendar.current
        let daysSinceCreation = max(
            1,
            (calendar.dateComponents([.day], from: calendar.startOfDay(for: createdAt), to: calendar.startOfDay(for: .now)).day ?? 0) + 1
        )

        // Count unique completion days
        let uniqueDays = Set(logs.map { calendar.startOfDay(for: $0.completedAt) }).count
        return Double(uniqueDays) / Double(daysSinceCreation) * 100.0
    }

    /// Checks if this habit was completed on a specific date.
    func isCompleted(on date: Date) -> Bool {
        logs.contains { $0.completedAt.isSameDay(as: date) }
    }

    /// Returns the log for today, if it exists.
    func todayLog() -> HabitLog? {
        logs.first { $0.completedAt.isSameDay(as: Date.now) }
    }
}
