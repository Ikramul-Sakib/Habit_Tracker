//
//  HabitLog.swift
//  Habit_Tracker
//

import Foundation
import SwiftData

/// Records a single completion event for a habit.
@Model
final class HabitLog {
    var id: UUID
    var completedAt: Date
    var habit: Habit?

    init(completedAt: Date = .now, habit: Habit? = nil) {
        self.id = UUID()
        self.completedAt = completedAt
        self.habit = habit
    }
}
