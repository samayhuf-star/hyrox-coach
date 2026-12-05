import SwiftUI

struct PersonalRecordsView: View {
    @Environment(\.dismiss) private var dismiss
    let repository: TrainingRepository
    private var records: PersonalRecordsSnapshot {
        PersonalRecords.snapshot(sessions: repository.sessions, units: repository.preferences.units)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    SectionHeading(title: "Personal records", subtitle: "From logged sets and race rehearsals on this iPhone.")
                    if let race = records.raceRehearsalBest { recordCard(race, highlight: true) }
                    if records.stationBests.isEmpty && records.raceRehearsalBest == nil {
                        Text("Complete workout steps to set station bests. Finish a race rehearsal for your best time.")
                            .font(.body).foregroundStyle(TrainingTheme.secondary).trainingPanel()
                    } else {
                        ForEach(records.stationBests) { recordCard($0, highlight: false) }
                    }
                }
                .padding(20).frame(maxWidth: 640).frame(maxWidth: .infinity)
            }
            .background { TrainingBackdrop() }
            .navigationTitle("Your PRs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .trainingScreen()
            .accessibilityIdentifier("screen.personalRecords")
        }
    }

    private func recordCard(_ row: PersonalRecordRow, highlight: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(row.title).font(.headline)
                Text(row.recordedAt, format: .dateTime.month(.abbreviated).day())
                    .font(.caption).foregroundStyle(TrainingTheme.secondary)
            }
            Spacer()
            Text(row.value).font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(highlight ? TrainingTheme.accent : TrainingTheme.primary)
        }
        .trainingPanel(padding: 16)
    }
}