// TodoViewModel.swift
// The ViewModel: owns the list of tasks and all the rules for changing it.
// The Views only show what is here and call these functions when the user taps something.

import Foundation
import Combine

final class TodoViewModel: ObservableObject {
    /// Every task, in the order they were added. Views can read it but must use the
    /// functions below to change it. Each change is saved to the device.
    @Published private(set) var items: [TodoItem] {
        didSet { save() }
    }

    /// What the user has typed for the next task. The text fields are bound to these.
    @Published var newTitle = ""
    @Published var newDescription = ""
    @Published var newPriority: Priority = .medium

    private let storage: TodoStorage

    /// Loads any saved tasks. Tests pass in their own storage file.
    init(storage: TodoStorage = .standard()) {
        self.storage = storage
        self.items = storage.load()
    }

    // MARK: Adding

    /// True when the title has something other than spaces, so the task can be added.
    func canAddTask(title: String) -> Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Adds a task to the end of the list. Returns false, and adds nothing, if the title is empty.
    @discardableResult
    func addTask(title: String, description: String, priority: Priority = .medium) -> Bool {
        guard canAddTask(title: title) else { return false }
        let item = TodoItem(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            priority: priority)
        items.append(item)
        return true
    }

    /// Adds a task from what the user typed, then clears the fields for the next one.
    /// If the title is empty, nothing is added and the fields are left as they are.
    func addTaskFromInput() {
        guard addTask(title: newTitle, description: newDescription, priority: newPriority) else {
            return
        }
        newTitle = ""
        newDescription = ""
        newPriority = .medium
    }

    // MARK: Deleting

    /// Deletes one task.
    func deleteTask(_ item: TodoItem) {
        items.removeAll { $0.id == item.id }
    }

    /// Deletes the tasks at these positions in the list (used by swipe to delete).
    func deleteTasks(at offsets: IndexSet) {
        items = items.enumerated()
            .filter { !offsets.contains($0.offset) }
            .map { $0.element }
    }

    // MARK: Completing

    /// Marks a task as completed, or back to incomplete if it was already completed.
    func toggleCompletion(of item: TodoItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isCompleted.toggle()
    }

    // MARK: Counting

    /// How many tasks are in the list.
    func totalTaskCount() -> Int {
        items.count
    }

    /// How many tasks are marked as completed.
    func completedTaskCount() -> Int {
        items.filter { $0.isCompleted }.count
    }

    /// How many tasks are not completed yet.
    func remainingTaskCount() -> Int {
        totalTaskCount() - completedTaskCount()
    }

    /// The share of tasks that are completed, from 0 to 1. An empty list counts as 0.
    func completionFraction() -> Double {
        items.isEmpty ? 0 : Double(completedTaskCount()) / Double(totalTaskCount())
    }

    // MARK: Saving

    private func save() {
        do {
            try storage.save(items)
        } catch {
            // The list in memory is still correct; it just won't survive closing the app.
            print("Couldn't save tasks: \(error)")
        }
    }
}
