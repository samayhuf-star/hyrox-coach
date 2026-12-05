import Foundation

/// Simulator / UI-test only. Activated by the launch argument `-UIScreenshot <name>`.
/// Used by `.github/workflows/sim-screenshots.yml` to jump to a screen with seeded data.
enum ScreenshotLaunch {
    enum Screen: String, CaseIterable {
        case onboarding
        case onboardingQuestion = "onboarding-question"
        case paywall
        case today
        case plan
        case stations
        case timer
        case progress
        case profile
    }

    static var screen: Screen? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-UIScreenshot"), args.indices.contains(index + 1) else { return nil }
        return Screen(rawValue: args[index + 1])
    }

    static var isActive: Bool { screen != nil }
    static var needsOnboarding: Bool {
        screen == .onboarding || screen == .onboardingQuestion
    }
    static var showsIntroPaywall: Bool { screen == .paywall }
    static var openPlayer: Bool { screen == .timer }
    static var initialTab: AppTab {
        switch screen {
        case .plan: .plan
        case .stations: .stations
        case .progress: .progress
        case .profile: .profile
        default: .today
        }
    }
    static var onboardingPage: Int { screen == .onboardingQuestion ? 2 : 0 }

    /// Writes or clears the local snapshot *before* `TrainingRepository` is created.
    static func prepareIfNeeded() {
        guard let screen else { return }
        let fileURL = snapshotURL
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        if needsOnboarding {
            try? FileManager.default.removeItem(at: fileURL)
            return
        }
        let snapshot = seededSnapshot(activeTimer: screen == .timer)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        if let data = try? encoder.encode(snapshot) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    private static var snapshotURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("HybridTraining-v1.json")
    }

    private static func seededSnapshot(activeTimer: Bool) -> TrainingSnapshot {
        var preferences = AthletePreferences()
        preferences.level = .regular
        preferences.timeBudget = 30
        preferences.equipment = [.runningSpace, .kettlebell, .rower, .skiErg, .sandbag, .wallBall, .sled]
        preferences.units = .metric

        var journey = TrainingJourney()
        journey.goal = .raceReady
        journey.weeklyDays = 4
        journey.rewardsEnabled = true
        journey.raceIntent = .booked
        journey.raceDate = Calendar.current.date(byAdding: .day, value: 46, to: Date())
        journey.division = .open
        journey.constraints = []

        var snapshot = TrainingSnapshot()
        snapshot.preferences = preferences
        snapshot.workouts = WorkoutFamily.starters.map { WorkoutFactory.make($0, preferences: preferences) }
        snapshot.selectedWorkoutID = WorkoutFamily.engine.rawValue
        snapshot.journey = journey
        snapshot.sessions = demoSessions(from: snapshot.workouts)

        if activeTimer, let workout = snapshot.workouts.first(where: { $0.id == WorkoutFamily.engine.rawValue }) ?? snapshot.workouts.first {
            let started = Date().addingTimeInterval(-95)
            snapshot.active = ActiveSession(
                workout: workout,
                startedAt: started,
                cursor: 0,
                results: [],
                stepAccumulatedSeconds: 40,
                totalAccumulatedSeconds: 40,
                runningSince: Date().addingTimeInterval(-38)
            )
        }
        return snapshot
    }

    private static func demoSessions(from workouts: [WorkoutDefinition]) -> [SessionRecord] {
        let calendar = Calendar.current
        let today = Date()
        let picks: [(offset: Int, family: WorkoutFamily, minutes: Double)] = [
            (0, .engine, 28),
            (1, .strength, 32),
            (2, .easy, 22),
            (4, .stationMix, 30),
            (6, .runCarry, 26),
            (8, .endurance, 34)
        ]
        return picks.compactMap { item in
            guard let workout = workouts.first(where: { $0.id == item.family.rawValue }) ?? workouts.first else { return nil }
            let started = calendar.date(byAdding: .day, value: -item.offset, to: today)?.addingTimeInterval(-3600) ?? today
            let ended = started.addingTimeInterval(item.minutes * 60)
            let results = workout.expandedSteps.prefix(5).map {
                StepResult(id: $0.id, status: .completed, elapsedSeconds: 90, actualTarget: nil, actualLoadKg: nil)
            }
            return SessionRecord(
                id: UUID(),
                workout: workout,
                startedAt: started,
                endedAt: ended,
                durationSeconds: item.minutes * 60,
                results: results,
                endedEarly: false,
                effort: .comfortable,
                note: ""
            )
        }
    }
}
