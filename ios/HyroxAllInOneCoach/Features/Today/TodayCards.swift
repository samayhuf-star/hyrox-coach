import SwiftUI

/// Hero card on Today: the next session with one big Start / Resume action.
struct NextSessionCard: View {
    let workout: WorkoutDefinition
    let active: ActiveSession?
    let units: UnitSystem
    let start: () -> Void
    let swap: () -> Void
    let adjust: () -> Void
    let shuffle: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private var displayed: WorkoutDefinition { active?.workout ?? workout }

    private var buttonTitle: String {
        if active?.summary != nil { return "Review & save" }
        return active == nil ? "Start session" : "Resume session"
    }
    private var buttonSymbol: String {
        if active?.summary != nil { return "checkmark" }
        return active == nil ? "play.fill" : "arrow.clockwise"
    }
    private var guidance: String {
        if active?.summary != nil { return "Your session is finished. Check it, then save it to your history." }
        if let active, let step = active.current?.step {
            return "Pick up at \(step.title) · \(step.targetText(units: units))"
        }
        if let step = displayed.expandedSteps.first?.step {
            return "Opens with \(step.title.lowercased()) · \(step.targetText(units: units))"
        }
        return "Your guided session is ready when you are."
    }
    private var status: (String, String, TrainingTone) {
        if active?.summary != nil { return ("Finished", "checkmark.circle.fill", .success) }
        if let active { return (active.isPaused ? "Paused" : "In progress", active.isPaused ? "pause.fill" : "bolt.fill", .gold) }
        return ("Next session", "bolt.fill", .gold)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                StatusPill(text: status.0, symbol: status.1, tone: status.2)
                Spacer(minLength: 6)
                Button(action: swap) {
                    Label("Swap", systemImage: "arrow.left.arrow.right")
                        .font(.subheadline.weight(.bold)).foregroundStyle(TrainingTheme.accent)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("Swap session")
                .accessibilityHint("Choose a different workout")
            }
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: displayed.family.category, color: TrainingTheme.accent)
                Text(displayed.title).trainingTitle()
                    .accessibilityAddTraits(.isHeader)
            }
            metrics
            StationMixChips(workout: displayed)
            WorkoutPhaseStrip(workout: displayed)
            VStack(alignment: .leading, spacing: 10) {
                Button(action: start) {
                    Label(buttonTitle, systemImage: buttonSymbol)
                }
                .buttonStyle(TrainingButtonStyle(.primary, height: 62))
                .accessibilityIdentifier("today-primary-action")
                .accessibilityHint(active == nil ? "Starts the workout and its first step timer." : "Opens your workout in progress.")
                Text(guidance).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            secondaryActions
        }
        .padding(20)
        .background { TrainingGlow() }
        .clipShape(RoundedRectangle(cornerRadius: TrainingLayout.heroRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: TrainingLayout.heroRadius, style: .continuous).strokeBorder(TrainingTheme.border))
        .shadow(color: TrainingTheme.shadow.opacity(0.18), radius: 20, y: 8)
    }

    private var metrics: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            BigStat(value: "\(displayed.estimatedMinutes)", label: "Minutes")
            BigStat(value: "\(displayed.rounds)", label: displayed.rounds == 1 ? "Round" : "Rounds")
            BigStat(value: "\(displayed.expandedSteps.count)", label: "Steps")
        }
    }

    private var secondaryActions: some View {
        HStack(spacing: 10) {
            if active == nil {
                quiet("Shuffle", symbol: "shuffle", action: shuffle)
                    .accessibilityHint("Picks a different starter without changing your saved edits.")
            }
            quiet("Adjust", symbol: "slider.horizontal.3", action: adjust)
        }
    }
    private func quiet(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol).font(.subheadline.weight(.bold))
                .frame(maxWidth: .infinity, minHeight: 46)
                .foregroundStyle(TrainingTheme.primary)
                .background(TrainingTheme.inset, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(TrainingTheme.border))
        }
        .buttonStyle(TrainingCardButtonStyle())
    }
}

/// The distinct movements in a session's main work, as small chips.
struct StationMixChips: View {
    let workout: WorkoutDefinition
    private var exercises: [Exercise] {
        var seen = Set<String>()
        return workout.main.compactMap { step in
            guard !step.isRest, seen.insert(step.exerciseID).inserted else { return nil }
            return step.exercise
        }
    }
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(exercises) { exercise in
                    Label(exercise.title, systemImage: exercise.symbol)
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .foregroundStyle(TrainingTheme.primary)
                        .background(TrainingTheme.inset, in: Capsule())
                        .overlay(Capsule().strokeBorder(TrainingTheme.border))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Station mix: " + exercises.map(\.title).joined(separator: ", "))
    }
}

struct WorkoutPhaseStrip: View {
    let workout: WorkoutDefinition
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = false
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geometry in
                let available = max(0, geometry.size.width - 8)
                HStack(spacing: 4) {
                    segment(count: workout.warmup.count, color: TrainingTheme.accent.opacity(0.45), width: available)
                    segment(count: workout.main.count * workout.rounds, color: TrainingTheme.accent, width: available)
                    segment(count: workout.cooldown.count, color: TrainingTheme.rest, width: available)
                }
            }
            .frame(height: 6).scaleEffect(x: revealed || reduceMotion ? 1 : 0, anchor: .leading)
            HStack {
                Text("Warm-up")
                Spacer()
                Text("Work + rest")
                Spacer()
                Text("Cool down")
            }.font(.caption2.weight(.semibold)).foregroundStyle(TrainingTheme.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(workout.warmup.count) warm-up steps, \(workout.main.count * workout.rounds) work and rest steps, \(workout.cooldown.count) cooldown steps")
        .onAppear { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.35).delay(0.1)) { revealed = true } }
    }
    private func segment(count: Int, color: Color, width: CGFloat) -> some View {
        let total = max(1, workout.warmup.count + workout.main.count * workout.rounds + workout.cooldown.count)
        return color.clipShape(Capsule()).frame(width: width * CGFloat(count) / CGFloat(total))
    }
}

/// Week at a glance: sessions, minutes and active-week streak as rings, then a day strip.
struct WeekRingsCard: View {
    let days: [TrainingDay]
    let sessions: [SessionRecord]
    let journey: TrainingJourney
    let timeBudget: Int
    let open: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private var sessionCount: Int { days.reduce(0) { $0 + $1.count } }
    private var minutes: Int { Int(TrainingStreak.minutesThisWeek(sessions: sessions).rounded()) }
    private var minuteGoal: Int { max(1, journey.weeklyDays * timeBudget) }
    private var streak: Int { TrainingStreak.activeWeeks(sessions: sessions) }

    var body: some View {
        Button(action: open) {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Eyebrow(text: "This week")
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.caption.weight(.bold)).foregroundStyle(TrainingTheme.secondary)
                        .accessibilityHidden(true)
                }
                let layout = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(spacing: 10))
                layout {
                    ring(value: "\(sessionCount)/\(journey.weeklyDays)", label: "Sessions",
                         progress: Double(sessionCount) / Double(max(1, journey.weeklyDays)), color: TrainingTheme.accent)
                    ring(value: "\(minutes)", label: "Minutes",
                         progress: Double(minutes) / Double(minuteGoal), color: TrainingTheme.accentDeep)
                    ring(value: "\(streak)", label: streak == 1 ? "Week streak" : "Weeks streak",
                         progress: min(1, Double(streak) / 6), color: TrainingTheme.success)
                }
                HStack(spacing: 6) {
                    ForEach(days) { day in dayColumn(day) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .trainingPanel()
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: \(sessionCount) of \(journey.weeklyDays) sessions, \(minutes) minutes, \(streak) week active streak. Opens Progress.")
        .accessibilityAddTraits(.isButton)
    }
    private func ring(value: String, label: String, progress: Double, color: Color) -> some View {
        HStack(spacing: 10) {
            ProgressRing(progress: progress, color: color, lineWidth: 7)
                .frame(width: 46, height: 46)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(.trainingNumber(24, relativeTo: .title3)).lineLimit(1).minimumScaleFactor(0.7)
                Text(label).font(.caption2.weight(.semibold)).foregroundStyle(TrainingTheme.secondary).lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private func dayColumn(_ day: TrainingDay) -> some View {
        VStack(spacing: 6) {
            Text(day.date, format: .dateTime.weekday(.narrow))
                .font(.caption2.weight(.bold))
                .foregroundStyle(day.isToday ? TrainingTheme.primary : TrainingTheme.secondary)
            ZStack {
                Circle().fill(day.count > 0 ? TrainingTheme.limeFill : TrainingTheme.inset)
                if day.isToday && day.count == 0 { Circle().strokeBorder(TrainingTheme.accent, lineWidth: 2) }
                if day.count > 0 {
                    Image(systemName: "checkmark").font(.caption.weight(.heavy)).foregroundStyle(TrainingTheme.onAccent)
                }
            }
            .frame(width: 30, height: 30)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Peek at the next planned day. Opens the Plan tab.
struct UpNextCard: View {
    let board: TrainingPlanBoard
    let open: () -> Void
    private var next: PlanDay? {
        let today = Calendar.current.startOfDay(for: Date())
        return board.weeks.flatMap(\.days).first { $0.planned != nil && $0.done == nil && $0.id >= today }
    }
    var body: some View {
        Button(action: open) {
            HStack(spacing: 14) {
                if let next, let kind = next.planned {
                    VStack(spacing: 0) {
                        Text(next.id, format: .dateTime.weekday(.abbreviated)).font(.caption.weight(.bold)).textCase(.uppercase)
                        Text(next.id, format: .dateTime.day()).font(.trainingNumber(26, relativeTo: .title3))
                    }
                    .frame(width: 56, height: 60)
                    .foregroundStyle(TrainingTheme.onAccent)
                    .background(kind.fill, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow(text: next.isToday ? "Up next · today" : "Up next on your plan")
                        Text("\(kind.title) day").font(.headline)
                        Text(kind.summary).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    SymbolTile(symbol: "checkmark.seal.fill", tone: .success)
                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow(text: "Your plan")
                        Text("Block complete. Rest counts too.").font(.headline)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.subheadline.weight(.bold)).foregroundStyle(TrainingTheme.secondary)
                    .accessibilityHidden(true)
            }
            .trainingPanel(padding: 16)
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens your training plan")
    }
}
