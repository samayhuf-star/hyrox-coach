import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case today, plan, stations, progress, profile
    var id: String { rawValue }
    var title: String {
        switch self {
        case .today: "Today"
        case .plan: "Plan"
        case .stations: "Stations"
        case .progress: "Progress"
        case .profile: "Profile"
        }
    }
    var symbol: String {
        switch self {
        case .today: "house.fill"
        case .plan: "calendar"
        case .stations: "square.grid.3x3.fill"
        case .progress: "chart.bar.fill"
        case .profile: "person.crop.circle.fill"
        }
    }
}

/// Every sheet the tabs can open. The shell owns presentation so tabs stay simple.
enum AppSheet: Identifiable {
    case adjust(WorkoutDefinition), choose, session(SessionRecord), history, rewards, receipt(RewardReceipt)
    case plus, coach, demos, feature(PlusFeature), guide(Exercise), journey, setupReview, privacy
    var id: String {
        switch self {
        case .adjust(let workout): "adjust-\(workout.id)"
        case .choose: "choose"
        case .session(let record): "session-\(record.id)"
        case .history: "history"
        case .rewards: "rewards"
        case .receipt(let receipt): "receipt-\(receipt.id)"
        case .plus: "plus"
        case .coach: "coach"
        case .demos: "demos"
        case .feature(let feature): "feature-\(feature.id)"
        case .guide(let exercise): "guide-\(exercise.id)"
        case .journey: "journey"
        case .setupReview: "setup-review"
        case .privacy: "privacy"
        }
    }
}

/// What a tab can ask the shell to do.
struct ShellActions {
    let open: (AppSheet) -> Void
    /// Starts the selected workout, or reopens the one in progress.
    let start: () -> Void
    /// Selects a workout by ID and starts it (or reopens the session already in progress).
    let startWorkout: (String) -> Void
    let select: (AppTab) -> Void
}

struct AppShellView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    @State private var tab: AppTab = .today
    @State private var sheet: AppSheet?
    @State private var showingWorkout = false
    @State private var sessionsBeforePlayer: [SessionRecord] = []
    @State private var pickedOnEntry = false

    init(repository: TrainingRepository, engine: WorkoutSessionEngine, initialTab: AppTab = .today, openPlayer: Bool = false) {
        self.repository = repository
        self.engine = engine
        _tab = State(initialValue: initialTab)
        _showingWorkout = State(initialValue: openPlayer)
    }

    private var actions: ShellActions {
        ShellActions(open: { sheet = $0 }, start: { startWorkout(nil) },
                     startWorkout: { startWorkout($0) }, select: { tab = $0 })
    }

    var body: some View {
        ZStack {
            TrainingBackdrop()
            tabContent
                .id(tab)
                .transition(.opacity)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: tab)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 8) {
                if let active = engine.active, !showingWorkout {
                    ActiveSessionBar(session: active) { startWorkout(nil) }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                TrainingTabBar(selection: $tab)
            }
            .padding(.horizontal, 14).padding(.bottom, 4)
            .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
        }
        .sheet(item: $sheet) { destination in sheetContent(destination) }
        .fullScreenCover(isPresented: $showingWorkout, onDismiss: celebrateSavedWorkout) {
            WorkoutPlayerView(repository: repository, engine: engine)
        }
        .onAppear {
            guard !pickedOnEntry else { return }
            pickedOnEntry = true
            _ = repository.shuffleWorkout()
        }
        .onChange(of: scenePhase) { previous, current in
            guard previous == .background, current == .active,
                  tab == .today, sheet == nil, !showingWorkout else { return }
            _ = repository.shuffleWorkout()
        }
    }

    @ViewBuilder private var tabContent: some View {
        switch tab {
        case .today: TodayView(repository: repository, engine: engine, actions: actions)
        case .plan: TrainingPlanView(repository: repository, engine: engine, actions: actions)
        case .stations: StationsView(repository: repository, engine: engine, actions: actions)
        case .progress: ProgressTabView(repository: repository, engine: engine, actions: actions)
        case .profile: ProfileView(repository: repository, actions: actions)
        }
    }

    @ViewBuilder private func sheetContent(_ destination: AppSheet) -> some View {
        switch destination {
        case .adjust(let workout):
            if workout.family == .custom { PlusFeatureView(repository: repository, feature: .builder, workout: workout) }
            else { AdjustWorkoutView(repository: repository, workout: workout) }
        case .choose: WorkoutChooserView(repository: repository)
        case .session(let record): WorkoutSummaryView(repository: repository, engine: engine, record: record, isNew: false)
        case .history: SessionHistoryView(repository: repository, engine: engine)
        case .rewards: RewardsView(repository: repository)
        case .receipt(let receipt): RewardCelebrationView(receipt: receipt)
        case .plus: PlusPaywallView()
        case .coach: CoachView(repository: repository)
        case .demos: ExerciseGuideLibraryView()
        case .feature(let feature): PlusFeatureView(repository: repository, feature: feature)
        case .guide(let exercise): ExerciseGuideView(exercise: exercise)
        case .journey: JourneySettingsView(repository: repository)
        case .setupReview: OnboardingView(repository: repository, isReview: true)
        case .privacy: PlusPrivacyView()
        }
    }

    private func startWorkout(_ id: String?) {
        sessionsBeforePlayer = repository.sessions
        if engine.active != nil { showingWorkout = true; return }
        if let id { _ = repository.selectWorkout(id) }
        if let workout = repository.selectedWorkout, engine.start(workout) { showingWorkout = true }
    }

    private func celebrateSavedWorkout() {
        guard repository.state.journey?.rewardsEnabled != false else { return }
        let previousIDs = Set(sessionsBeforePlayer.map(\.id))
        guard let saved = repository.sessions.first(where: { !previousIDs.contains($0.id) && $0.qualifiesForProgress }) else { return }
        let before = TrainingRewards(sessions: sessionsBeforePlayer)
        let after = TrainingRewards(sessions: repository.sessions)
        let earnedBefore = Set(before.badges.filter(\.earned).map(\.id))
        let unlocked = after.badges.filter { $0.earned && !earnedBefore.contains($0.id) }
        sheet = .receipt(RewardReceipt(id: saved.id, points: TrainingRewards.points(for: saved),
                                       previousLevel: before.level, rewards: after, newBadges: unlocked))
    }
}

/// Always-visible floating tab bar. Thumb-reachable, 52 pt targets, labels shown at every size.
struct TrainingTabBar: View {
    @Binding var selection: AppTab
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var highlight
    var body: some View {
        HStack(spacing: 2) {
            ForEach(AppTab.allCases) { tab in item(tab) }
        }
        .padding(5)
        .background(.ultraThinMaterial, in: Capsule())
        .background(TrainingTheme.surface.opacity(0.85), in: Capsule())
        .overlay(Capsule().strokeBorder(TrainingTheme.border))
        .shadow(color: .black.opacity(0.25), radius: 18, y: 8)
    }
    private func item(_ tab: AppTab) -> some View {
        let selected = selection == tab
        return Button {
            withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.85)) { selection = tab }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.symbol).font(.system(size: 18, weight: .semibold))
                if !typeSize.isAccessibilitySize {
                    Text(tab.title).font(.caption2.weight(.bold)).lineLimit(1).minimumScaleFactor(0.7)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(selected ? TrainingTheme.onAccent : TrainingTheme.secondary)
            .background {
                if selected {
                    Capsule().fill(TrainingTheme.actionGradient).matchedGeometryEffect(id: "tab", in: highlight)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
    }
}

/// Shown above the tab bar while a workout is running and the player is closed.
struct ActiveSessionBar: View {
    let session: ActiveSession
    let resume: () -> Void
    var body: some View {
        Button(action: resume) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(session.summary != nil ? TrainingTheme.limeFill : TrainingTheme.goldFill)
                    Image(systemName: icon).font(.subheadline.weight(.bold)).foregroundStyle(TrainingTheme.onAccent)
                }
                .frame(width: 40, height: 40).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.workout.title).font(.subheadline.weight(.bold)).lineLimit(1)
                    Text(detail).font(.caption).foregroundStyle(TrainingTheme.secondary).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(session.summary != nil ? "Review" : "Resume")
                    .font(.subheadline.weight(.bold)).foregroundStyle(TrainingTheme.accent)
            }
            .padding(.horizontal, 12).padding(.vertical, 10)
            .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(TrainingTheme.accent.opacity(0.5)))
            .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(session.summary != nil ? "Opens your finished workout to review and save." : "Opens your workout in progress.")
    }
    private var icon: String {
        if session.summary != nil { return "checkmark" }
        return session.isPaused ? "pause.fill" : "play.fill"
    }
    private var detail: String {
        if session.summary != nil { return "Finished · ready to save" }
        let state = session.isPaused ? "Paused" : "In progress"
        return "\(state) · Step \(min(session.cursor + 1, session.steps.count)) of \(session.steps.count)"
    }
}
