import SwiftUI

/// Short marketing header on the first onboarding question: the mark and one line of promise.
struct OnboardingIntroHeader: View {
    @ScaledMetric(relativeTo: .largeTitle) private var headlineSize = 52.0
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 16) {
                BrandHalo(size: 76)
                VStack(alignment: .leading, spacing: 2) {
                    Eyebrow(text: "Hybrid Trainer", color: TrainingTheme.accent)
                    Text("Run strong.\nLift fast. Race ready.")
                        .font(.custom("BarlowCondensed-Bold", size: headlineSize * 0.55, relativeTo: .title))
                        .textCase(.uppercase).tracking(-0.4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text("Ten quick questions and your plan is ready. Running, strength and all eight race stations, built around your week.")
                .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Label("No account needed · Works offline", systemImage: "checkmark.shield.fill")
                .font(.caption.weight(.semibold)).foregroundStyle(TrainingTheme.success)
        }
        .padding(18)
        .background { TrainingGlow(intensity: 0.8) }
        .clipShape(RoundedRectangle(cornerRadius: TrainingLayout.heroRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: TrainingLayout.heroRadius, style: .continuous).strokeBorder(TrainingTheme.border))
        .accessibilityElement(children: .combine)
        .trainingReveal()
    }
}
