import SwiftUI

enum PlusFeature: String, Identifiable {
    case builder, insights
    var id: String { rawValue }
    var title: String { self == .builder ? "Custom workout builder" : "Progress insights" }
    var symbol: String { self == .builder ? "square.stack.3d.up.fill" : "chart.bar.xaxis" }
    var pitch: String {
        self == .builder ? "Make room for the way you like to train." : "Turn your saved sessions into a clearer picture."
    }
}

struct PlusBadge: View {
    var body: some View {
        Label("HYBRID PLUS", systemImage: "sparkles")
            .font(.caption.weight(.heavy)).tracking(1.2)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .foregroundStyle(TrainingTheme.onAccent)
            .background(TrainingTheme.actionGradient, in: Capsule())
    }
}

struct PlusBenefitRow: View {
    let symbol: String
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            SymbolTile(symbol: symbol)
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct FreePlusComparison: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("A useful free app.\nMore room with Plus.").font(.title3.weight(.bold))
            comparison("Daily workouts, plan & starter edits", plusOnly: false)
            comparison("Workout timer, stations library & demos", plusOnly: false)
            comparison("Saved history, rewards & progress rings", plusOnly: false)
            Divider().overlay(TrainingTheme.border)
            comparison("Create your own workout templates", plusOnly: true)
            comparison("Detailed progress insights", plusOnly: true)
        }
        .trainingPanel()
    }
    private func comparison(_ title: String, plusOnly: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: plusOnly ? "sparkles" : "checkmark.circle.fill")
                .foregroundStyle(plusOnly ? TrainingTheme.accent : TrainingTheme.success)
                .accessibilityHidden(true)
            Text(title).font(.subheadline).frame(maxWidth: .infinity, alignment: .leading)
            Text(plusOnly ? "PLUS" : "FREE").font(.caption.weight(.heavy)).tracking(0.8)
                .foregroundStyle(plusOnly ? TrainingTheme.accent : TrainingTheme.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

struct PlusPrivacyView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Your training stays on your iPhone.").font(.title2.bold())
                    policy("Training data", "Your workouts, saved results, effort ratings and notes are stored locally on this iPhone. They are not uploaded to RevenueCat. This app does not connect to Apple Health or Apple Watch.")
                    policy("Purchases", "Apple processes App Store payments. RevenueCat manages subscription access using a randomly generated app user identifier, purchase information, and device/app information needed for its service. The app does not receive your payment-card details.")
                    policy("Your choices", "You can edit or delete saved sessions and custom workouts in the app. Removing the app removes its local training data; it does not cancel your Apple subscription. Manage subscriptions through your Apple account settings.")
                    policy("AI Coach (optional)", "Coach uses a verified email account. Cloud stores your account, credit ledger and conversations. After your consent, your messages and up to six recent replies are sent to OpenAI for text generation. Today's workout is shared only when you turn on the sharing control; saved history, effort ratings, notes and Health data are not uploaded automatically. OpenAI API requests use store:false; this does not promise zero provider retention. Do not send sensitive medical or identifying information. AI can make mistakes and is not a human trainer or medical professional.")
                    policy("Coach credits & deletion", "You receive 20 free replies per UTC calendar month, with no rollover. A successful saved reply uses one credit. Optional purchased credits never expire and are used after free credits. Failed replies release reserved credits. Coach history and balances follow your account. Delete conversations or your account from Coach options. Account deletion removes chats and forfeits unused purchased credits; minimal hashed allowance and transaction identifiers remain to prevent duplicate grants and process refunds. It does not delete your local workouts or cancel Hybrid Plus.")
                    Link("OpenAI privacy policy", destination: URL(string: "https://openai.com/policies/privacy-policy/")!)
                    Link("RevenueCat privacy policy", destination: URL(string: "https://www.revenuecat.com/privacy")!)
                    Link("Apple privacy policy", destination: URL(string: "https://www.apple.com/legal/privacy/")!)
                }.padding(20)
            }
            .navigationTitle("Privacy").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .trainingScreen()
        }
    }
    private func policy(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            Text(detail).font(.body).foregroundStyle(TrainingTheme.secondary)
        }
    }
}
