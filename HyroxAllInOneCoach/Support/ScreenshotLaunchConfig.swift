import Foundation

/// Parse launch arguments for design screenshots (simulator / UI tests only).
enum ScreenshotLaunchConfig {
    private static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static var isActive: Bool { arguments.contains("-screenshotHarness") }

    static var ephemeralStorage: Bool { isActive && arguments.contains("-ephemeralStorage") }

    static var skipOnboarding: Bool { isActive && arguments.contains("-skipOnboarding") }

    static var skipPaywall: Bool { isActive && arguments.contains("-skipPaywall") }

    static var forcePaywall: Bool { isActive && arguments.contains("-forcePaywall") }

    static var openPlanTab: Bool { isActive && arguments.contains("-openPlanTab") }

    static var openCoach: Bool { isActive && arguments.contains("-openCoach") }

    static var openWorkoutPlayer: Bool { isActive && arguments.contains("-openWorkoutPlayer") }

    static var seedRaceCountdown: Bool { isActive && arguments.contains("-seedRaceCountdown") }

    static var onboardingDivisionPage: Bool { isActive && arguments.contains("-onboardingDivisionPage") }

    static var openPersonalRecords: Bool { isActive && arguments.contains("-openPersonalRecords") }

    static var openSharePreview: Bool { isActive && arguments.contains("-openSharePreview") }
}

/// In-memory storage so each screenshot launch starts from a clean training profile.
@MainActor
final class EphemeralTrainingStorage: TrainingStorage {
    private var snapshot: TrainingSnapshot?

    func load() throws -> TrainingSnapshot? { snapshot }

    func save(_ snapshot: TrainingSnapshot) throws { self.snapshot = snapshot }
}