// Theme.swift
// The colors, fonts and spacing every screen uses, kept in one place so they stay consistent.

import SwiftUI

enum Theme {
    // MARK: Colors

    /// Buttons, the progress bar and other highlights.
    static let accent = Color.indigo
    /// The checkmark on a completed task.
    static let done = Color.green

    /// The color of each priority's tag.
    static func color(for priority: Priority) -> Color {
        switch priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .teal
        }
    }

    // MARK: Fonts

    static let taskTitle = Font.headline
    static let taskDetail = Font.subheadline
    static let tag = Font.caption.weight(.semibold)
    static let statNumber = Font.title2.weight(.bold)
    static let statLabel = Font.caption

    // MARK: Spacing

    static let spacing: CGFloat = 12
    static let smallSpacing: CGFloat = 4
}
