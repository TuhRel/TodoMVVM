// TodoMVVMApp.swift
// The app's starting point. It opens the to-do list screen.

import SwiftUI

@main
struct TodoMVVMApp: App {
    var body: some Scene {
        WindowGroup {
            TodoListView()
        }
    }
}
