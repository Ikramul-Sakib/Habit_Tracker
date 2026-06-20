//
//  DateHelpers.swift
//  Habit_Tracker
//

import Foundation

extension Date {
    /// Returns the start of the day (midnight) for this date.
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    /// Whether this date is today.
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    /// Whether this date falls on the same calendar day as another date.
    func isSameDay(as other: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: other)
    }

    /// Returns a date `n` days before this date.
    func daysAgo(_ n: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -n, to: self) ?? self
    }

    /// Returns the short weekday name (e.g. "M", "T", "W").
    var shortWeekdaySymbol: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEEE" // Single-letter weekday
        return formatter.string(from: self)
    }

    /// Returns formatted day number (e.g. "14").
    var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: self)
    }

    /// Returns month and day (e.g. "Jun 14").
    var shortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: self)
    }

    /// Returns a relative description (e.g. "Today", "Yesterday", "3 days ago").
    var relativeDescription: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(self) {
            return "Today"
        } else if calendar.isDateInYesterday(self) {
            return "Yesterday"
        } else {
            let days = calendar.dateComponents([.day], from: self.startOfDay, to: Date.now.startOfDay).day ?? 0
            if days < 7 {
                return "\(days) days ago"
            } else {
                return shortDate
            }
        }
    }
}
