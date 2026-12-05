import SwiftUI

@main
struct HybridTrainingApp: App {
    @State private var repository: TrainingRepository
    @State private var engine: WorkoutSessionEngine
    @State private var plus = PlusPurchaseStore()
    @State private var coach = CoachStore()

    init() {
        ScreenshotLaunch.prepareIfNeeded()
        let repository = TrainingRepository()
        _repository = State(initialValue: repository)
        _engine = State(initialValue: WorkoutSessionEngine(repository: repository))
        PushService.startIfConsented()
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
    /// Set when onboarding finishes so the full-screen paywall closes the flow before Today.
    @State private var showingIntroPaywall = false

    init(repository: TrainingRepository, engine: WorkoutSessionEngine) {
        self.repository = repository
        self.engine = engine
        _enteredWithoutActiveSession = State(initialValue: repository.active == nil)
        if ScreenshotLaunch.showsIntroPaywall {
            _showingIntroPaywall = State(initialValue: true)
        }
    }
    private var needsOnboarding: Bool {
        repository.isReadable && repository.state.journey == nil && enteredWithoutActiveSession && engine.active == nil
    }
    private var stage: Int { needsOnboarding ? 0 : (showingIntroPaywall ? 1 : 2) }
    var body: some View {
        Group {
            if needsOnboarding {
                OnboardingView(repository: repository, initialPage: ScreenshotLaunch.onboardingPage) { showingIntroPaywall = true }
                    .transition(.opacity)
            } else if showingIntroPaywall {
                PlusPaywallView(presentation: .onboarding) { showingIntroPaywall = false }
                    .transition(.opacity)
            } else {
                AppShellView(repository: repository, engine: engine,
                             initialTab: ScreenshotLaunch.initialTab, openPlayer: ScreenshotLaunch.openPlayer)
                    .transition(.opacity)
            }
        }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: stage)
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
    }
}
