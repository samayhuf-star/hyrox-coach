import SwiftUI

@main
struct HybridTrainingApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var repository: TrainingRepository
    @State private var engine: WorkoutSessionEngine
    @State private var plus = PlusPurchaseStore()
    @State private var coach = CoachStore()

    init() {
        let storage: any TrainingStorage = ScreenshotLaunchConfig.ephemeralStorage
            ? EphemeralTrainingStorage()
            : LocalTrainingStorage()
        let repository = TrainingRepository(storage: storage)
        _repository = State(initialValue: repository)
        _engine = State(initialValue: WorkoutSessionEngine(repository: repository))
    }
    var body: some Scene {
        WindowGroup {
            TrainingRootView(repository: repository, engine: engine)
                .environment(plus)
                .environment(coach)
                .onOpenURL { url in Task { await coach.account.openCallback(url) } }
                .task { await plus.refresh() }
                .task { await plus.listen() }
                .trainingScreen()
        }
    }
}

struct TrainingRootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(PlusPurchaseStore.self) private var plus
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    @State private var enteredWithoutActiveSession: Bool
    @State private var gatePaywall: Bool

    init(repository: TrainingRepository, engine: WorkoutSessionEngine) {
        self.repository = repository
        self.engine = engine
        _enteredWithoutActiveSession = State(initialValue: repository.active == nil)
        let pendingPaywall = ScreenshotLaunchConfig.forcePaywall
            || (!ScreenshotLaunchConfig.skipPaywall && PostOnboardingPaywallGate.isPending())
        _gatePaywall = State(initialValue: pendingPaywall)
    }
    private var needsOnboarding: Bool {
        repository.isReadable && repository.state.journey == nil && enteredWithoutActiveSession && engine.active == nil
    }
    var body: some View {
        Group {
            if needsOnboarding {
                OnboardingView(repository: repository, onCompleted: finishOnboarding)
                    .transition(.opacity)
            } else if gatePaywall && !plus.isPlus {
                PlusPaywallView(onClose: dismissPaywall)
                    .transition(.opacity)
            } else {
                TodayView(repository: repository, engine: engine)
                    .transition(.opacity)
            }
        }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: needsOnboarding)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: gatePaywall && !plus.isPlus)
            .onChange(of: plus.isPlus) { _, isPlus in
                if isPlus { dismissPaywall() }
            }
            .task {
                engine.tick(notify: false)
                while !Task.isCancelled {
                    do { try await Task.sleep(for: .milliseconds(500)) }
                    catch { return }
                    if scenePhase == .active { engine.tick() }
                }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    engine.tick(notify: false)
                    Task { await plus.refresh() }
                }
            }
            .task { applyScreenshotHarness() }
    }

    private func applyScreenshotHarness() {
        guard ScreenshotLaunchConfig.isActive else { return }
        if ScreenshotLaunchConfig.skipOnboarding, repository.state.journey == nil {
            _ = repository.completeOnboarding(
                preferences: repository.preferences,
                journey: TrainingJourney(),
                rebuildStarters: false)
        }
        if ScreenshotLaunchConfig.skipPaywall {
            PostOnboardingPaywallGate.clear()
            gatePaywall = false
        }
        if ScreenshotLaunchConfig.forcePaywall {
            gatePaywall = true
        }
        if ScreenshotLaunchConfig.seedRaceCountdown {
            var journey = repository.state.journey ?? TrainingJourney()
            journey.raceDate = Calendar.current.date(byAdding: .day, value: 42, to: .now)
            journey.division = .openMen
            journey.focusStation = .row
            _ = repository.saveJourney(journey)
        }
    }
    private func finishOnboarding() {
        if plus.isPlus { dismissPaywall() }
        else {
            PostOnboardingPaywallGate.markPending()
            gatePaywall = true
        }
    }
    private func dismissPaywall() {
        PostOnboardingPaywallGate.clear()
        gatePaywall = false
    }
}
