//
//  HabitDetailView.swift
//  Habit_Tracker
//

import SwiftUI
import SwiftData

/// Detailed view for a single habit showing stats, calendar heatmap, and activity log.
struct HabitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var habit: Habit

    @State private var showEditSheet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                headerSection

                // Stats cards
                statsSection

                // Calendar heatmap
                CalendarHeatmapView(habit: habit, dayCount: 14)

                // Recent activity
                recentActivitySection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(habit.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showEditSheet = true
                } label: {
                    Text("Edit")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditHabitView(habit: habit)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 16) {
            // Large icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [habit.color, habit.color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: habit.color.opacity(0.3), radius: 12, y: 4)

                Image(systemName: habit.icon)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 4) {
                Text(habit.name)
                    .font(.system(.title2, design: .rounded, weight: .bold))

                HStack(spacing: 6) {
                    Image(systemName: habit.frequency.symbolName)
                    Text(habit.frequency.shortLabel)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            // Today's completion toggle
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    toggleTodayCompletion()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                    Text(habit.isCompletedToday ? "Completed Today" : "Mark as Complete")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(habit.isCompletedToday ? .white : habit.color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(habit.isCompletedToday ? habit.color : habit.color.opacity(0.1))
                }
                .overlay {
                    if !habit.isCompletedToday {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(habit.color.opacity(0.3), lineWidth: 1.5)
                    }
                }
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.impact(flexibility: .solid), trigger: habit.isCompletedToday)
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        }
    }

    // MARK: - Stats

    private var statsSection: some View {
        HStack(spacing: 12) {
            StatCardView(
                icon: "flame.fill",
                value: "\(habit.currentStreak)",
                label: "Current\nStreak",
                accentColor: .orange
            )

            StatCardView(
                icon: "checkmark.circle.fill",
                value: "\(habit.totalCompletions)",
                label: "Total\nDone",
                accentColor: .green
            )

            StatCardView(
                icon: "chart.line.uptrend.xyaxis",
                value: "\(Int(habit.completionRate))%",
                label: "Success\nRate",
                accentColor: .blue
            )

            StatCardView(
                icon: "trophy.fill",
                value: "\(habit.bestStreak)",
                label: "Best\nStreak",
                accentColor: .purple
            )
        }
    }

    // MARK: - Recent Activity

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)

            let recentLogs = habit.logs
                .sorted { $0.completedAt > $1.completedAt }
                .prefix(10)

            if recentLogs.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "clock")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                        Text("No completions yet")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 24)
                    Spacer()
                }
            } else {
                ForEach(Array(recentLogs), id: \.id) { log in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(habit.color)
                            .frame(width: 8, height: 8)

                        Text(log.completedAt, format: .dateTime.month().day().hour().minute())
                            .font(.subheadline)

                        Spacer()

                        Text(log.completedAt.relativeDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)

                    if log.id != recentLogs.last?.id {
                        Divider()
                    }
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

    // MARK: - Actions

    private func toggleTodayCompletion() {
        if let existingLog = habit.todayLog() {
            modelContext.delete(existingLog)
        } else {
            let log = HabitLog(completedAt: .now, habit: habit)
            modelContext.insert(log)
        }
    }
}

#Preview {
    NavigationStack {
        HabitDetailView(
            habit: {
                let h = Habit(
                    name: "Morning Meditation",
                    colorHex: "#00BCD4",
                    icon: "brain.head.profile.fill",
                    frequency: .daily
                )
                return h
            }()
        )
    }
    .modelContainer(previewContainer)
}
