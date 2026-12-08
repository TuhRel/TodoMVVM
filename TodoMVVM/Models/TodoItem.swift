// TodoItem.swift
// The Model: one task in the to-do list. Plain data only, with no user interface code.

import Foundation

/// How important a task is. Added for extra credit (task priority levels).
enum Priority: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: Self { self }

    /// The name shown for this priority, such as "High".
    var name: String { rawValue.capitalized }
}

/// One task in the to-do list.
struct TodoItem: Identifiable, Codable, Equatable {
    /// A unique ID, so SwiftUI can tell tasks apart even when two have the same title.
    let id: UUID
    var title: String
    var description: String
    var isCompleted: Bool
    var priority: Priority

    init(id: UUID = UUID(),
         title: String,
         description: String = "",
         isCompleted: Bool = false,
         priority: Priority = .medium) {
        self.id = id
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
        self.priority = priority
    }
}
