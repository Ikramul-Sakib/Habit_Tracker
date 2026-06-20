//
//  ContentView.swift
//  Habit_Tracker
//
//  Created by Md Ikramul Hassan on 6/20/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var habits: [Habit]

    @State private var hasSeededSampleData = false

    var body: some View {
        NavigationStack {
            HabitListView()
        }
        .onAppear {
            seedSampleDataIfNeeded()
        }
    }

    /// Inserts sample data on first launch (when the database is empty).
    private func seedSampleDataIfNeeded() {
        guard !hasSeededSampleData, habits.isEmpty else { return }
        hasSeededSampleData = true
        SampleDataProvider.insertSampleData(into: modelContext)
    }
}

#Preview {
    ContentView()
        .modelContainer(previewContainer)
}
