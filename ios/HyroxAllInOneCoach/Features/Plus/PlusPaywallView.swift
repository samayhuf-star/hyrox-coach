import SwiftUI
import RevenueCat
import StoreKit

/// Full-screen Hybrid Plus paywall. The same view closes onboarding and opens from anywhere in the app.
struct PlusPaywallView: View {
    enum Presentation { case sheet, onboarding }
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(PlusPurchaseStore.self) private var store
    @State private var selectedID = "$rc_annual"
    @State private var showingPrivacy = false
    @State private var showingManagement = false
    var focus: PlusFeature?
    var presentation: Presentation
    var onClose: (() -> Void)?

    init(focus: PlusFeature? = nil, presentation: Presentation = .sheet, onClose: (() -> Void)? = nil) {
        self.focus = focus
        self.presentation = presentation
        self.onClose = onClose
    }

    private var selected: Package? { store.packages.first { $0.identifier == selectedID } }
    private var onboarding: Bool { presentation == .onboarding }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                hero
                if PlusPurchaseStore.isTestStore { testNotice }
                if store.isPlus { membership } else { benefits; plans }
                FreePlusComparison()
                policies
            }
            .padding(.horizontal, TrainingLayout.gutter).padding(.top, 4).padding(.bottom, 12)
            .frame(maxWidth: 620).frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) { actionBar }
        .background { TrainingBackdrop() }
        .sheet(isPresented: $showingPrivacy) { PlusPrivacyView() }
        .manageSubscriptionsSheet(isPresented: $showingManagement)
        .interactiveDismissDisabled(store.isWorking || onboarding)
        .trainingScreen()
        .task { await store.loadPlans(); chooseAvailablePlan() }
        .onChange(of: store.packages.map(\.identifier)) { _, _ in chooseAvailablePlan() }
        .onChange(of: store.isPlus) { _, isPlus in
            // After a purchase or restore during onboarding, go straight to Today.
            if isPlus && onboarding { close() }
        }
    }

    // MARK: Sections

    private var topBar: some View {
        HStack {
            if onboarding {
                Button("Restore") { Task { await store.restore() } }
                    .font(.subheadline.weight(.semibold)).foregroundStyle(TrainingTheme.secondary)
                    .frame(minHeight: 44).disabled(store.isWorking)
                Spacer()
                Button(store.isPlus ? "Continue" : "Not now", action: close)
                    .font(.subheadline.weight(.bold)).foregroundStyle(TrainingTheme.primary)
                    .padding(.horizontal, 14).frame(minHeight: 44)
                    .background(TrainingTheme.surface, in: Capsule())
                    .overlay(Capsule().strokeBorder(TrainingTheme.border))
                    .disabled(store.isWorking)
                    .accessibilityLabel(store.isPlus ? "Continue to Today" : "Not now, continue with the free plan")
            } else {
                Spacer()
                CircleIconButton(symbol: "xmark", label: "Close") { close() }
                    .disabled(store.isWorking)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 6)
    }

    /// "Train free for 7 days." when a plan offers this customer a trial.
    private var trialHeadline: String? {
        store.orderedPackages.compactMap { store.trialLength(for: $0) }.first.map { "Train free for \($0)." }
    }
    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                BrandHalo(size: 72)
                PlusBadge()
                Spacer()
            }
            Text(store.isPlus ? "You’re on Plus." : (trialHeadline ?? "Train like a hybrid athlete."))
                .trainingTitle()
                .accessibilityAddTraits(.isHeader)
            Text(focus?.pitch ?? "Build your own sessions and see the bigger picture of your training.")
                .font(.body).foregroundStyle(TrainingTheme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .trainingReveal()
    }
    private var benefits: some View {
        VStack(alignment: .leading, spacing: 16) {
            PlusBenefitRow(symbol: "square.stack.3d.up.fill", title: "Build a session that fits you",
                           detail: "Choose movements, targets and rest. Add warm-up, repeated rounds and cool down. Save and reuse your own workouts.")
            PlusBenefitRow(symbol: "chart.bar.xaxis", title: "See your progress in context",
                           detail: "Weekly training minutes over 4, 8 or 12 weeks, your workout balance and how sessions felt.")
        }
        .trainingPanel()
    }
    private var testNotice: some View {
        Label("Preview test store · Simulated purchases only. No real charges.", systemImage: "testtube.2")
            .font(.subheadline).foregroundStyle(TrainingTheme.rest).trainingPanel(padding: 14)
    }
    @ViewBuilder private var plans: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Choose your plan", subtitle: "Every plan includes every Plus feature.")
            if store.isLoading && store.packages.isEmpty {
                HStack(spacing: 12) { ProgressView(); Text("Loading plans from the App Store…").font(.body) }
                    .frame(maxWidth: .infinity, minHeight: 60)
            } else if store.packages.isEmpty {
                StatusPill(text: "7-day free trial where the App Store offers one", symbol: "gift.fill", tone: .success)
                VStack(spacing: 10) {
                    ForEach(FallbackPlan.all) { plan in fallbackRow(plan) }
                }
                Text("Prices couldn’t load right now, so these are guide prices in US dollars. The App Store shows your local price, and any free trial you’re eligible for, before you pay. Nothing is charged here.")
                    .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            } else {
                ForEach(store.orderedPackages, id: \.identifier) { package in planRow(package) }
            }
            if let message = store.message { Text(message).font(.subheadline).foregroundStyle(TrainingTheme.secondary) }
        }
    }
    private func planTitle(_ package: Package) -> String {
        switch package.packageType {
        case .annual: return "Yearly"
        case .weekly: return "Weekly"
        case .lifetime: return "Lifetime"
        default: return "Monthly"
        }
    }
    private func planPeriod(_ package: Package) -> String? {
        switch package.packageType {
        case .annual: return "year"
        case .weekly: return "week"
        case .lifetime: return nil
        default: return "month"
        }
    }
    private func planDetail(_ package: Package) -> String {
        switch package.packageType {
        case .annual: return "12 months of Hybrid Plus · Renews automatically"
        case .weekly: return "One week at a time · Renews automatically"
        case .lifetime: return "Pay once. Keep Hybrid Plus. No renewal"
        default: return "One month at a time · Renews automatically"
        }
    }
    private func billingLine(_ package: Package) -> String {
        let price = package.storeProduct.localizedPriceString
        guard let period = planPeriod(package) else { return "\(price) charged once. Not a subscription; nothing to cancel." }
        if let trial = store.trialLength(for: package) {
            return "Free for \(trial), then \(price) every \(period). Auto-renews; cancel in Apple subscription settings at least 24 hours before the trial ends to avoid being charged."
        }
        return "\(price) billed every \(period). Auto-renews; cancel in Apple subscription settings."
    }
    private func planRow(_ package: Package) -> some View {
        let chosen = selectedID == package.identifier
        let price = package.storeProduct.localizedPriceString
        let priceLine = planPeriod(package).map { "\(price) / \($0)" } ?? "\(price) once"
        let trial = store.trialLength(for: package)
        return Button {
            withAnimation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.85)) { selectedID = package.identifier }
        } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: chosen ? "checkmark.circle.fill" : "circle")
                    .font(.title2).foregroundStyle(chosen ? TrainingTheme.accent : TrainingTheme.border)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(planTitle(package)).font(.headline)
                        if let trial { StatusPill(text: "\(trial) free", tone: .success) }
                        if let savings = store.savings(for: package), savings > 0 { StatusPill(text: "Save ≈\(savings)%") }
                    }
                    Text(priceLine).font(.trainingNumber(26, relativeTo: .title2))
                    if let trial {
                        Text("\(trial) free, then \(priceLine)")
                            .font(.subheadline.weight(.semibold)).foregroundStyle(TrainingTheme.success)
                    }
                    if let equivalent = store.monthlyEquivalent(for: package) {
                        Text("About \(equivalent) a month · billed yearly")
                            .font(.subheadline.weight(.medium)).foregroundStyle(TrainingTheme.accent)
                    }
                    Text(planDetail(package)).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                    if let savings = store.savings(for: package), savings > 0 {
                        Text("About \(savings)% less than 12 monthly payments.")
                            .font(.footnote).foregroundStyle(TrainingTheme.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(18)
            .background(chosen ? TrainingTheme.accentSoft : TrainingTheme.surface,
                        in: RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous)
                .strokeBorder(chosen ? TrainingTheme.accent : TrainingTheme.border, lineWidth: chosen ? 2 : 1))
        }
        .buttonStyle(TrainingCardButtonStyle()).foregroundStyle(TrainingTheme.primary)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(chosen ? [.isSelected, .isButton] : .isButton)
    }
    private func fallbackRow(_ plan: FallbackPlan) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "circle.dashed").font(.title2).foregroundStyle(TrainingTheme.border).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(plan.title).font(.headline)
                Text(plan.price).font(.trainingNumber(24, relativeTo: .title3))
                Text(plan.detail).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous).strokeBorder(TrainingTheme.border))
        .accessibilityElement(children: .combine)
    }
    private var membership: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Hybrid Plus is active", systemImage: "checkmark.seal.fill").font(.title3.weight(.bold))
                .foregroundStyle(TrainingTheme.success)
            Text("Your builder and progress insights are unlocked. Thank you for supporting Hybrid Trainer.").font(.body)
            if store.expiration == nil { Text("Lifetime access. Nothing renews.").font(.subheadline).foregroundStyle(TrainingTheme.secondary) }
            if let date = store.expiration {
                Text("\(store.willRenew ? "Renews" : "Access until") \(date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
            }
            Button("Manage subscription") { showingManagement = true }.font(.headline).frame(minHeight: 44)
            if let message = store.message { Text(message).font(.subheadline) }
        }
        .trainingPanel()
    }
    private var actionBar: some View {
        VStack(spacing: 8) {
            if store.isWorking || store.isLoading {
                HStack { ProgressView(); Text(store.isWorking ? "Waiting for confirmation…" : "Loading plans…") }
                    .font(.headline).frame(maxWidth: .infinity, minHeight: 58)
            } else if store.isPlus {
                Button(onboarding ? "Start training" : "Enjoy Hybrid Plus", action: close)
                    .buttonStyle(TrainingButtonStyle(.primary, height: 58))
            } else if let selected {
                Button {
                    Task { await store.purchase(selected) }
                } label: {
                    Label(PlusPurchaseStore.isTestStore ? "Test Hybrid Plus purchase"
                          : (store.trialLength(for: selected) != nil ? "Start free trial" : "Get Hybrid Plus"),
                          systemImage: "sparkles")
                }
                .buttonStyle(TrainingButtonStyle(.primary, height: 58))
                Text(billingLine(selected))
                    .font(.caption).foregroundStyle(TrainingTheme.secondary).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Button("Try loading plans again") { Task { await store.loadPlans() } }
                    .buttonStyle(TrainingButtonStyle(.primary, height: 58))
            }
            if !store.isPlus {
                Button(onboarding ? "Continue with the free plan" : "Keep training for free", action: close)
                    .font(.subheadline.weight(.semibold)).foregroundStyle(TrainingTheme.secondary)
                    .frame(minHeight: 44).disabled(store.isWorking)
            }
        }
        .padding(.horizontal, TrainingLayout.gutter).padding(.top, 12).padding(.bottom, 6)
        .frame(maxWidth: 620).frame(maxWidth: .infinity)
        .background(TrainingTheme.background.opacity(0.97))
        .overlay(alignment: .top) { Rectangle().fill(TrainingTheme.border).frame(height: 1) }
    }
    private var policies: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text((store.hasTrialOffer ? "A free trial becomes a paid subscription unless canceled at least 24 hours before the trial ends. " : "") + "Subscriptions renew automatically unless canceled at least 24 hours before the current period ends. Payment is charged at confirmation, or when a free trial ends. Lifetime is a one-time purchase. Manage or cancel in your Apple account settings.")
                .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            Text("Your saved workouts and history remain yours if you cancel. Creating or editing custom templates and viewing Plus insights require active Plus access.")
                .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { policyButtons }
                VStack(alignment: .leading, spacing: 6) { policyButtons }
            }
            .font(.subheadline.weight(.semibold))
            Text("Apple Health, Watch tracking and personalized coaching are not included.")
                .font(.footnote).foregroundStyle(TrainingTheme.secondary)
        }
    }
    @ViewBuilder private var policyButtons: some View {
        if !store.isWorking {
            Button("Restore purchases") { Task { await store.restore() } }.frame(minHeight: 44)
        }
        Link("Terms", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!).frame(minHeight: 44)
        Button("Privacy") { showingPrivacy = true }.frame(minHeight: 44)
    }
    private func chooseAvailablePlan() {
        if selected == nil { selectedID = store.orderedPackages.first?.identifier ?? "$rc_annual" }
    }
    private func close() {
        if let onClose { onClose() } else { dismiss() }
    }
}

/// Guide prices shown only when the App Store can't return real ones. Never used for purchases.
private struct FallbackPlan: Identifiable {
    let id: String
    let title: String
    let price: String
    let detail: String
    static let all: [FallbackPlan] = [
        FallbackPlan(id: "yearly", title: "Yearly", price: "$29.99 / year", detail: "12 months of Hybrid Plus · Renews automatically"),
        FallbackPlan(id: "monthly", title: "Monthly", price: "$5.99 / month", detail: "One month at a time · Renews automatically"),
        FallbackPlan(id: "weekly", title: "Weekly", price: "$2.99 / week", detail: "One week at a time · Renews automatically"),
        FallbackPlan(id: "lifetime", title: "Lifetime", price: "$39.99 once", detail: "Pay once. Keep Hybrid Plus. No renewal")
    ]
}
