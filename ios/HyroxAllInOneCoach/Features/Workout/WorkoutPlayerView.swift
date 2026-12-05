import SwiftUI
import UIKit

/// Full-screen workout player. Built to be read mid-set: huge clock or target, the station name in
/// big type, next-up always visible, and large controls. Rest looks different from work.
struct WorkoutPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    @State private var confirmEnd = false
    @State private var showingActuals = false
    @State private var guide: Exercise?

    /// True while a workout is running (no summary yet), which is when the screen should stay awake.
    private var isTraining: Bool { engine.active?.summary == nil }
    private func keepAwake(_ on: Bool) { UIApplication.shared.isIdleTimerDisabled = on }
    private var units: UnitSystem { repository.preferences.units }

    @ViewBuilder private var content: some View {
        if let record = engine.active?.summary {
            WorkoutSummaryView(repository: repository, engine: engine, record: record, isNew: true)
                .id(record.id)
        } else if let session = engine.active, let current = session.current {
            player(session: session, current: current).trainingScreen()
        } else {
            ContentUnavailableView("You’re all set", systemImage: "checkmark.circle")
                .onAppear { dismiss() }
                .trainingScreen()
        }
    }

    var body: some View {
        content
            .interactiveDismissDisabled()
            .sheet(item: $guide) { exercise in ExerciseGuideView(exercise: exercise, sessionPaused: true) }
            .onAppear { keepAwake(isTraining) }
            .onDisappear { keepAwake(false) }
            .onChange(of: isTraining) { _, training in keepAwake(training) }
            .onChange(of: scenePhase) { _, phase in keepAwake(phase == .active && isTraining) }
    }

    // MARK: Player

    private func tone(_ session: ActiveSession, _ current: ExpandedStep) -> TrainingTone {
        if session.isPaused { return .neutral }
        return current.phase == .rest ? .rest : .gold
    }

    private func player(session: ActiveSession, current: ExpandedStep) -> some View {
        let tone = tone(session, current)
        return VStack(spacing: 0) {
            topBar(session: session, current: current)
            progress(session).padding(.horizontal, TrainingLayout.gutter).padding(.bottom, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    currentInstruction(session: session, current: current, tone: tone)
                        .id(current.id)
                        .transition(reduceMotion ? AnyTransition.opacity : AnyTransition.offset(y: 10).combined(with: .opacity))
                        .animation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.9), value: current.id)
                    WorkoutClockView(session: session, current: current, units: units, tone: tone)
                    if session.autoPaused == true {
                        Label("Paused for you after a long break on this step. Tap Resume when you’re ready; the extra time wasn’t counted.",
                              systemImage: "pause.circle")
                            .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                            .trainingPanel(padding: 14)
                    }
                    if current.step.targetKind != .time || current.step.loadKg > 0 {
                        Button { showingActuals = true } label: {
                            Label("Log actual distance, reps or load", systemImage: "square.and.pencil")
                        }
                        .buttonStyle(TrainingButtonStyle(.secondary, height: 50))
                    }
                    ExerciseDemoPlayer(exercise: current.step.exercise, autoplay: guide == nil) {
                        openGuide()
                    }
                    .id("demo-\(current.id)")
                    movementGuidance(current)
                    if let error = repository.storageError {
                        Label(error, systemImage: "exclamationmark.triangle").font(.body).foregroundStyle(TrainingTheme.danger)
                    }
                    Text("Your session is saved as you go. Minimizing keeps the timer running unless you pause it.")
                        .font(.footnote).foregroundStyle(TrainingTheme.secondary)
                }
                .padding(.horizontal, TrainingLayout.gutter).padding(.top, 8).padding(.bottom, 16)
                .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { controls(session: session, current: current) }
        .background { PlayerBackdrop(tone: tone) }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: tone == .rest)
        .confirmationDialog("Finish this workout early?", isPresented: $confirmEnd, titleVisibility: .visible) {
            Button("Finish & review", action: engine.endEarly)
            Button("Keep training", role: .cancel) {}
        } message: { Text("Review and save the work you’ve done. Any unfinished steps stay clearly marked.") }
        .sheet(isPresented: $showingActuals) {
            ActualTargetEditorView(engine: engine, step: current.step, units: units,
                                   actualTarget: session.actualTarget, actualLoadKg: session.actualLoadKg)
        }
    }

    private func topBar(session: ActiveSession, current: ExpandedStep) -> some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.down").font(.body.weight(.bold))
                    .frame(width: 48, height: 48)
                    .background(TrainingTheme.surface, in: Circle())
                    .overlay(Circle().strokeBorder(TrainingTheme.border))
            }
            .buttonStyle(TrainingCardButtonStyle())
            .accessibilityLabel("Minimize workout")
            .accessibilityHint("Returns to the app. The timer keeps running unless paused.")
            Spacer(minLength: 4)
            VStack(spacing: 1) {
                Text("STEP \(session.cursor + 1) / \(session.steps.count)")
                    .font(.trainingNumber(20, relativeTo: .headline))
                if let round = current.round {
                    Text("Round \(round) of \(session.workout.rounds)").font(.caption.weight(.semibold))
                        .foregroundStyle(TrainingTheme.secondary)
                } else {
                    Text(current.phase.title).font(.caption.weight(.semibold)).foregroundStyle(TrainingTheme.secondary)
                }
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 4)
            Button { confirmEnd = true } label: {
                Label("End", systemImage: "xmark").font(.subheadline.weight(.heavy)).textCase(.uppercase)
                    .padding(.horizontal, 16).frame(minHeight: 48)
                    .foregroundStyle(TrainingTheme.danger)
                    .background(TrainingTheme.danger.opacity(0.12), in: Capsule())
                    .overlay(Capsule().strokeBorder(TrainingTheme.danger.opacity(0.5)))
            }
            .buttonStyle(TrainingCardButtonStyle())
            .accessibilityLabel("End workout early")
        }
        .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 10)
    }

    private func progress(_ session: ActiveSession) -> some View {
        HStack(spacing: session.steps.count > 40 ? 1.5 : 3) {
            ForEach(0..<max(1, session.steps.count), id: \.self) { index in
                Capsule().fill(segmentColor(index, session: session)).frame(height: 6)
            }
        }
        .animation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.85), value: session.cursor)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Workout progress")
        .accessibilityValue("\(session.cursor) of \(session.steps.count) steps recorded")
    }
    /// Completed steps lime, skipped grey, current gold (or cool when resting), upcoming muted.
    private func segmentColor(_ index: Int, session: ActiveSession) -> Color {
        if index < session.cursor {
            let skipped = session.results.indices.contains(index) && session.results[index].status == .skipped
            return skipped ? TrainingTheme.secondary.opacity(0.5) : TrainingTheme.success
        }
        if index == session.cursor {
            return session.steps[index].phase == .rest ? TrainingTheme.rest : TrainingTheme.accent
        }
        return TrainingTheme.border
    }

    private func currentInstruction(session: ActiveSession, current: ExpandedStep, tone: TrainingTone) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                StatusPill(text: session.isPaused ? "Paused" : phaseLabel(current), symbol: phaseSymbol(session, current), tone: tone)
                if let original = current.step.substitutionFor {
                    StatusPill(text: "Alt for \(original)", symbol: "arrow.triangle.swap", tone: .neutral)
                }
            }
            Text(current.step.title)
                .font(.trainingDisplay(.largeTitle)).textCase(.uppercase).tracking(-0.8)
                .lineLimit(2).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .top, spacing: 12) {
                Text(cueLine(current.step.exercise)).font(.body).foregroundStyle(TrainingTheme.secondary)
                    .lineLimit(3).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button(action: openGuide) {
                    Label("Demo", systemImage: "play.rectangle.fill").font(.subheadline.weight(.bold))
                        .padding(.horizontal, 14).frame(minHeight: 44)
                        .foregroundStyle(TrainingTheme.accent)
                        .background(TrainingTheme.accentSoft, in: Capsule())
                }
                .buttonStyle(TrainingCardButtonStyle())
                .accessibilityLabel("Watch demo")
                .accessibilityHint("Pauses the workout and opens the movement guide.")
            }
        }
    }
    private func phaseLabel(_ current: ExpandedStep) -> String {
        switch current.phase {
        case .work: "Work"
        case .rest: "Rest"
        case .warmup: "Warm-up"
        case .cooldown: "Cool down"
        }
    }
    private func phaseSymbol(_ session: ActiveSession, _ current: ExpandedStep) -> String {
        if session.isPaused { return "pause.fill" }
        switch current.phase {
        case .rest: return "wind"
        case .work: return "bolt.fill"
        case .warmup: return "flame"
        case .cooldown: return "leaf.fill"
        }
    }
    /// First sentence of the cue: short enough to read between reps.
    private func cueLine(_ exercise: Exercise) -> String {
        let cue = exercise.cues
        guard let end = cue.firstIndex(of: ".") else { return cue }
        return String(cue[...end])
    }

    private func movementGuidance(_ current: ExpandedStep) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("How to move", systemImage: "figure.mind.and.body").font(.headline)
            Text(current.step.exercise.cues).font(.body).foregroundStyle(TrainingTheme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if let original = current.step.substitutionFor {
                Text("Training alternative to \(original.lowercased()), not an official race movement.")
                    .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .trainingPanel()
    }

    // MARK: Controls

    private func controls(session: ActiveSession, current: ExpandedStep) -> some View {
        VStack(spacing: 10) {
            NextUpPanel(session: session, units: units)
            Button {
                if session.isPaused || current.step.targetKind == .time { engine.togglePause() }
                else { engine.advance() }
            } label: {
                Label(primaryTitle(session, current: current), systemImage: primarySymbol(session, current: current))
                    .font(.trainingDisplay(.title2))
            }
            .buttonStyle(PlayerPrimaryButtonStyle(rest: current.phase == .rest && !session.isPaused))
            .accessibilityIdentifier("player-primary-action")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { secondaryControls(session: session, current: current) }
                VStack(spacing: 8) { secondaryControls(session: session, current: current) }
            }
        }
        .padding(.horizontal, TrainingLayout.gutter).padding(.top, 12).padding(.bottom, 8)
        .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
        .background(TrainingTheme.background.opacity(0.97))
        .overlay(alignment: .top) { Rectangle().fill(TrainingTheme.border).frame(height: 1) }
    }
    @ViewBuilder private func secondaryControls(session: ActiveSession, current: ExpandedStep) -> some View {
        if current.step.targetKind != .time, !session.isPaused {
            PlayerTile(title: "Pause", symbol: "pause.fill", action: engine.togglePause)
        }
        PlayerTile(title: "Skip", symbol: "forward.end.fill") { engine.advance(skipped: true) }
            .accessibilityHint("Marks this step skipped and moves on.")
        if !session.results.isEmpty {
            PlayerTile(title: "Undo", symbol: "arrow.uturn.backward", action: engine.undo)
                .accessibilityHint("Returns to the previous step, pauses and restarts its timer.")
        }
    }
    private func primaryTitle(_ session: ActiveSession, current: ExpandedStep) -> String {
        if session.isPaused { return "Resume" }
        return current.step.targetKind == .time ? "Pause" : "Done · Next"
    }
    private func primarySymbol(_ session: ActiveSession, current: ExpandedStep) -> String {
        if session.isPaused { return "play.fill" }
        return current.step.targetKind == .time ? "pause.fill" : "checkmark"
    }
    private func openGuide() {
        if engine.active?.runningSince != nil { engine.togglePause() }
        guide = engine.active?.current?.step.exercise
    }
}

/// What's next, pinned above the controls so it's always visible.
private struct NextUpPanel: View {
    let session: ActiveSession
    let units: UnitSystem
    var body: some View {
        let nextIndex = session.cursor + 1
        HStack(spacing: 12) {
            if session.steps.indices.contains(nextIndex) {
                let next = session.steps[nextIndex]
                ExerciseDemoThumbnail(exercise: next.step.exercise, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(next.phase == .rest ? "NEXT · REST" : "NEXT").font(.caption2.weight(.heavy)).tracking(1.2)
                        .foregroundStyle(next.phase == .rest ? TrainingTheme.rest : TrainingTheme.accent)
                    Text(next.step.title).font(.headline).lineLimit(1)
                    Text(next.step.targetText(units: units)).font(.subheadline.monospacedDigit())
                        .foregroundStyle(TrainingTheme.secondary).lineLimit(1)
                }
            } else {
                SymbolTile(symbol: "flag.checkered", tone: .success, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text("NEXT").font(.caption2.weight(.heavy)).tracking(1.2).foregroundStyle(TrainingTheme.success)
                    Text("Finish line: your summary").font(.headline)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(TrainingTheme.border))
        .accessibilityElement(children: .combine)
    }
}

/// Giant primary control: gold for work, cool for rest.
private struct PlayerPrimaryButtonStyle: ButtonStyle {
    let rest: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textCase(.uppercase)
            .frame(maxWidth: .infinity, minHeight: 72)
            .foregroundStyle(TrainingTheme.onAccent)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(rest ? AnyShapeStyle(Color(hex: 0x5AC8FA)) : AnyShapeStyle(TrainingTheme.actionGradient))
            }
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

/// Large secondary control tile: icon over label, 64 pt tall.
private struct PlayerTile: View {
    let title: String
    let symbol: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.title3.weight(.bold))
                Text(title).font(.caption.weight(.heavy)).textCase(.uppercase).tracking(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .foregroundStyle(TrainingTheme.primary)
            .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(TrainingTheme.border, lineWidth: 1.5))
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityLabel(title)
    }
}

/// Black backdrop with a glow in the phase colour: warm for work, cool for rest, none when paused.
private struct PlayerBackdrop: View {
    let tone: TrainingTone
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        TrainingTheme.background
            .overlay(alignment: .top) {
                RadialGradient(colors: [glow.opacity(colorScheme == .dark ? 0.22 : 0.18), .clear],
                               center: .top, startRadius: 0, endRadius: 480)
                    .frame(height: 520)
            }
            .ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
    }
    private var glow: Color {
        switch tone {
        case .rest: Color(hex: 0x5AC8FA)
        case .neutral: .clear
        default: TrainingTheme.goldFill
        }
    }
}
