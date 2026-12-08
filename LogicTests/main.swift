// main.swift (LogicTests)
// Tests the Model, ViewModel and storage without any user interface.
// Build and run on a Mac with:
//   swiftc TodoMVVM/Models/TodoItem.swift TodoMVVM/Services/TodoStorage.swift \
//     TodoMVVM/ViewModels/TodoViewModel.swift LogicTests/main.swift -o LogicTests.out
//   ./LogicTests.out

import Foundation

var passed = 0
var failed = 0

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    if condition {
        passed += 1
    } else {
        failed += 1
        print("FAIL (line \(line)): \(name)")
    }
}

/// A ViewModel that saves to its own new file in the temp folder.
func makeViewModel(file: URL = newFile()) -> TodoViewModel {
    TodoViewModel(storage: TodoStorage(fileURL: file))
}

func newFile() -> URL {
    FileManager.default.temporaryDirectory
        .appendingPathComponent("todo-tests-\(UUID().uuidString).json")
}

// MARK: Model

do {
    let a = TodoItem(title: "Read", description: "Chapter 5")
    let b = TodoItem(title: "Read", description: "Chapter 5")
    check(a.id != b.id, "every task gets its own UUID")
    check(a.title == "Read" && a.description == "Chapter 5", "title and description are stored")
    check(a.isCompleted == false, "a new task starts incomplete")
    check(a.priority == .medium, "a new task defaults to medium priority")
    check(Priority.allCases.map { $0.name } == ["Low", "Medium", "High"], "priority names")
}

// MARK: Adding (brief: add a new task / add an empty task / add multiple tasks)

do {
    let vm = makeViewModel()
    check(vm.items.isEmpty, "a new list is empty")

    check(vm.addTask(title: "Buy milk", description: "2 percent"), "addTask returns true")
    check(vm.items.count == 1, "task appears in the list")
    check(vm.items[0].title == "Buy milk" && vm.items[0].description == "2 percent",
          "added task keeps its title and description")

    check(vm.addTask(title: "", description: "no title") == false, "empty title is refused")
    check(vm.addTask(title: "   \n ", description: "") == false, "spaces-only title is refused")
    check(vm.items.count == 1, "refused tasks are not added")
    check(vm.canAddTask(title: "") == false && vm.canAddTask(title: "  ") == false,
          "canAddTask is false for blank titles")
    check(vm.canAddTask(title: " a "), "canAddTask is true for a real title")

    check(vm.addTask(title: "  Walk dog  ", description: "  park "), "padded title is accepted")
    check(vm.items.last?.title == "Walk dog" && vm.items.last?.description == "park",
          "spaces are trimmed from title and description")

    vm.addTask(title: "Study", description: "", priority: .high)
    check(vm.items.map { $0.title } == ["Buy milk", "Walk dog", "Study"],
          "multiple tasks all appear, in the order added")
    check(vm.items[2].priority == .high, "priority is stored")
    check(vm.totalTaskCount() == 3, "total count")
}

// MARK: Adding from the text fields

do {
    let vm = makeViewModel()
    vm.newTitle = "Call mom"
    vm.newDescription = "Sunday"
    vm.newPriority = .low
    vm.addTaskFromInput()
    check(vm.items.count == 1 && vm.items[0].title == "Call mom", "typed task is added")
    check(vm.items[0].description == "Sunday" && vm.items[0].priority == .low,
          "typed description and priority are used")
    check(vm.newTitle.isEmpty && vm.newDescription.isEmpty && vm.newPriority == .medium,
          "fields are cleared after adding")

    vm.newTitle = "  "
    vm.newDescription = "keep me"
    vm.addTaskFromInput()
    check(vm.items.count == 1, "blank typed title is not added")
    check(vm.newDescription == "keep me", "fields are kept when nothing is added")
}

// MARK: Completing (brief: mark completed / mark incomplete / completed count updates)

do {
    let vm = makeViewModel()
    vm.addTask(title: "A", description: "")
    vm.addTask(title: "B", description: "")
    vm.addTask(title: "C", description: "")
    check(vm.completedTaskCount() == 0, "nothing completed yet")
    check(vm.completionFraction() == 0, "fraction starts at 0")

    vm.toggleCompletion(of: vm.items[1])
    check(vm.items[1].isCompleted, "task is marked completed")
    check(!vm.items[0].isCompleted && !vm.items[2].isCompleted, "only that task changes")
    check(vm.completedTaskCount() == 1, "completed count updates")
    check(vm.remainingTaskCount() == 2, "remaining count updates")
    check(abs(vm.completionFraction() - 1.0 / 3.0) < 0.0001, "fraction is 1/3")

    vm.toggleCompletion(of: vm.items[1])
    check(!vm.items[1].isCompleted, "completed task goes back to incomplete")
    check(vm.completedTaskCount() == 0, "completed count goes back down")

    vm.toggleCompletion(of: vm.items[0])
    vm.toggleCompletion(of: vm.items[2])
    check(vm.completedTaskCount() == 2, "two completed")

    let gone = TodoItem(title: "Not in list")
    vm.toggleCompletion(of: gone)
    check(vm.completedTaskCount() == 2 && vm.items.count == 3,
          "toggling a task that isn't in the list changes nothing")
}

// MARK: Deleting (brief: delete a task)

do {
    let vm = makeViewModel()
    vm.addTask(title: "A", description: "")
    vm.addTask(title: "B", description: "")
    vm.addTask(title: "C", description: "")
    vm.addTask(title: "D", description: "")

    vm.deleteTask(vm.items[1])
    check(vm.items.map { $0.title } == ["A", "C", "D"], "deleteTask removes only that task")

    vm.deleteTasks(at: IndexSet([0, 2]))
    check(vm.items.map { $0.title } == ["C"], "deleteTasks(at:) removes those positions")

    vm.toggleCompletion(of: vm.items[0])
    check(vm.completedTaskCount() == 1, "one completed before delete")
    vm.deleteTask(vm.items[0])
    check(vm.items.isEmpty && vm.completedTaskCount() == 0, "counts update after delete")
    check(vm.completionFraction() == 0, "empty list fraction is 0, not a divide by zero")
}

// MARK: Saving (extra credit: tasks stay after closing the app)

do {
    let file = newFile()
    let first = makeViewModel(file: file)
    first.addTask(title: "Keep me", description: "saved", priority: .high)
    first.addTask(title: "Delete me", description: "")
    first.toggleCompletion(of: first.items[0])
    first.deleteTask(first.items[1])

    let reopened = makeViewModel(file: file)
    check(reopened.items == first.items, "a new ViewModel loads the saved tasks")
    check(reopened.items.count == 1 && reopened.items[0].isCompleted
          && reopened.items[0].priority == .high && reopened.items[0].description == "saved",
          "every field is saved")

    let empty = makeViewModel(file: newFile())
    check(empty.items.isEmpty, "no save file means an empty list")

    let broken = newFile()
    try? Data("not json".utf8).write(to: broken)
    check(makeViewModel(file: broken).items.isEmpty, "an unreadable file means an empty list")

    TodoStorage(fileURL: file).deleteFile()
    check(makeViewModel(file: file).items.isEmpty, "deleteFile removes the saved tasks")
}

print("\(passed) passed, \(failed) failed")
if failed > 0 { exit(1) }
