//
//  AddHabitView.swift
//  Habit_Tracker
//

import SwiftUI
import SwiftData

/// Sheet for creating a new habit with name, icon, color, and frequency selection.
struct AddHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selectedColorHex = HabitColor.palette[0].hex
    @State private var selectedIcon = HabitIcon.icons[0]
    @State private var frequency: HabitFrequency = .daily

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                // Name section
                Section {
                    TextField("Habit name", text: $name)
                        .font(.body)
                } header: {
                    Text("Name")
                } footer: {
                    Text("Give your habit a short, memorable name.")
                }

                // Icon section
                Section("Icon") {
                    iconGrid
                }

                // Color section
                Section("Color") {
                    colorGrid
                }

                // Frequency section
                Section {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(HabitFrequency.allCases) { freq in
                            Text(freq.displayName).tag(freq)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Frequency")
                } footer: {
                    Text(frequency == .daily
                         ? "Track this habit every day."
                         : "Track this habit once per week.")
                }

                // Preview section
                Section("Preview") {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: selectedColorHex).opacity(0.15))
                                .frame(width: 48, height: 48)
                            Image(systemName: selectedIcon)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(Color(hex: selectedColorHex))
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(name.isEmpty ? "Habit Name" : name)
                                .font(.system(.body, design: .rounded, weight: .semibold))
                                .foregroundStyle(name.isEmpty ? .secondary : .primary)
                            Text(frequency.shortLabel)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHabit()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValid)
                }
            }
        }
    }

    // MARK: - Icon Grid

    private var iconGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
            ForEach(HabitIcon.icons, id: \.self) { iconName in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedIcon = iconName
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(selectedIcon == iconName
                                  ? Color(hex: selectedColorHex).opacity(0.2)
                                  : Color(.systemGray6))
                            .frame(height: 44)

                        Image(systemName: iconName)
                            .font(.system(size: 18))
                            .foregroundStyle(
                                selectedIcon == iconName
                                ? Color(hex: selectedColorHex)
                                : .secondary
                            )
                    }
                    .overlay {
                        if selectedIcon == iconName {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(Color(hex: selectedColorHex), lineWidth: 2)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Color Grid

    private var colorGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6), spacing: 12) {
            ForEach(HabitColor.palette) { colorOption in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedColorHex = colorOption.hex
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(colorOption.color)
                            .frame(width: 36, height: 36)

                        if selectedColorHex == colorOption.hex {
                            Circle()
                                .strokeBorder(.white, lineWidth: 3)
                                .frame(width: 36, height: 36)

                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Save

    private func saveHabit() {
        let habit = Habit(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            colorHex: selectedColorHex,
            icon: selectedIcon,
            frequency: frequency
        )
        modelContext.insert(habit)
        dismiss()
    }
}

#Preview {
    AddHabitView()
        .modelContainer(previewContainer)
}
