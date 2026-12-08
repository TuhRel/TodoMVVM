// TodoListView.swift
// The main screen. It creates the ViewModel (@StateObject), shows the summary, the form for
// a new task and the list of tasks (each one drawn by the reusable TodoRowView). Every button calls the ViewModel; no task logic lives here.

import SwiftUI

struct TodoListView: View {
    @StateObject private var viewModel = TodoViewModel()
    @FocusState private var focusedField: Field?

    private enum Field {
        case title, description
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("Task name", text: $viewModel.newTitle)
                        .focused($focusedField, equals: .title)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .description }
                        .accessibilityIdentifier("titleField")

                    TextField("Description", text: $viewModel.newDescription)
                        .focused($focusedField, equals: .description)
                        .submitLabel(.done)
                        .onSubmit { focusedField = nil }
                        .accessibilityIdentifier("descriptionField")

                    Picker("Priority", selection: $viewModel.newPriority) {
                        ForEach(Priority.allCases) { priority in
                            Text(priority.name).tag(priority)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("priorityPicker")

                    Button {
                        viewModel.addTaskFromInput()
                        focusedField = nil
                    } label: {
                        Label("Add Task", systemImage: "plus.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!viewModel.canAddTask(title: viewModel.newTitle))
                    .accessibilityIdentifier("addTaskButton")
                } header: {
                    Text("New Task")
                } footer: {
                    Text("A task needs a name before it can be added.")
                }

                Section("Tasks") {
                    if viewModel.items.isEmpty {
                        Text("No tasks yet. Add one above.")
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("emptyState")
                    } else {
                        ForEach(viewModel.items) { item in
                            TodoRowView(item: item) {
                                viewModel.toggleCompletion(of: item)
                            }
                        }
                        .onDelete { offsets in
                            viewModel.deleteTasks(at: offsets)
                        }
                    }
                }
            }
            // The summary stays pinned above the list, so the counts are always visible.
            .safeAreaInset(edge: .top, spacing: 0) {
                TodoSummaryView(viewModel: viewModel)
                    .padding(.horizontal, Theme.spacing + 8)
                    .padding(.vertical, Theme.smallSpacing)
                    .background(.bar)
            }
            .navigationTitle("To-Do List")
            // A large title would sit behind the pinned summary, so use the compact one.
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                        .accessibilityIdentifier("keyboardDone")
                }
            }
            .animation(.default, value: viewModel.items)
        }
        .tint(Theme.accent)
    }
}

#Preview {
    TodoListView()
}
