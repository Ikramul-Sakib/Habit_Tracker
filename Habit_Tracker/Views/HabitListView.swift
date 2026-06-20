//
//  HabitListView.swift
//  Habit_Tracker
//

import SwiftUI
import SwiftData

/// The main screen displaying all habits with their completion status.
struct HabitListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]

    @State private var showAddHabit = false
    @State private var habitToDelete: Habit?
    @State private var showDeleteAlert = false

    var body: some View {
        Group {
            if habits.isEmpty {
                emptyStateView
            } else {
                habitListContent
            }
        }
        .navigationTitle("My Habits")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddHabit = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.tint)
                }
            }
        }
        .sheet(isPresented: $showAddHabit) {
            AddHabitView()
        }
        .alert("Delete Habit", isPresented: $showDeleteAlert, presenting: habitToDelete) { habit in
            Button("Delete", role: .destructive) {
                deleteHabit(habit)
            }
            Button("Cancel", role: .cancel) {}
        } message: { habit in
            Text("Are you sure you want to delete \"\(habit.name)\"? This will also remove all completion history.")
        }
    }

    // MARK: - Habit List

    private var habitListContent: some View {
        List {
            // Today's progress header
            todayProgressSection

            // Habits
            Section {
                ForEach(habits) { habit in
                    NavigationLink {
                        HabitDetailView(habit: habit)
                    } label: {
                        HabitRowView(habit: habit) {
                            toggleCompletion(for: habit)
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            habitToDelete = habit
                            showDeleteAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Today's Progress

    private var todayProgressSection: some View {
        Section {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Date.now, format: .dateTime.weekday(.wide).month().day())
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Today's Progress")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                    }
                    Spacer()

                    // Circular progress
                    ZStack {
                        Circle()
                            .stroke(Color(.systemGray5), lineWidth: 6)
                            .frame(width: 56, height: 56)

                        Circle()
                            .trim(from: 0, to: todayProgress)
                            .stroke(
                                progressGradient,
                                style: StrokeStyle(lineWidth: 6, lineCap: .round)
                            )
                            .frame(width: 56, height: 56)
                            .rotationEffect(.degrees(-90))
                            .animation(.spring(response: 0.5), value: todayProgress)

                        Text("\(completedTodayCount)/\(dailyHabitsCount)")
                            .font(.system(.caption, design: .rounded, weight: .bold))
                            .foregroundStyle(.primary)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Habits Yet", systemImage: "leaf.fill")
        } description: {
            Text("Start building positive habits by tapping the + button above.")
        } actions: {
            Button {
                showAddHabit = true
            } label: {
                Text("Add Your First Habit")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    // MARK: - Helpers

    private var completedTodayCount: Int {
        habits.filter { $0.frequency == .daily && $0.isCompletedToday }.count
    }

    private var dailyHabitsCount: Int {
        max(1, habits.filter { $0.frequency == .daily }.count)
    }

    private var todayProgress: CGFloat {
        CGFloat(completedTodayCount) / CGFloat(dailyHabitsCount)
    }

    private var progressGradient: AngularGradient {
        AngularGradient(
            colors: [.green, .cyan, .green],
            center: .center
        )
    }

    private func toggleCompletion(for habit: Habit) {
        if let existingLog = habit.todayLog() {
            // Remove completion
            modelContext.delete(existingLog)
        } else {
            // Add completion
            let log = HabitLog(completedAt: .now, habit: habit)
            modelContext.insert(log)
        }
    }

    private func deleteHabit(_ habit: Habit) {
        modelContext.delete(habit)
    }
}

#Preview {
    NavigationStack {
        HabitListView()
    }
    .modelContainer(previewContainer)
}
