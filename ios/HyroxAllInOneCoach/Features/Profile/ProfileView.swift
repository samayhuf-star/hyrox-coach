import SwiftUI

/// Every setting in one place. Changes save immediately; nothing here needs a Save button.
struct ProfileView: View {
    @Environment(PlusPurchaseStore.self) private var plus
    @Environment(CoachStore.self) private var coach
    @AppStorage(TrainingAppearance.storageKey) private var appearance = TrainingAppearance.dark.rawValue
    let repository: TrainingRepository
    let actions: ShellActions
    @State private var remindersOn = PushService.hasConsent
    @State private var askingReminders = false

    private var journey: TrainingJourney { repository.state.journey ?? TrainingJourney() }
    private var preferences: AthletePreferences { repository.preferences }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                journeyCard
                membershipCard
                coachCard
                settingsGroup("Workout") {
                    pickerRow(title: "Units", symbol: "ruler", selection: preferenceBinding(\.units)) {
                        ForEach(UnitSystem.allCases) { Text($0.title).tag($0) }
                    }
                    divider
                    toggleRow(title: "Haptic transitions", symbol: "iphone.radiowaves.left.and.right", isOn: preferenceBinding(\.haptics))
                    divider
                    toggleRow(title: "Sound transitions", symbol: "speaker.wave.2.fill", isOn: preferenceBinding(\.sound))
                } footer: {
                    "Distance and load convert for display only. Cues play when a step changes while the app is open; there are no background voice cues."
                }
                settingsGroup("App") {
                    pickerRow(title: "Appearance", symbol: "circle.lefthalf.filled", selection: $appearance) {
                        ForEach(TrainingAppearance.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    if PushService.isConfigured {
                        divider
                        toggleRow(title: "Training reminders", symbol: "bell.badge.fill", isOn: reminderBinding)
                            .disabled(askingReminders)
                    }
                } footer: {
                    PushService.isConfigured
                        ? "Reminders are optional. Turning them off stops them straight away."
                        : "Dark is the default look. Light mode keeps the same gold accents."
                }
                settingsGroup("Your plan") {
                    linkRow(title: "Review my setup", symbol: "person.crop.circle.badge.questionmark") { actions.open(.setupReview) }
                    divider
                    linkRow(title: "Weekly rhythm & rewards", symbol: "calendar.badge.clock") { actions.open(.journey) }
                    divider
                    linkRow(title: "Session history", symbol: "clock.arrow.circlepath") { actions.open(.history) }
                }
                settingsGroup("Privacy & legal") {
                    linkRow(title: "Privacy", symbol: "hand.raised.fill") { actions.open(.privacy) }
                    divider
                    Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                        rowLabel(title: "Terms of Use", symbol: "doc.text.fill", trailing: "arrow.up.right")
                    }
                    divider
                    Button { Task { await plus.restore() } } label: {
                        rowLabel(title: plus.isWorking ? "Restoring…" : "Restore purchases", symbol: "arrow.clockwise", trailing: nil)
                    }
                    .disabled(plus.isWorking)
                } footer: {
                    plus.message ?? "Purchases are handled by the App Store. Restore brings back Hybrid Plus on a new device."
                }
                dataCard
                if let error = repository.storageError {
                    Label(error, systemImage: "exclamationmark.triangle").font(.subheadline).foregroundStyle(TrainingTheme.danger)
                }
                Text("Hybrid Trainer is an independent training app and is not affiliated with, endorsed by or sponsored by HYROX.")
                    .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            }
            .padding(.horizontal, TrainingLayout.gutter).padding(.top, 8).padding(.bottom, 24)
            .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .onAppear { remindersOn = PushService.hasConsent }
    }

    // MARK: Sections

    private var header: some View {
        HStack(spacing: 14) {
            BrandMark(size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text("Profile").trainingTitle()
                Text("\(preferences.level.title) · \(journey.goal.title)")
                    .font(.subheadline).foregroundStyle(TrainingTheme.secondary).lineLimit(2)
            }
            Spacer(minLength: 0)
        }
    }

    private var journeyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Your setup").font(.headline)
                Spacer()
                Button("Edit") { actions.open(.setupReview) }
                    .font(.subheadline.weight(.bold)).frame(minHeight: 44)
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                fact("Days a week", "\(journey.weeklyDays)", symbol: "calendar")
                fact("Session length", "\(preferences.timeBudget) min", symbol: "timer")
                fact("Race", raceText, symbol: "flag.checkered")
                fact("Division", journey.division?.title ?? "Not set", symbol: "scalemass.fill")
            }
            if let constraints = journey.constraints, !constraints.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("WORKING AROUND").font(.caption2.weight(.heavy)).tracking(1).foregroundStyle(TrainingTheme.secondary)
                    Text(constraints.map(\.title).sorted().joined(separator: " · "))
                        .font(.subheadline).fixedSize(horizontal: false, vertical: true)
                }
            }
            Text("Equipment: \(preferences.equipment.isEmpty ? "None" : Equipment.allCases.filter { preferences.equipment.contains($0) }.map(\.title).joined(separator: ", "))")
                .font(.caption).foregroundStyle(TrainingTheme.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .trainingPanel()
    }
    private var raceText: String {
        if let days = journey.daysToRace() { return days == 0 ? "Today" : "In \(days) days" }
        return journey.raceIntent.map { intent in
            switch intent {
            case .booked: "Booked"
            case .soon: "Soon"
            case .someday: "Someday"
            case .trainingOnly: "No race"
            }
        } ?? "Not set"
    }
    private func fact(_ title: String, _ value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title.uppercased(), systemImage: symbol).font(.caption2.weight(.heavy)).tracking(0.6)
                .foregroundStyle(TrainingTheme.secondary).lineLimit(1)
            Text(value).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TrainingTheme.inset, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var membershipCard: some View {
        Button { actions.open(.plus) } label: {
            HStack(spacing: 14) {
                BrandHalo(size: 52)
                VStack(alignment: .leading, spacing: 3) {
                    Text(plus.isPlus ? "Hybrid Plus is active" : "Try Hybrid Plus").font(.headline).foregroundStyle(TrainingTheme.primary)
                    Text(membershipDetail).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(TrainingTheme.secondary)
            }
            .padding(16)
            .background { TrainingGlow(intensity: 0.6) }
            .clipShape(RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous)
                .strokeBorder(plus.isPlus ? TrainingTheme.accent.opacity(0.5) : TrainingTheme.border))
        }
        .buttonStyle(TrainingCardButtonStyle())
    }
    private var membershipDetail: String {
        guard plus.isPlus else { return "Custom workout builder and progress insights. Daily training stays free." }
        if let expiration = plus.expiration {
            let date = expiration.formatted(date: .abbreviated, time: .omitted)
            return plus.willRenew ? "Renews \(date)" : "Access until \(date)"
        }
        return "Thanks for supporting Hybrid Trainer."
    }

    private var coachCard: some View {
        Button { actions.open(.coach) } label: {
            HStack(spacing: 14) {
                SymbolTile(symbol: "bubble.left.and.text.bubble.right.fill", tone: .neutral, size: 48)
                VStack(alignment: .leading, spacing: 3) {
                    Text("AI Coach").font(.headline).foregroundStyle(TrainingTheme.primary)
                    Text(coach.account.userId == nil ? "Optional. Sign in with your email to ask training questions."
                                                     : "Signed in as \(coach.account.email)")
                        .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                        .multilineTextAlignment(.leading).lineLimit(2)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(TrainingTheme.secondary)
            }
            .trainingPanel(padding: 16)
        }
        .buttonStyle(TrainingCardButtonStyle())
    }

    private var dataCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Your data stays on this iPhone", systemImage: "lock.iphone").font(.headline)
            Text("Workouts, history and your active session are saved on this device, with no account needed. This version does not connect to Apple Health or Apple Watch.")
                .font(.subheadline).foregroundStyle(TrainingTheme.secondary).fixedSize(horizontal: false, vertical: true)
            Text("Starter workouts are general fitness guidance, not medical advice or personalised coaching. Check with a doctor before starting a new programme if you have a health condition.")
                .font(.subheadline).foregroundStyle(TrainingTheme.secondary).fixedSize(horizontal: false, vertical: true)
            SafetyNote()
        }
        .trainingPanel()
    }

    // MARK: Rows

    private var divider: some View { Divider().overlay(TrainingTheme.border).padding(.leading, 52) }

    private func settingsGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        settingsGroup(title, content: content, footer: { nil })
    }
    private func settingsGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content, footer: () -> String?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: title).padding(.leading, 4)
            VStack(spacing: 0) { content() }
                .padding(.horizontal, 14).padding(.vertical, 4)
                .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous).strokeBorder(TrainingTheme.border))
            if let footer = footer() {
                Text(footer).font(.footnote).foregroundStyle(TrainingTheme.secondary).padding(.horizontal, 4)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
    private func rowIcon(_ symbol: String) -> some View {
        Image(systemName: symbol).font(.body.weight(.semibold)).foregroundStyle(TrainingTheme.accent)
            .frame(width: 36, height: 36)
            .background(TrainingTheme.accentSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .accessibilityHidden(true)
    }
    private func rowLabel(title: String, symbol: String, trailing: String?) -> some View {
        HStack(spacing: 14) {
            rowIcon(symbol)
            Text(title).font(.body).foregroundStyle(TrainingTheme.primary)
            Spacer(minLength: 8)
            if let trailing {
                Image(systemName: trailing).font(.footnote.weight(.bold)).foregroundStyle(TrainingTheme.secondary)
            }
        }
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }
    private func linkRow(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { rowLabel(title: title, symbol: symbol, trailing: "chevron.right") }
            .buttonStyle(.plain)
    }
    private func toggleRow(title: String, symbol: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            HStack(spacing: 14) { rowIcon(symbol); Text(title).font(.body) }
        }
        .tint(TrainingTheme.accent)
        .frame(minHeight: 52)
    }
    private func pickerRow<Value: Hashable, Options: View>(title: String, symbol: String, selection: Binding<Value>,
                                                          @ViewBuilder options: () -> Options) -> some View {
        HStack(spacing: 14) {
            rowIcon(symbol)
            Text(title).font(.body)
            Spacer(minLength: 8)
            Picker(title, selection: selection) { options() }
                .pickerStyle(.menu).labelsHidden().tint(TrainingTheme.accent)
        }
        .frame(minHeight: 52)
    }

    // MARK: Bindings

    /// Reads from and saves straight to the repository.
    /// The key path is `& Sendable` because Binding's get/set closures are `@Sendable` under Swift 6.
    private func preferenceBinding<Value>(_ keyPath: WritableKeyPath<AthletePreferences, Value> & Sendable) -> Binding<Value> {
        Binding(
            get: { repository.preferences[keyPath: keyPath] },
            set: { value in
                var next = repository.preferences
                next[keyPath: keyPath] = value
                _ = repository.savePreferences(next)
            }
        )
    }
    private var reminderBinding: Binding<Bool> {
        Binding(
            get: { remindersOn },
            set: { on in
                if on {
                    askingReminders = true
                    Task {
                        remindersOn = await PushService.optIn()
                        askingReminders = false
                    }
                } else {
                    PushService.optOut()
                    remindersOn = false
                }
            }
        )
    }
}
