import ActivityKit
import SwiftUI
import WidgetKit

struct WorkoutLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            let accent = Color(red: 0.96, green: 0.82, blue: 0)
            VStack(alignment: .leading, spacing: 8) {
                Text(context.attributes.workoutTitle)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(accent)
                Text(context.state.stepTitle.uppercased())
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                HStack {
                    Text(TrainingWidgetClock.format(context.state.elapsedSeconds))
                        .font(.title3.monospacedDigit().weight(.semibold))
                    Spacer()
                    Text("Step \(context.state.stepIndex + 1)/\(context.state.stepCount)")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
                if let next = context.state.nextTitle {
                    Text("Next: \(next)")
                        .font(.caption)
                        .foregroundStyle(.gray)
                        .lineLimit(1)
                }
                if context.state.isPaused {
                    Text("Paused")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(accent)
                }
            }
            .padding()
            .activityBackgroundTint(.black)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(TrainingWidgetClock.format(context.state.elapsedSeconds))
                        .monospacedDigit()
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.stepIndex + 1)/\(context.state.stepCount)")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.stepTitle)
                        .lineLimit(1)
                }
            } compactLeading: {
                Text(TrainingWidgetClock.format(context.state.elapsedSeconds))
                    .monospacedDigit()
            } compactTrailing: {
                Text("\(context.state.stepIndex + 1)")
            } minimal: {
                Image(systemName: "figure.run")
            }
        }
    }
}

enum TrainingWidgetClock {
    static func format(_ seconds: Int) -> String {
        let total = max(0, seconds)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}