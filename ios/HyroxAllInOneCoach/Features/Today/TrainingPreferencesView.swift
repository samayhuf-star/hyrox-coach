import SwiftUI

struct SessionHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    @State private var selected: SessionRecord?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    if repository.sessions.isEmpty {
                        ContentUnavailableView("A fresh start", systemImage: "checkmark.seal",
                                               description: Text("Your saved sessions will appear here."))
                    }
                    ForEach(repository.sessions) { record in
                        Button { selected = record } label: { SessionHistoryRow(record: record).trainingPanel(padding: 16) }
                            .buttonStyle(TrainingCardButtonStyle())
                    }
                }
                .padding(TrainingLayout.gutter)
                .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
            }
            .navigationTitle("Your sessions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .sheet(item: $selected) { record in
                WorkoutSummaryView(repository: repository, engine: engine, record: record, isNew: false)
            }
            .trainingScreen()
        }
    }
}
