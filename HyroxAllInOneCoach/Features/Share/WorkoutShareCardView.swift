import SwiftUI
import UIKit

struct WorkoutShareCardView: View {
    let record: SessionRecord
    let journey: TrainingJourney
    let newPREmblems: [String]

    var body: some View {
        ZStack {
            Color.black
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("SUREFIT HYROX")
                        .font(.caption.weight(.bold))
                        .tracking(2)
                        .foregroundStyle(TrainingTheme.accent)
                    Spacer()
                    if !newPREmblems.isEmpty {
                        Text("NEW PR")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(TrainingTheme.accent, in: Capsule())
                            .foregroundStyle(TrainingTheme.onAccent)
                    }
                }
                Text(record.workout.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                    .textCase(.uppercase)
                Text(TrainingFormat.clock(record.durationSeconds))
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(TrainingTheme.accent)
                HStack(spacing: 16) {
                    stat("Steps", "\(record.completedCount)")
                    stat("Level", record.workout.level.title)
                }
                if let focus = journey.focusStation {
                    Text("Focus: \(focus.title)")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                }
                Spacer(minLength: 0)
                Text(record.startedAt, format: .dateTime.month().day().year())
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            .padding(24)
        }
        .frame(width: 360, height: 480)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .accessibilityIdentifier("workout.shareCard")
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(.gray)
            Text(value).font(.headline).foregroundStyle(.white)
        }
    }
}

enum WorkoutShareRenderer {
    @MainActor
    static func image(record: SessionRecord, journey: TrainingJourney, newPRs: [String]) -> UIImage? {
        let view = WorkoutShareCardView(record: record, journey: journey, newPREmblems: newPRs)
        let renderer = ImageRenderer(content: view)
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }
}