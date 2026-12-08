// TodoSummaryView.swift
// Shows how many tasks there are and how many are done. It receives the ViewModel that
// TodoListView already owns (@ObservedObject), so both views always show the same data.

import SwiftUI

struct TodoSummaryView: View {
    @ObservedObject var viewModel: TodoViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack(spacing: Theme.spacing) {
                stat("Total", viewModel.totalTaskCount(), id: "totalCount")
                stat("Completed", viewModel.completedTaskCount(), id: "completedCount")
                stat("Remaining", viewModel.remainingTaskCount(), id: "remainingCount")
            }
            ProgressView(value: viewModel.completionFraction())
                .tint(Theme.accent)
                .accessibilityLabel("Tasks completed")
                .accessibilityValue("\(viewModel.completedTaskCount()) of \(viewModel.totalTaskCount())")
        }
        .padding(.vertical, Theme.smallSpacing)
        .animation(.easeInOut(duration: 0.2), value: viewModel.completedTaskCount())
    }

    private func stat(_ label: String, _ value: Int, id: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(value)")
                .font(Theme.statNumber)
                .monospacedDigit()
                .contentTransition(.numericText())
                .accessibilityIdentifier(id)
            Text(label)
                .font(Theme.statLabel)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
