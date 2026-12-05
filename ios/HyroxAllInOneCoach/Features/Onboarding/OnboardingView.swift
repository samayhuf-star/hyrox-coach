import SwiftUI

/// Number of onboarding screens (read by the autopilot panel): ten real questions.
/// First-run onboarding then closes with the full-screen Hybrid Plus paywall.
let ONBOARDING_SCREENS = 10

private enum OnboardingQuestion: Int, CaseIterable {
    case level, goal, race, days, time, equipment, units, division, constraints, reminders
}

struct OnboardingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AccessibilityFocusState private var headingFocused: Bool
    let repository: TrainingRepository
    var isReview = false
    /// Called after first-run answers are saved; the root then shows the paywall.
    var onFinished: (() -> Void)?
    @State private var page = 0
    @State private var movingForward = true
    @State private var preferences: AthletePreferences
    @State private var journey: TrainingJourney
    @State private var rebuildStarters: Bool
    @State private var pushAnswer: Bool?
    private var lastPage: Int { ONBOARDING_SCREENS - 1 }
    private var question: OnboardingQuestion { OnboardingQuestion(rawValue: page) ?? .level }

    init(repository: TrainingRepository, isReview: Bool = false, initialPage: Int = 0, onFinished: (() -> Void)? = nil) {
        self.repository = repository
        self.isReview = isReview
        self.onFinished = onFinished
        _preferences = State(initialValue: repository.preferences)
        var journey = repository.state.journey ?? TrainingJourney()
        if journey.constraints == nil && isReview { journey.constraints = [] }
        if initialPage == 2, journey.raceIntent == nil {
            journey.raceIntent = .booked
            journey.raceDate = Calendar.current.date(byAdding: .weekOfYear, value: 8, to: Date())
        }
        _journey = State(initialValue: journey)
        _page = State(initialValue: min(max(0, initialPage), ONBOARDING_SCREENS - 1))
        _rebuildStarters = State(initialValue: repository.createdFreshData && !isReview)
        _pushAnswer = State(initialValue: isReview ? PushService.hasConsent : nil)
    }

    var body: some View {
        VStack(spacing: 0) {
            navigation
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if page == 0 && !isReview { OnboardingIntroHeader() }
                        heading
                        pageContent
                        if let error = repository.storageError {
                            Label(error, systemImage: "exclamationmark.triangle").font(.body).foregroundStyle(TrainingTheme.danger)
                        }
                    }
                    .padding(TrainingLayout.gutter).frame(maxWidth: 560).frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
                .id(page)
                .transition(pageTransition)
            }
        }
        .safeAreaInset(edge: .bottom) { bottomBar }
        .background { TrainingBackdrop() }
        .trainingScreen()
        .interactiveDismissDisabled(!isReview)
        .onChange(of: page) { _, _ in headingFocused = true }
    }

    // MARK: Chrome

    private var pageTransition: AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(
            insertion: .offset(x: movingForward ? 28 : -28).combined(with: .opacity),
            removal: .offset(x: movingForward ? -28 : 28).combined(with: .opacity))
    }
    private var navigation: some View {
        HStack(spacing: 12) {
            if page > 0 {
                Button { move(to: page - 1) } label: {
                    Image(systemName: "chevron.left").font(.body.weight(.bold))
                        .frame(width: 44, height: 44)
                        .background(TrainingTheme.surface, in: Circle())
                        .overlay(Circle().strokeBorder(TrainingTheme.border))
                }
                .buttonStyle(TrainingCardButtonStyle())
                .accessibilityLabel("Previous question")
            } else {
                BrandMark(size: 40).frame(width: 44, height: 44)
            }
            HStack(spacing: 4) {
                ForEach(0..<ONBOARDING_SCREENS, id: \.self) { step in
                    Capsule().fill(step <= page ? AnyShapeStyle(TrainingTheme.actionGradient) : AnyShapeStyle(TrainingTheme.border))
                        .frame(height: 5)
                }
            }
            .accessibilityElement(children: .ignore).accessibilityLabel("Question \(page + 1) of \(ONBOARDING_SCREENS)")
            if isReview {
                Button("Cancel") { dismiss() }.font(.subheadline.weight(.semibold)).frame(minHeight: 44)
            } else {
                Button("Skip") { finish(useCurrentSetup: true) }
                    .font(.subheadline.weight(.semibold)).foregroundStyle(TrainingTheme.secondary)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel("Skip setup and use the default plan")
            }
        }
        .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 4)
    }
    private var bottomBar: some View {
        VStack(spacing: 8) {
            Button {
                if page < lastPage { move(to: page + 1) }
                else { finish(useCurrentSetup: false) }
            } label: {
                Label(page == lastPage ? (isReview ? "Save my answers" : "Build my plan") : "Continue",
                      systemImage: page == lastPage ? "checkmark" : "arrow.right")
            }
            .buttonStyle(TrainingButtonStyle(.primary, height: 58))
            .disabled(!canContinue)
            Text(footnote).font(.caption).foregroundStyle(TrainingTheme.secondary).multilineTextAlignment(.center)
        }
        .padding(.horizontal, TrainingLayout.gutter).padding(.top, 12).padding(.bottom, 8)
        .background(TrainingTheme.background.opacity(0.96))
    }
    private var canContinue: Bool {
        switch question {
        case .race: journey.raceIntent != nil
        case .division: journey.division != nil
        case .reminders: pushAnswer != nil
        default: true
        }
    }
    private var footnote: String {
        switch question {
        case .race where journey.raceIntent == nil, .division where journey.division == nil: "Pick one to continue."
        case .reminders where pushAnswer == nil: "Choose yes or not now. You can change it in Profile."
        case .reminders: "You can change any answer later in Profile."
        default: "About a minute. Every answer shapes your plan."
        }
    }

    // MARK: Questions

    private var heading: some View {
        VStack(alignment: .leading, spacing: 10) {
            Eyebrow(text: "Question \(page + 1) of \(ONBOARDING_SCREENS)", color: TrainingTheme.accent)
            Text(title).trainingTitle()
                .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
            Text(detail).font(.body).foregroundStyle(TrainingTheme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
    private var title: String {
        switch question {
        case .level: "Where are you starting?"
        case .goal: "What’s the main goal?"
        case .race: "Is there a race on the calendar?"
        case .days: "How many days a week?"
        case .time: "How long per session?"
        case .equipment: "What can you train with?"
        case .units: "Metres or yards?"
        case .division: "How heavy do you like it?"
        case .constraints: "Anything to work around?"
        case .reminders: "Want a nudge on training days?"
        }
    }
    private var detail: String {
        switch question {
        case .level: "No test to pass. Pick what feels right today; you can change it anytime."
        case .goal: "Your goal shapes the mix of running, strength and station work."
        case .race: "A date lets Today count down to race day. No race is completely fine."
        case .days: "A flexible aim, never a streak. Rest days don’t cost points or badges."
        case .time: "We fit rounds to the time you have. Your pace decides the rest."
        case .equipment: "Pick everything you can reach. Nothing selected means bodyweight alternatives."
        case .units: "Distances and loads use this everywhere. Saved results never change."
        case .division: "Sets the tone for sled, carry and lunge work. Loads still follow your level."
        case .constraints: "Optional. We’ll keep it in mind and remind you to scale. This isn’t medical advice."
        case .reminders: "We can remind you about planned sessions and new plan weeks. No spam."
        }
    }
    @ViewBuilder private var pageContent: some View {
        switch question {
        case .level: levelChoices
        case .goal: goalChoices
        case .race: raceChoices
        case .days: dayChoices
        case .time: timeChoices
        case .equipment: equipmentChoices
        case .units: unitChoices
        case .division: divisionChoices
        case .constraints: constraintChoices
        case .reminders: reminders
        }
    }
    private var levelChoices: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(AthleteLevel.allCases) { level in
                ChoiceRow(title: level.title, detail: level.detail, symbol: levelSymbol(level), selected: preferences.level == level) {
                    withAnimation(selectionAnimation) { preferences.level = level }
                }
            }
            SafetyNote().padding(.top, 4)
        }
    }
    private var goalChoices: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(TrainingGoal.allCases) { goal in
                ChoiceRow(title: goal.title, detail: goal.detail, symbol: goalSymbol(goal), selected: journey.goal == goal) {
                    withAnimation(selectionAnimation) { journey.goal = goal }
                }
            }
        }
    }
    private var raceChoices: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(RaceIntent.allCases) { intent in
                ChoiceRow(title: intent.title, detail: intent.detail, symbol: intent.symbol, selected: journey.raceIntent == intent) {
                    withAnimation(selectionAnimation) {
                        journey.raceIntent = intent
                        if intent == .booked, journey.raceDate == nil {
                            journey.raceDate = Calendar.current.date(byAdding: .weekOfYear, value: 8, to: Date())
                        }
                    }
                }
            }
            if journey.raceIntent == .booked {
                DatePicker("Race day", selection: Binding(
                    get: { journey.raceDate ?? Date() },
                    set: { journey.raceDate = $0 }), in: Date()..., displayedComponents: .date)
                    .font(.headline).frame(minHeight: 48)
                    .trainingPanel(padding: 16)
                    .transition(.opacity)
            }
        }
    }
    private var dayChoices: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
            ForEach(1...4, id: \.self) { days in
                BigChoiceTile(value: days == 4 ? "4+" : "\(days)", label: days == 1 ? "day a week" : "days a week",
                              detail: dayDetail(days), selected: journey.weeklyDays == days) {
                    withAnimation(selectionAnimation) { journey.weeklyDays = days }
                }
            }
        }
    }
    private var timeChoices: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
            ForEach(timeOptions, id: \.self) { minutes in
                BigChoiceTile(value: "\(minutes)", label: "minutes", detail: timeDetail(minutes),
                              selected: preferences.timeBudget == minutes) {
                    withAnimation(selectionAnimation) { preferences.timeBudget = minutes }
                }
            }
        }
    }
    private var timeOptions: [Int] {
        [15, 25, 40].contains(preferences.timeBudget) ? [15, 25, 40] : [15, 25, 40, preferences.timeBudget].sorted()
    }
    private var equipmentChoices: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Equipment.allCases) { item in
                ChoiceRow(title: item.title, symbol: equipmentSymbol(item), multiSelect: true,
                          selected: preferences.equipment.contains(item)) {
                    withAnimation(selectionAnimation) {
                        if preferences.equipment.contains(item) { preferences.equipment.remove(item) }
                        else { preferences.equipment.insert(item) }
                    }
                }
            }
            if preferences.equipment.isEmpty {
                Label("Bodyweight plan: workouts swap in alternatives for every station.", systemImage: "figure.walk")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(TrainingTheme.success)
            }
        }
    }
    private var unitChoices: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(UnitSystem.allCases) { unit in
                ChoiceRow(title: unit.title, symbol: unit == .metric ? "ruler" : "ruler.fill", selected: preferences.units == unit) {
                    withAnimation(selectionAnimation) { preferences.units = unit }
                }
            }
        }
    }
    private var divisionChoices: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(DivisionPreference.allCases) { division in
                ChoiceRow(title: division.title, detail: division.detail, symbol: division.symbol, selected: journey.division == division) {
                    withAnimation(selectionAnimation) { journey.division = division }
                }
            }
        }
    }
    private var constraintChoices: some View {
        VStack(alignment: .leading, spacing: 10) {
            ChoiceRow(title: "Nothing to flag", symbol: "checkmark.shield", selected: (journey.constraints ?? []).isEmpty) {
                withAnimation(selectionAnimation) { journey.constraints = [] }
            }
            ForEach(TrainingConstraint.allCases) { item in
                ChoiceRow(title: item.title, symbol: "bandage", multiSelect: true,
                          selected: journey.constraints?.contains(item) == true) {
                    withAnimation(selectionAnimation) {
                        var set = journey.constraints ?? []
                        if set.contains(item) { set.remove(item) } else { set.insert(item) }
                        journey.constraints = set
                    }
                }
            }
            Text("Scale any movement, take extra rest, and stop if something hurts. If you have an injury or a medical condition, check with a professional before you start.")
                .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
        }
    }
    private var reminders: some View {
        VStack(alignment: .leading, spacing: 12) {
            ChoiceRow(title: "Yes, remind me", detail: "You’ll see Apple’s permission prompt next.", symbol: "bell.badge.fill",
                      selected: pushAnswer == true) {
                pushAnswer = true
                Task { _ = await PushService.optIn() }
            }
            ChoiceRow(title: "Not now", symbol: "bell.slash", selected: pushAnswer == false) {
                pushAnswer = false
                PushService.optOut()
            }
            if repository.active == nil && (isReview || !repository.createdFreshData) {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle("Apply answers to starter workouts", isOn: $rebuildStarters).font(.headline)
                    Text(rebuildStarters
                         ? "This rebuilds the starter templates and replaces any template edits. Saved sessions are never changed."
                         : "Your current workout templates stay exactly as they are. Adjust any workout later to apply your new answers.")
                        .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                }
                .trainingPanel(padding: 16)
                .padding(.top, 6)
            }
            Text("Apple Health and Apple Watch are not connected in this version. Your training stays on this iPhone.")
                .font(.footnote).foregroundStyle(TrainingTheme.secondary).padding(.top, 4)
        }
    }

    // MARK: Helpers

    private func levelSymbol(_ level: AthleteLevel) -> String {
        switch level {
        case .beginner: "leaf.fill"
        case .regular: "figure.run"
        case .experienced: "flame.fill"
        }
    }
    private func goalSymbol(_ goal: TrainingGoal) -> String {
        switch goal {
        case .feelFitter: "heart.fill"
        case .buildRoutine: "calendar"
        case .raceReady: "flag.checkered"
        }
    }
    private func equipmentSymbol(_ item: Equipment) -> String {
        switch item {
        case .runningSpace: "figure.run"
        case .kettlebell: "dumbbell.fill"
        case .rower: "figure.rower"
        case .skiErg: "figure.skiing.crosscountry"
        case .sandbag: "bag.fill"
        case .wallBall: "basketball.fill"
        case .sled: "figure.strengthtraining.functional"
        }
    }
    private func dayDetail(_ days: Int) -> String {
        switch days {
        case 1: "A gentle start"
        case 2: "Room to recover"
        case 3: "The sweet spot"
        default: "Race build"
        }
    }
    private func timeDetail(_ minutes: Int) -> String {
        switch minutes {
        case ..<20: "Quick and focused"
        case ..<30: "Most popular"
        default: "Longer blocks"
        }
    }
    private var selectionAnimation: Animation? { reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.85) }
    private func move(to newPage: Int) {
        movingForward = newPage > page
        withAnimation(selectionAnimation) { page = newPage }
    }
    private func finish(useCurrentSetup: Bool) {
        let profile = useCurrentSetup ? (repository.state.journey ?? TrainingJourney()) : journey
        let prefs = useCurrentSetup ? repository.preferences : preferences
        let rebuild = useCurrentSetup ? repository.createdFreshData && !isReview : rebuildStarters
        guard repository.completeOnboarding(preferences: prefs, journey: profile, rebuildStarters: rebuild) else { return }
        if isReview { dismiss() } else { onFinished?() }
    }
}

/// Large square answer used for days and minutes.
private struct BigChoiceTile: View {
    let value: String
    let label: String
    let detail: String
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(value).font(.trainingNumber(48, relativeTo: .largeTitle))
                    Spacer()
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.title3).foregroundStyle(selected ? TrainingTheme.accent : TrainingTheme.border)
                }
                Text(label.uppercased()).font(.caption.weight(.bold)).tracking(1)
                Text(detail).font(.caption).foregroundStyle(TrainingTheme.secondary)
            }
            .foregroundStyle(TrainingTheme.primary)
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? TrainingTheme.accentSoft : TrainingTheme.surface,
                        in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(selected ? TrainingTheme.accent : TrainingTheme.border, lineWidth: selected ? 1.5 : 1))
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(label). \(detail)")
        .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
    }
}
