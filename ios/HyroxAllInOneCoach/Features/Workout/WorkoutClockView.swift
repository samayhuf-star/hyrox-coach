import SwiftUI

/// The big readout. Timed steps show the time left; reps and distance steps show the target,
/// with the step's elapsed time underneath. Tabular digits so nothing jumps while counting.
struct WorkoutClockView: View {
    let session: ActiveSession
    let current: ExpandedStep
    let units: UnitSystem
    let tone: TrainingTone
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var clockSize = 128.0
    private var timed: Bool { current.step.targetKind == .time }
    private var numberColor: Color {
        switch tone {
        case .rest: TrainingTheme.rest
        case .neutral: TrainingTheme.secondary
        default: TrainingTheme.primary
        }
    }
    private var barColor: Color { tone == .rest ? TrainingTheme.rest : (tone == .neutral ? TrainingTheme.secondary : TrainingTheme.accent) }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { context in
            let elapsed = session.stepElapsed(at: context.date)
            VStack(alignment: .leading, spacing: 14) {
                if timed { timedReadout(elapsed: elapsed) } else { manualReadout(elapsed: elapsed) }
                HStack {
                    Label("Session \(TrainingFormat.clock(session.totalElapsed(at: context.date)))", systemImage: "clock")
                        .font(.subheadline.monospacedDigit().weight(.semibold)).foregroundStyle(TrainingTheme.secondary)
                    Spacer()
                    Text(timed ? "Advances automatically" : "Tap Done when finished")
                        .font(.caption.weight(.semibold)).foregroundStyle(TrainingTheme.secondary)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: TrainingLayout.heroRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: TrainingLayout.heroRadius, style: .continuous)
                .strokeBorder(tone == .neutral ? TrainingTheme.border : barColor.opacity(0.55), lineWidth: 1.5))
        }
    }

    private func timedReadout(elapsed: Double) -> some View {
        let remaining = max(0, current.step.target - elapsed)
        let fraction = 1 - max(0, min(1, remaining / max(1, current.step.target)))
        return VStack(alignment: .leading, spacing: 10) {
            Eyebrow(text: tone == .neutral ? "Paused · time left" : (current.phase == .rest ? "Rest · time left" : "Time left"),
                    color: barColor)
            Text(TrainingFormat.clock(remaining))
                .font(.trainingNumber(clockSize))
                .foregroundStyle(numberColor)
                .minimumScaleFactor(0.4).lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentTransition(.numericText(countsDown: true))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: Int(remaining))
                .accessibilityLabel(current.phase == .rest ? "Rest time remaining" : "Time remaining")
                .accessibilityValue(TrainingFormat.clock(remaining))
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(TrainingTheme.inset)
                    Capsule().fill(barColor).frame(width: geometry.size.width * fraction)
                        .animation(reduceMotion ? nil : .linear(duration: 0.5), value: fraction)
                }
            }
            .frame(height: 10)
            .accessibilityHidden(true)
        }
    }

    private func manualReadout(elapsed: Double) -> some View {
        let target = targetParts
        return VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: tone == .neutral ? "Paused · target" : "Target", color: barColor)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(target.value)
                    .font(.trainingNumber(clockSize))
                    .foregroundStyle(numberColor)
                    .minimumScaleFactor(0.4).lineLimit(1)
                Text(target.unit)
                    .font(.trainingDisplay(.title)).foregroundStyle(barColor)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Target \(current.step.targetText(units: units))")
            if let load = target.load {
                Label(load, systemImage: "scalemass.fill").font(.title3.weight(.bold)).foregroundStyle(TrainingTheme.primary)
            }
            HStack(spacing: 8) {
                Text("STEP TIME").font(.caption.weight(.heavy)).tracking(1).foregroundStyle(TrainingTheme.secondary)
                Text(TrainingFormat.clock(elapsed)).font(.trainingNumber(28, relativeTo: .title2))
                    .foregroundStyle(TrainingTheme.primary)
                    .contentTransition(.numericText())
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: Int(elapsed))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Step elapsed \(TrainingFormat.clock(elapsed))")
        }
    }

    private var targetParts: (value: String, unit: String, load: String?) {
        let step = current.step
        let load = step.loadKg > 0 ? "\(TrainingFormat.number(units.displayLoad(step.loadKg))) \(units.loadUnit)" : nil
        switch step.targetKind {
        case .repetitions: return (TrainingFormat.number(step.target), "REPS", load)
        case .distance: return (TrainingFormat.number(units.displayDistance(step.target)), units.distanceUnit.uppercased(), load)
        case .time: return (TrainingFormat.clock(step.target), "", load)
        }
    }
}
