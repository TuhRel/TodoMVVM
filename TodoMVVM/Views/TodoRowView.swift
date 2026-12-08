// TodoRowView.swift
// A reusable row that shows one task. TodoListView uses it for every task in the list.
// It only displays the task it is given and reports taps; it never changes data itself.

import SwiftUI

struct TodoRowView: View {
    let item: TodoItem
    /// Called when the user taps the checkmark. The list passes in a ViewModel call.
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.spacing) {
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(item.isCompleted ? Theme.done : Color.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("toggle-\(item.title)")
            .accessibilityLabel(item.isCompleted ? "Mark \(item.title) as incomplete"
                                                 : "Mark \(item.title) as completed")
            .accessibilityValue(item.isCompleted ? "Completed" : "Not completed")

            VStack(alignment: .leading, spacing: Theme.smallSpacing) {
                HStack(alignment: .firstTextBaseline) {
                    Text(item.title)
                        .font(Theme.taskTitle)
                        .strikethrough(item.isCompleted)
                        .foregroundStyle(item.isCompleted ? Color.secondary : Color.primary)
                    Spacer(minLength: Theme.smallSpacing)
                    PriorityTag(priority: item.priority)
                }
                if !item.description.isEmpty {
                    Text(item.description)
                        .font(Theme.taskDetail)
                        .foregroundStyle(.secondary)
                        .strikethrough(item.isCompleted)
                }
            }
        }
        .padding(.vertical, Theme.smallSpacing)
        .opacity(item.isCompleted ? 0.6 : 1)
        .animation(.easeInOut(duration: 0.2), value: item.isCompleted)
    }
}

/// A small colored label showing a task's priority.
struct PriorityTag: View {
    let priority: Priority

    var body: some View {
        Text(priority.name)
            .font(Theme.tag)
            .foregroundStyle(Theme.color(for: priority))
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(Theme.color(for: priority).opacity(0.15), in: Capsule())
            .accessibilityLabel("\(priority.name) priority")
    }
}

#Preview {
    List {
        TodoRowView(item: TodoItem(title: "Finish iOS homework",
                                   description: "MVVM to-do app", priority: .high)) {}
        TodoRowView(item: TodoItem(title: "Buy groceries", description: "Milk, eggs, bread",
                                   isCompleted: true)) {}
        TodoRowView(item: TodoItem(title: "Call the dentist", priority: .low)) {}
    }
}
