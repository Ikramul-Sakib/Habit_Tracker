//
//  Habit_TrackerApp.swift
//  Habit_Tracker
//
//  Created by Md Ikramul Hassan on 6/20/26.
//

import SwiftUI
import SwiftData

@main
struct Habit_TrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Habit.self)
    }
}
