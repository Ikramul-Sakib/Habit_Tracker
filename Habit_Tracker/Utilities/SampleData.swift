//
//  SampleData.swift
//  Habit_Tracker
//

import Foundation
import SwiftData

/// Provides sample habits and logs for previews and first-launch demo.
struct SampleDataProvider {

    /// Inserts sample habits with randomized completion logs into the given context.
    static func insertSampleData(into context: ModelContext) {
        let habits = makeSampleHabits()
        for habit in habits {
            context.insert(habit)
        }

        // Add randomized logs for the past 14 days
        let calendar = Calendar.current
        for habit in habits {
            let completionProbability: Double = habit.frequency == .daily ? 0.7 : 0.3
            for dayOffset in 0..<14 {
                if Double.random(in: 0...1) < completionProbability {
                    let date = calendar.date(
                        byAdding: .day,
                        value: -dayOffset,
                        to: calendar.startOfDay(for: .now)
                    )!
                    // Add a random time to the date
                    let hour = Int.random(in: 6...22)
                    let minute = Int.random(in: 0...59)
                    let logDate = calendar.date(
                        bySettingHour: hour,
                        minute: minute,
                        second: 0,
                        of: date
                    ) ?? date

                    let log = HabitLog(completedAt: logDate, habit: habit)
                    context.insert(log)
                }
            }
        }
    }

    /// Creates the sample habit objects (without inserting them).
    private static func makeSampleHabits() -> [Habit] {
        let now = Date.now
        let calendar = Calendar.current

        return [
            Habit(
                name: "Morning Meditation",
                colorHex: "#00BCD4",
                icon: "brain.head.profile.fill",
                frequency: .daily,
                createdAt: calendar.date(byAdding: .day, value: -30, to: now)!
            ),
            Habit(
                name: "Read 30 Minutes",
                colorHex: "#5C6BC0",
                icon: "book.fill",
                frequency: .daily,
                createdAt: calendar.date(byAdding: .day, value: -21, to: now)!
            ),
            Habit(
                name: "Exercise",
                colorHex: "#FF6B6B",
                icon: "figure.run",
                frequency: .daily,
                createdAt: calendar.date(byAdding: .day, value: -45, to: now)!
            ),
            Habit(
                name: "Drink Water",
                colorHex: "#4ECDC4",
                icon: "drop.fill",
                frequency: .daily,
                createdAt: calendar.date(byAdding: .day, value: -14, to: now)!
            ),
            Habit(
                name: "Weekly Review",
                colorHex: "#9B59B6",
                icon: "pencil.and.outline",
                frequency: .weekly,
                createdAt: calendar.date(byAdding: .day, value: -60, to: now)!
            ),
        ]
    }
}

// MARK: - Preview Support

/// An in-memory model container pre-loaded with sample data for SwiftUI previews.
@MainActor
let previewContainer: ModelContainer = {
    let schema = Schema([Habit.self, HabitLog.self])
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [config])
    SampleDataProvider.insertSampleData(into: container.mainContext)
    return container
}()
