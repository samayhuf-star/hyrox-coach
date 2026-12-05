import SwiftUI

struct TodayView: View {
    @Environment(PlusPurchaseStore.self) private var plus
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    let actions: ShellActions
    @State private var confirmStartFresh = false
    private var journey: TrainingJourney { repository.state.journey ?? TrainingJourney() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                storageNotice
                if let workout = repository.selectedWorkout {
                    NextSessionCard(workout: workout, active: engine.active, units: repository.preferences.units,
                                    start: actions.start,
                                    swap: { actions.open(.choose) },
                                    adjust: { actions.open(.adjust(engine.active?.workout ?? workout)) },
                                    shuffle: { _ = repository.shuffleWorkout() })
                        .trainingReveal()
                    WeekRingsCard(days: repository.weekDays(), sessions: repository.sessions, journey: journey,
                                  timeBudget: repository.preferences.timeBudget) { actions.select(.progress) }
                        .trainingReveal(delay: 0.05)
                    UpNextCard(board: TrainingPlanBoard(sessions: repository.sessions, weeklyDays: journey.weeklyDays)) {
                        actions.select(.plan)
                    }
                    .trainingReveal(delay: 0.08)
                    shortcuts.trainingReveal(delay: 0.1)
                    CoachTodayCard { actions.open(.coach) }.trainingReveal(delay: 0.12)
                    WorkoutOutlineView(workout: engine.active?.workout ?? workout, units: repository.preferences.units)
                    footer
                } else {
                    ContentUnavailableView("Your workouts are safe", systemImage: "externaldrive.badge.exclamationmark",
                                           description: Text("We couldn’t open your local training data. Try again below."))
                    Button("Try again", action: repository.reload).buttonStyle(TrainingButtonStyle())
                }
            }
            .padding(.horizontal, TrainingLayout.gutter).padding(.top, 8).padding(.bottom, 24)
            .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        default: "Good evening"
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 12) {
                BrandMark(size: 40)
                VStack(alignment: .leading, spacing: 0) {
                    Text(Date(), format: .dateTime.weekday(.wide).month(.abbreviated).day())
                        .font(.caption.weight(.bold)).textCase(.uppercase).tracking(1.2)
                        .foregroundStyle(TrainingTheme.secondary)
                    Text(greeting).font(.trainingDisplay(.title2)).textCase(.uppercase).tracking(-0.4)
                        .accessibilityAddTraits(.isHeader)
                }
                Spacer(minLength: 6)
                Button { actions.open(.plus) } label: {
                    Label(plus.isPlus ? "Plus" : "Try Plus", systemImage: "sparkles")
                        .font(.caption.weight(.heavy)).textCase(.uppercase).tracking(0.8)
                        .padding(.horizontal, 12).frame(minHeight: 36)
                        .foregroundStyle(plus.isPlus ? TrainingTheme.accent : TrainingTheme.onAccent)
                        .background {
                            if plus.isPlus { Capsule().fill(TrainingTheme.accentSoft) }
                            else { Capsule().fill(TrainingTheme.actionGradient) }
                        }
                        .frame(minHeight: 44)
                }
                .buttonStyle(TrainingCardButtonStyle())
                .accessibilityLabel(plus.isPlus ? "Manage Hybrid Plus" : "Discover Hybrid Plus")
            }
            if let days = journey.daysToRace() {
                Label(days == 0 ? "Race day. You’ve got this." : "\(days) \(days == 1 ? "day" : "days") to race day",
                      systemImage: "flag.checkered")
                    .font(.subheadline.weight(.bold)).foregroundStyle(TrainingTheme.accent)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(TrainingTheme.accentSoft, in: Capsule())
            }
        }
    }

    @ViewBuilder private var storageNotice: some View {
        if let error = repository.storageError {
            VStack(alignment: .leading, spacing: 10) {
                Label(error, systemImage: "exclamationmark.triangle").font(.body).foregroundStyle(TrainingTheme.primary)
                Button("Try again", action: repository.reload).font(.headline).frame(minHeight: 44)
                if !repository.isReadable {
                    Button("Start fresh (keeps a backup)") { confirmStartFresh = true }.font(.subheadline).frame(minHeight: 44)
                }
            }
            .trainingPanel()
            .confirmationDialog("Start with fresh data?", isPresented: $confirmStartFresh, titleVisibility: .visible) {
                Button("Start fresh", role: .destructive) { _ = repository.startFresh() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Your saved workouts and history can’t be opened. The damaged file is kept on this iPhone as a backup, and the app starts again with the starter sessions.")
            }
        }
    }

    private var shortcuts: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Shortcuts")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                ShortcutCard(title: "Race stations", detail: "All 8 stations + the run", symbol: "square.grid.3x3.fill") {
                    actions.select(.stations)
                }
                ShortcutCard(title: "Movement demos", detail: "Every move, looping", symbol: "play.rectangle.fill", tone: .rest) {
                    actions.open(.demos)
                }
                ShortcutCard(title: "Workout library", detail: "\(WorkoutFamily.starters.count) free sessions", symbol: "rectangle.stack.fill", tone: .neutral) {
                    actions.open(.choose)
                }
                ShortcutCard(title: "Progress & history", detail: "Rings, badges, sessions", symbol: "chart.bar.fill", tone: .success) {
                    actions.select(.progress)
                }
                ShortcutCard(title: "Build your own", detail: "Your moves, your rhythm", symbol: PlusFeature.builder.symbol,
                             badge: plus.isPlus ? nil : "PLUS") { actions.open(.feature(.builder)) }
                ShortcutCard(title: "Insights", detail: "The bigger picture", symbol: PlusFeature.insights.symbol,
                             badge: plus.isPlus ? nil : "PLUS") { actions.open(.feature(.insights)) }
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 12) {
            SafetyNote()
            Text("Made for hybrid training. Not affiliated with HYROX. Starter sessions are general training ideas, not personalized coaching. Apple Health and Apple Watch are not connected in this version.")
                .font(.caption).foregroundStyle(TrainingTheme.secondary)
        }
        .padding(.top, 4)
    }
}

struct SessionHistoryRow: View {
    let record: SessionRecord
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            SymbolTile(symbol: record.workout.family.symbol, tone: record.qualifiesForProgress ? .success : .neutral, size: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(record.workout.title).font(.headline).foregroundStyle(TrainingTheme.primary)
                HStack(spacing: 6) {
                    Text(record.startedAt, format: .dateTime.month(.abbreviated).day())
                    Text("·")
                    Text("\(record.completedCount) steps done")
                }
                .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                if record.endedEarly { Text("Finished early").font(.caption).foregroundStyle(TrainingTheme.secondary) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 4) {
                Text(TrainingFormat.clock(record.durationSeconds)).font(.trainingNumber(22, relativeTo: .headline))
                    .foregroundStyle(TrainingTheme.primary)
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(TrainingTheme.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
