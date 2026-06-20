//
//  HabitColor.swift
//  Habit_Tracker
//

import SwiftUI

/// A curated palette of colors for habits.
struct HabitColor: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let hex: String

    var color: Color {
        Color(hex: hex)
    }

    /// The full curated palette.
    static let palette: [HabitColor] = [
        HabitColor(name: "Coral", hex: "#FF6B6B"),
        HabitColor(name: "Ocean", hex: "#4ECDC4"),
        HabitColor(name: "Emerald", hex: "#2ECC71"),
        HabitColor(name: "Amber", hex: "#F39C12"),
        HabitColor(name: "Lavender", hex: "#9B59B6"),
        HabitColor(name: "Rose", hex: "#E91E63"),
        HabitColor(name: "Teal", hex: "#00BCD4"),
        HabitColor(name: "Indigo", hex: "#5C6BC0"),
        HabitColor(name: "Mint", hex: "#26A69A"),
        HabitColor(name: "Sunset", hex: "#FF7043"),
        HabitColor(name: "Berry", hex: "#AB47BC"),
        HabitColor(name: "Slate", hex: "#607D8B"),
    ]
}

// MARK: - Color Hex Extension

extension Color {
    /// Creates a Color from a hex string (e.g. "#FF6B6B" or "FF6B6B").
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b: Double
        switch hex.count {
        case 6: // RGB
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
        case 8: // ARGB
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
        default:
            r = 0.5; g = 0.5; b = 0.5
        }

        self.init(red: r, green: g, blue: b)
    }
}

/// Popular SF Symbols suitable for habits.
struct HabitIcon {
    static let icons: [String] = [
        "circle.fill",
        "star.fill",
        "heart.fill",
        "bolt.fill",
        "flame.fill",
        "drop.fill",
        "leaf.fill",
        "book.fill",
        "figure.run",
        "dumbbell.fill",
        "moon.fill",
        "sun.max.fill",
        "cup.and.saucer.fill",
        "pencil.and.outline",
        "brain.head.profile.fill",
        "music.note",
        "paintbrush.fill",
        "gamecontroller.fill",
        "bicycle",
        "bed.double.fill",
    ]
}
