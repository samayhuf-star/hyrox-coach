import SwiftUI
import RevenueCat
import StoreKit

struct PlusPaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(PlusPurchaseStore.self) private var store
    @State private var selectedKind: PlusPlanKind = .yearly
    @State private var showingPrivacy = false
    @State private var showingManagement = false
    var focus: PlusFeature? = nil
    var onClose: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    hero
                    if PlusPurchaseStore.isTestStore { testNotice }
                    if store.isPlus { membership } else { plans; benefits }
                    FreePlusComparison()
                    policies
                }
                .padding(20).frame(maxWidth: 620).frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom) { actionBar }
            .background { TrainingBackdrop() }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", action: close)
                        .disabled(store.isWorking)
                        .accessibilityLabel("Close")
                }
            }
            .sheet(isPresented: $showingPrivacy) { PlusPrivacyView() }
            .manageSubscriptionsSheet(isPresented: $showingManagement)
            .interactiveDismissDisabled(store.isWorking)
            .trainingScreen()
            .task { await store.loadPlans() }
        }
    }
    /// "Train free for 7 days." when a plan offers this customer a trial.
    private var trialHeadline: String? {
        store.orderedPackages.compactMap { store.trialLength(for: $0) }.first.map { "Train free for \($0)." }
    }
    private var hero: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 30) {
                HStack { PlusBadge(); Spacer() }
                Spacer(minLength: 45)
                Text(store.isPlus ? "Your Plus.\nYour possibilities." : (trialHeadline ?? "Your training.\nYour way."))
                    .font(.trainingDisplay()).textCase(.uppercase).tracking(-0.8)
                    .fixedSize(horizontal: false, vertical: true)
                Text(focus?.pitch ?? "Weekly, Monthly, or Yearly with a 7-day free trial. Or Lifetime, once.")
                    .font(.body).foregroundStyle(TrainingTheme.primary.opacity(0.85))
            }
            .padding(22).frame(maxWidth: .infinity, minHeight: 275, alignment: .leading)
            .background { TrainingAurora() }
            .clipShape(RoundedRectangle(cornerRadius: 26))
            .overlay(RoundedRectangle(cornerRadius: 26).strokeBorder(TrainingTheme.border))
            .trainingReveal()
            PlusHeroGraphic().trainingReveal(delay: 0.12)
        }
    }
    private var benefits: some View {
        VStack(spacing: 20) {
            PlusBenefitRow(symbol: "square.stack.3d.up.fill", title: "Build a session that fits you",
                           detail: "Choose movements, targets and rest. Add warm-up, repeated rounds and cooldown. Save and reuse your own workouts.")
            PlusBenefitRow(symbol: "chart.bar.xaxis", title: "See your progress in context",
                           detail: "Explore weekly training minutes, your workout balance and how sessions felt—all from your saved history.")
        }
    }
    private var testNotice: some View {
        Label("Preview test store · Simulated purchases only. No real charges.", systemImage: "testtube.2")
            .font(.subheadline).foregroundStyle(TrainingTheme.mint).trainingPanel(padding: 14)
    }
    private var plans: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Choose a plan", subtitle: "Weekly, Monthly, and Yearly include a 7-day free trial. Lifetime is one payment.")
            if store.isLoading && store.packages.isEmpty {
                HStack { ProgressView(); Text("Loading App Store prices…").font(.body) }.frame(minHeight: 44)
            }
            ForEach(PlusPlanKind.allCases) { kind in
                planRow(kind)
            }
            if store.packages.count < PlusPlanKind.allCases.count && !store.isLoading {
                Text("Plans without an App Store price yet show the standard price. Nothing is charged until a purchase is confirmed.")
                    .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            }
            if let message = store.message { Text(message).font(.subheadline).foregroundStyle(TrainingTheme.secondary) }
        }
    }
    private func planRow(_ kind: PlusPlanKind) -> some View {
        let package = store.package(for: kind)
        let priceLine = PlusPlanCopy.priceLine(kind: kind, localizedPrice: package?.storeProduct.localizedPriceString)
        let trial = PlusPlanCopy.trialText(kind: kind, storeTrialDays: package.flatMap { store.trialDayCount(for: $0) })
        let chosen = selectedKind == kind
        return Button {
            withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.85)) { selectedKind = kind }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(kind.title).font(.headline)
                    Spacer()
                    if let trial { StatusPill(text: trial) }
                    if let savings = yearlySavings(for: kind) { StatusPill(text: "Save ≈\(savings)%") }
                    Image(systemName: chosen ? "checkmark.circle.fill" : "circle")
                        .font(.title2).foregroundStyle(TrainingTheme.accent).accessibilityHidden(true)
                }
                Text(priceLine).font(.title2.weight(.bold))
                if kind == .yearly, let equivalent = package.flatMap({ store.monthlyEquivalent(for: $0) }) {
                    Text("Approx. \(equivalent)/month · Billed yearly")
                        .font(.subheadline.weight(.medium)).foregroundStyle(TrainingTheme.accent)
                }
                Text(kind.renewalDetail).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                if let savings = yearlySavings(for: kind), savings > 0 {
                    Text("About \(savings)% less than 12 monthly payments.")
                        .font(.footnote).foregroundStyle(TrainingTheme.secondary)
                }
            }
            .padding(18).frame(maxWidth: .infinity, alignment: .leading)
            .background(chosen ? TrainingTheme.mint.opacity(0.08) : TrainingTheme.surface, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(chosen ? TrainingTheme.mint : TrainingTheme.border, lineWidth: chosen ? 2 : 1))
        }
        .buttonStyle(.plain).foregroundStyle(TrainingTheme.primary)
        .accessibilityAddTraits(chosen ? .isSelected : [])
        .accessibilityLabel("\(kind.title), \(kind.lengthLabel), \(priceLine)\(trial.map { ", \($0)" } ?? "")")
    }
    private var membership: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Hybrid Plus is active", systemImage: "checkmark.seal.fill").font(.title3.weight(.semibold))
            Text("Your builder and progress insights are unlocked. Thank you for supporting Surefit Hyrox.").font(.body)
            if let date = store.expiration {
                Text("\(store.willRenew ? "Renews" : "Access until") \(date.formatted(date: .abbreviated, time: .omitted))").font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                Button("Manage subscription") { showingManagement = true }.frame(minHeight: 44)
            } else {
                Text("Your access does not expire.").font(.subheadline).foregroundStyle(TrainingTheme.secondary)
            }
            if let message = store.message { Text(message).font(.subheadline) }
        }.trainingPanel()
    }
    private var actionBar: some View {
        VStack(spacing: 10) {
            if store.isWorking || (store.isLoading && store.packages.isEmpty) {
                HStack { ProgressView(); Text(store.isWorking ? "Waiting for confirmation…" : "Loading plans…") }
                    .font(.headline).frame(maxWidth: .infinity, minHeight: 56)
            } else if store.isPlus {
                Button("Enjoy Hybrid Plus", action: close).buttonStyle(TrainingButtonStyle())
            } else if let package = store.package(for: selectedKind) {
                Button {
                    Task { await store.purchase(package) }
                } label: {
                    Label(PlusPlanCopy.purchaseButtonTitle(kind: selectedKind, trialText: selectedTrialText, testStore: PlusPurchaseStore.isTestStore), systemImage: "sparkles")
                }
                .buttonStyle(TrainingButtonStyle())
            } else {
                Button("Try loading plans again") { Task { await store.loadPlans() } }.buttonStyle(TrainingButtonStyle())
            }
            if !store.isPlus {
                Text(selectedDisclosure)
                    .font(.caption).foregroundStyle(TrainingTheme.secondary).multilineTextAlignment(.center)
                Button("Keep training for free", action: close)
                    .font(.subheadline).frame(minHeight: 44)
                    .disabled(store.isWorking)
                    .accessibilityHint("Closes this screen and opens the free app")
            }
        }
        .padding(.horizontal, 20).padding(.vertical, 12).background(TrainingTheme.background)
    }
    private var policies: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(PlusPlanCopy.renewalFooter)
                .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            Text("Your saved workouts and history remain yours if you cancel. Creating or editing custom templates and viewing Plus insights require active Plus access.")
                .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { policyButtons }
                VStack(alignment: .leading, spacing: 6) { policyButtons }
            }
            Text("Optional Apple Health export and widgets are free. Watch workout player and personalized coaching are not included.")
                .font(.footnote).foregroundStyle(TrainingTheme.secondary)
        }
    }
    @ViewBuilder private var policyButtons: some View {
        if !store.isWorking {
            Button("Restore Purchases") { Task { await store.restore() } }.frame(minHeight: 44)
        }
        Link("Terms", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
            .frame(minHeight: 44)
            .accessibilityLabel("Terms of Use")
        Button("Privacy Policy") { showingPrivacy = true }.frame(minHeight: 44)
    }
    private var selectedTrialText: String? {
        let package = store.package(for: selectedKind)
        return PlusPlanCopy.trialText(kind: selectedKind, storeTrialDays: package.flatMap { store.trialDayCount(for: $0) })
    }
    private var selectedDisclosure: String {
        let priceLine = PlusPlanCopy.priceLine(kind: selectedKind, localizedPrice: store.package(for: selectedKind)?.storeProduct.localizedPriceString)
        return PlusPlanCopy.purchaseDisclosure(kind: selectedKind, priceLine: priceLine, trialText: selectedTrialText)
    }
    private func yearlySavings(for kind: PlusPlanKind) -> Int? {
        guard kind == .yearly, let annual = store.annual else { return nil }
        return store.savings(for: annual)
    }
    private func close() {
        if let onClose { onClose() } else { dismiss() }
    }
}
