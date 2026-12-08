# To-Do List (MVVM)

A SwiftUI to-do list app built with the Model-View-ViewModel (MVVM) pattern.
Week 5 homework for iOS Development, Keiser University, by Tony Johnson.

## Features

- Add a task with a name, a description and a priority (Low, Medium or High)
- Tasks with an empty name can't be added
- Tap the circle to mark a task completed, and tap again to mark it incomplete
- Swipe left to delete a task
- A summary at the top shows the total, completed and remaining tasks and a progress bar
- Tasks are saved on the device and are still there after the app is closed

Extra credit: task priority levels, and saving tasks locally.

## Project structure

```
TodoMVVM/
  TodoMVVMApp.swift            app entry point, opens TodoListView
  Models/
    TodoItem.swift             the Model: one task (UUID, title, description, isCompleted, priority)
  ViewModels/
    TodoViewModel.swift        the ViewModel: ObservableObject with @Published tasks and every rule
  Views/
    TodoListView.swift         main screen; creates the ViewModel with @StateObject
    TodoRowView.swift          reusable row used for every task
    TodoSummaryView.swift      counts and progress; receives the ViewModel with @ObservedObject
    Theme.swift                shared colors, fonts and spacing
  Services/
    TodoStorage.swift          saves and loads the tasks as JSON (used by the ViewModel)
TodoMVVMUITests/               simulator tests for every scenario in the assignment
LogicTests/main.swift          tests for the Model, ViewModel and saving, without any UI
```

## Running it

Open `TodoMVVM.xcodeproj` in Xcode 16 or later and run the **TodoMVVM** scheme on an
iPhone simulator (iOS 17 or later). `Product > Test` runs the simulator tests.

The logic tests run from the Terminal:

```
swiftc TodoMVVM/Models/TodoItem.swift TodoMVVM/Services/TodoStorage.swift \
  TodoMVVM/ViewModels/TodoViewModel.swift LogicTests/main.swift -o LogicTests.out
./LogicTests.out
```

Every push is built and tested on a cloud Mac by GitHub Actions (`.github/workflows/ios.yml`),
which also saves screenshots and a demo video.
