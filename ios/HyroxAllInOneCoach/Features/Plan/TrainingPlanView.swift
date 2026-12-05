import SwiftUI

/// What a planned or finished day is mostly about. Drives the colour of its square.
enum PlanDayKind: Sendable {
    case run, strength, raceStyle
    var title: String {
        switch self {
        case .run: return "Run"
        case .strength: return "Strength"
        case .raceStyle: return "Race-style"
        }
    }
    var summary: String {
        switch self {
        case .run: return "Running with strength between efforts."
        case .strength: return "Station strength: squats, lunges, carries, ergs."
        case .raceStyle: return "Run–station chains at a pace you could repeat."
        }
    }
    var symbol: String {
        switch self {
        case .run: return "figure.run"
        case .strength: return "dumbbell.fill"
        case .raceStyle: return "flag.checkered"
        }
    }
    /// Text and icon colour (AA in both modes).
    var color: Color {
        switch self {
        case .run: return TrainingTheme.accent
        case .strength: return TrainingTheme.steel
        case .raceStyle: return TrainingTheme.accentDeep
        }
    }
    /// Solid fill with ink text on top.
    var fill: Color {
        switch self {
        case .run: return TrainingTheme.goldFill
        case .strength: return Color(hex: 0xB8C4D6)
        case .raceStyle: return TrainingTheme.amberFill
        }
    }
    init(family: WorkoutFamily) {
        switch family {
        case .chain, .raceRehearsal: self = .raceStyle
        case .strength, .lowerBody, .stationMix, .rowCircuit, .skiCircuit, .custom: self = .strength
        default: self = .run
        }
    }
}

struct PlanDay: Identifiable {
    let id: Date
    let planned: PlanDayKind?
    let done: PlanDayKind?
    let isToday: Bool
}

struct PlanWeek: Identifiable {
    let id: Int
    let days: [PlanDay]
    var plannedCount: Int { days.filter { $0.planned != nil }.count }
    var doneCount: Int { days.filter { $0.done != nil }.count }
    var isCurrent: Bool { days.contains { $0.isToday } }
}

/// A six-week view of the weekly rhythm chosen in setup, filled in from saved sessions.
/// Nothing is stored: the block starts with the week of the first saved session in the
/// last five weeks, or with this week when there is none.
struct TrainingPlanBoard {
    let weeks: [PlanWeek]

    init(sessions: [SessionRecord], weeklyDays: Int, now: Date = Date(), calendar: Calendar = .current) {
        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? calendar.startOfDay(for: now)
        let earliestAllowed = calendar.date(byAdding: .weekOfYear, value: -5, to: thisWeek) ?? thisWeek
        let qualifying = sessions.filter { $0.qualifiesForProgress && $0.startedAt >= earliestAllowed }
        let firstSession = qualifying.map(\.startedAt).min() ?? now
        let start = calendar.dateInterval(of: .weekOfYear, for: firstSession)?.start ?? thisWeek
        let offsets = Self.offsets(for: weeklyDays)
        let rotation: [PlanDayKind] = [.run, .strength, .raceStyle]
        var built: [PlanWeek] = []
        var slot = 0
        for week in 0..<6 {
            var days: [PlanDay] = []
            for offset in 0..<7 {
                let date = calendar.date(byAdding: .day, value: week * 7 + offset, to: start) ?? start
                var planned: PlanDayKind?
                if offsets.contains(offset) {
                    planned = rotation[slot % rotation.count]
                    slot += 1
                }
                let finished = qualifying.first { calendar.isDate($0.startedAt, inSameDayAs: date) }
                let done = finished.map { PlanDayKind(family: $0.workout.family) }
                days.append(PlanDay(id: date, planned: planned, done: done, isToday: calendar.isDate(date, inSameDayAs: now)))
            }
            built.append(PlanWeek(id: week + 1, days: days))
        }
        weeks = built
    }
    var current: PlanWeek? { weeks.first { $0.isCurrent } }

    static func offsets(for weeklyDays: Int) -> Set<Int> {
        switch weeklyDays {
        case ...1: return [2]
        case 2: return [1, 4]
        case 3: return [0, 2, 5]
        default: return [0, 2, 3, 5]
        }
    }
}

struct TrainingPlanView: View {
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    let actions: ShellActions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var weekIndex: Int?
    @State private var selectedDay: Date?
    private var journey: TrainingJourney { repository.state.journey ?? TrainingJourney() }

    var body: some View {
        let board = TrainingPlanBoard(sessions: repository.sessions, weeklyDays: journey.weeklyDays)
        let currentIndex = board.weeks.firstIndex { $0.isCurrent } ?? 0
        let shownIndex = min(max(0, weekIndex ?? currentIndex), board.weeks.count - 1)
        let week = board.weeks[shownIndex]
        let day = week.days.first { $0.id == selectedDay } ?? week.days.first { $0.isToday } ?? week.days.first { $0.planned != nil } ?? week.days[0]
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header(board)
                PlanOverview(board: board, shownWeek: week.id) { index in
                    withAnimation(animation) { weekIndex = index; selectedDay = nil }
                }
                weekPager(board: board, index: shownIndex, week: week, selected: day)
                PlanDayDetail(day: day, workout: suggestion(for: day, week: week), repository: repository,
                              engine: engine, actions: actions)
                    .id(day.id)
                    .transition(.opacity)
                legend
                Text("A flexible aim, not a streak. Planned days follow the \(journey.weeklyDays) training days a week you chose; any saved session fills its day. Days without a plan are rest days.")
                    .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            }
            .padding(.horizontal, TrainingLayout.gutter).padding(.top, 8).padding(.bottom, 24)
            .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }

    private var animation: Animation? { reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.85) }

    private func header(_ board: TrainingPlanBoard) -> some View {
        let done = board.weeks.reduce(0) { $0 + $1.doneCount }
        let planned = board.weeks.reduce(0) { $0 + $1.plannedCount }
        return HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Eyebrow(text: "\(journey.goal.title) · 6 weeks", color: TrainingTheme.accent)
                Text("Your plan").trainingTitle().accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(done)/\(planned)").font(.trainingNumber(30, relativeTo: .title2))
                Text("SESSIONS").font(.caption2.weight(.bold)).tracking(1).foregroundStyle(TrainingTheme.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(done) of \(planned) planned sessions done this block")
        }
    }

    private func weekPager(board: TrainingPlanBoard, index: Int, week: PlanWeek, selected: PlanDay) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                pagerButton("chevron.left", label: "Previous week", enabled: index > 0) {
                    weekIndex = index - 1; selectedDay = nil
                }
                Spacer()
                VStack(spacing: 2) {
                    Text("Week \(week.id)\(week.isCurrent ? " · this week" : "")").font(.headline)
                    Text("\(week.doneCount) of \(week.plannedCount) sessions done").font(.caption)
                        .foregroundStyle(week.doneCount >= week.plannedCount && week.plannedCount > 0 ? TrainingTheme.success : TrainingTheme.secondary)
                }
                .accessibilityElement(children: .combine)
                Spacer()
                pagerButton("chevron.right", label: "Next week", enabled: index < board.weeks.count - 1) {
                    weekIndex = index + 1; selectedDay = nil
                }
            }
            HStack(spacing: 6) {
                ForEach(week.days) { day in
                    PlanDayButton(day: day, selected: day.id == selected.id) {
                        withAnimation(animation) { selectedDay = day.id }
                    }
                }
            }
        }
        .trainingPanel(padding: 14)
        .simultaneousGesture(DragGesture(minimumDistance: 30).onEnded { value in
            guard abs(value.translation.width) > abs(value.translation.height) * 1.5 else { return }
            if value.translation.width < -40, index < board.weeks.count - 1 { withAnimation(animation) { weekIndex = index + 1; selectedDay = nil } }
            if value.translation.width > 40, index > 0 { withAnimation(animation) { weekIndex = index - 1; selectedDay = nil } }
        })
    }

    private func pagerButton(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button { withAnimation(animation, action) } label: {
            Image(systemName: symbol).font(.body.weight(.bold))
                .frame(width: 44, height: 44)
                .background(TrainingTheme.inset, in: Circle())
        }
        .buttonStyle(TrainingCardButtonStyle())
        .disabled(!enabled).opacity(enabled ? 1 : 0.35)
        .accessibilityLabel(label)
    }

    private var legend: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) { legendItems }
            VStack(alignment: .leading, spacing: 8) { legendItems }
        }
    }
    @ViewBuilder private var legendItems: some View {
        legendItem(TrainingTheme.goldFill, "Run")
        legendItem(PlanDayKind.strength.fill, "Strength")
        legendItem(TrainingTheme.amberFill, "Race-style")
        legendItem(TrainingTheme.border, "Rest")
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(TrainingTheme.success)
            Text("Done").font(.caption).foregroundStyle(TrainingTheme.secondary)
        }
    }
    private func legendItem(_ color: Color, _ title: String) -> some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 4).fill(color).frame(width: 12, height: 12)
            Text(title).font(.caption).foregroundStyle(TrainingTheme.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    /// A workout that fits a planned day. Today prefers the session already selected on Today.
    private func suggestion(for day: PlanDay, week: PlanWeek) -> WorkoutDefinition? {
        guard let kind = day.planned else { return nil }
        if let active = engine.active?.workout, day.isToday { return active }
        if day.isToday, let selected = repository.selectedWorkout, PlanDayKind(family: selected.family) == kind { return selected }
        let candidates = repository.workouts.filter { $0.family != .custom && PlanDayKind(family: $0.family) == kind }
        guard !candidates.isEmpty else { return repository.selectedWorkout }
        let dayIndex = (week.id - 1) * 7 + (week.days.firstIndex { $0.id == day.id } ?? 0)
        return candidates[dayIndex % candidates.count]
    }
}

/// Compact 6 × 7 grid of the whole block. Tapping a row jumps to that week.
private struct PlanOverview: View {
    let board: TrainingPlanBoard
    let shownWeek: Int
    let select: (Int) -> Void
    var body: some View {
        VStack(spacing: 6) {
            ForEach(Array(board.weeks.enumerated()), id: \.element.id) { index, week in
                Button { select(index) } label: {
                    HStack(spacing: 5) {
                        Text("W\(week.id)").font(.caption2.weight(.heavy))
                            .foregroundStyle(week.id == shownWeek ? TrainingTheme.accent : TrainingTheme.secondary)
                            .frame(width: 26, alignment: .leading)
                        ForEach(week.days) { day in cell(day) }
                    }
                    .padding(.vertical, 3).padding(.horizontal, 6)
                    .background(week.id == shownWeek ? TrainingTheme.accentSoft : Color.clear,
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Week \(week.id): \(week.doneCount) of \(week.plannedCount) sessions done")
                .accessibilityAddTraits(week.id == shownWeek ? .isSelected : [])
            }
        }
        .trainingPanel(padding: 12)
    }
    @ViewBuilder private func cell(_ day: PlanDay) -> some View {
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        ZStack {
            if let done = day.done {
                shape.fill(done.fill)
                Image(systemName: "checkmark").font(.system(size: 9, weight: .heavy)).foregroundStyle(TrainingTheme.onAccent)
            } else if let planned = day.planned {
                shape.fill(planned.fill.opacity(0.28)).overlay(shape.strokeBorder(planned.fill, lineWidth: 1.2))
            } else {
                shape.fill(TrainingTheme.inset)
            }
            if day.isToday { shape.strokeBorder(TrainingTheme.primary, lineWidth: 2) }
        }
        .frame(maxWidth: .infinity).frame(height: 18)
    }
}

private struct PlanDayButton: View {
    let day: PlanDay
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(day.id, format: .dateTime.weekday(.narrow)).font(.caption2.weight(.bold))
                    .foregroundStyle(selected ? TrainingTheme.onAccent : TrainingTheme.secondary)
                Text(day.id, format: .dateTime.day()).font(.trainingNumber(20, relativeTo: .headline))
                    .foregroundStyle(selected ? TrainingTheme.onAccent : TrainingTheme.primary)
                indicator
            }
            .frame(maxWidth: .infinity, minHeight: 76)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? AnyShapeStyle(TrainingTheme.actionGradient) : AnyShapeStyle(TrainingTheme.inset))
            }
            .overlay {
                if day.isToday && !selected {
                    RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(TrainingTheme.accent, lineWidth: 1.5)
                }
            }
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
    @ViewBuilder private var indicator: some View {
        if day.done != nil {
            Image(systemName: "checkmark.circle.fill").font(.caption)
                .foregroundStyle(selected ? TrainingTheme.onAccent : TrainingTheme.success)
        } else if let planned = day.planned {
            Circle().fill(selected ? TrainingTheme.onAccent : planned.fill).frame(width: 8, height: 8).padding(2)
        } else {
            Circle().fill(Color.clear).frame(width: 8, height: 8).padding(2)
        }
    }
    private var accessibilityText: String {
        var text = day.id.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
        if day.isToday { text += ", today" }
        if let done = day.done { text += ", \(done.title) session done" }
        else if let planned = day.planned { text += ", \(planned.title) planned" }
        else { text += ", rest day" }
        return text
    }
}

/// Selected day: what's planned, the suggested session and its actions.
private struct PlanDayDetail: View {
    let day: PlanDay
    let workout: WorkoutDefinition?
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    let actions: ShellActions
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                SymbolTile(symbol: symbol, tone: day.done != nil ? .success : (day.planned == nil ? .neutral : .gold))
                VStack(alignment: .leading, spacing: 2) {
                    Text(day.id, format: .dateTime.weekday(.wide).month(.wide).day())
                        .font(.caption.weight(.bold)).textCase(.uppercase).tracking(1)
                        .foregroundStyle(TrainingTheme.secondary)
                    Text(headline).font(.title3.weight(.bold))
                }
            }
            if let done = day.done {
                Label("\(done.title) session saved. Nice work.", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(TrainingTheme.success)
                if let record = repository.sessions.first(where: { Calendar.current.isDate($0.startedAt, inSameDayAs: day.id) && $0.qualifiesForProgress }) {
                    Button { actions.open(.session(record)) } label: { SessionHistoryRow(record: record) }
                        .buttonStyle(.plain)
                }
            } else if let workout, day.planned != nil {
                VStack(alignment: .leading, spacing: 10) {
                    Text(workout.title).font(.trainingDisplay(.title2)).textCase(.uppercase).tracking(-0.4)
                    HStack(spacing: 14) {
                        Label("~\(workout.estimatedMinutes) min", systemImage: "clock")
                        Label("\(workout.rounds) \(workout.rounds == 1 ? "round" : "rounds")", systemImage: "repeat")
                    }
                    .font(.subheadline.weight(.semibold)).foregroundStyle(TrainingTheme.secondary)
                    StationMixChips(workout: workout)
                    Text(workout.purpose).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button { actions.startWorkout(workout.id) } label: {
                    Label(startTitle(workout), systemImage: engine.active == nil ? "play.fill" : "arrow.clockwise")
                }
                .buttonStyle(TrainingButtonStyle(.primary, height: 58))
                .accessibilityHint(engine.active == nil ? "Selects this session and starts it now." : "You have a session in progress. Opens it.")
                HStack(spacing: 10) {
                    Button { actions.open(.choose) } label: { Label("Swap", systemImage: "arrow.left.arrow.right") }
                        .buttonStyle(TrainingButtonStyle(.secondary, height: 48))
                    Button { actions.open(.adjust(workout)) } label: { Label("Adjust", systemImage: "slider.horizontal.3") }
                        .buttonStyle(TrainingButtonStyle(.secondary, height: 48))
                }
            } else {
                Text("Rest day. Walk, stretch, sleep well. Recovery is where the training lands.")
                    .font(.body).foregroundStyle(TrainingTheme.secondary)
                Button { actions.open(.choose) } label: { Label("Train anyway", systemImage: "rectangle.stack") }
                    .buttonStyle(TrainingButtonStyle(.secondary, height: 48))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .trainingPanel()
    }
    private var symbol: String {
        if day.done != nil { return "checkmark.seal.fill" }
        return day.planned?.symbol ?? "moon.zzz.fill"
    }
    private var headline: String {
        if let done = day.done { return "\(done.title) · done" }
        if let planned = day.planned { return "\(planned.title) day" }
        return "Rest day"
    }
    private func startTitle(_ workout: WorkoutDefinition) -> String {
        if engine.active != nil { return "Resume current session" }
        return day.isToday ? "Start this session" : "Start it now"
    }
}
