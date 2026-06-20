//
//  HabitFrequency.swift
//  Habit_Tracker
//

import Foundation

/// Defines how often a habit should be completed.
enum HabitFrequency: String, Codable, CaseIterable, Identifiable {
    case daily
    case weekly

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        }
    }

    var shortLabel: String {
        switch self {
        case .daily: return "Every day"
        case .weekly: return "Every week"
        }
    }

    var symbolName: String {
        switch self {
        case .daily: return "sun.max.fill"
        case .weekly: return "calendar"
        }
    }
}
