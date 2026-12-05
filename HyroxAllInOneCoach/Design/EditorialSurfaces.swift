import SwiftUI

/// Dark hero with a subtle yellow energy band (Repz-inspired, original motion).
struct TrainingAurora: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var settled = false
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            ZStack(alignment: .topLeading) {
                TrainingTheme.heroBase
                LinearGradient(
                    colors: [TrainingTheme.accent.opacity(0.35), .clear],
                    startPoint: .topLeading, endPoint: .bottomTrailing)
                Capsule()
                    .fill(TrainingTheme.accent.opacity(0.22))
                    .frame(width: width * 1.1, height: 56)
                    .rotationEffect(.degrees(-8))
                    .offset(x: settled || reduceMotion ? -width * 0.08 : width * 0.05, y: height * 0.12)
                LinearGradient(
                    colors: [.clear, TrainingTheme.heroBase.opacity(0.95)],
                    startPoint: .center, endPoint: .bottom)
            }.clipped()
        }
        .allowsHitTesting(false).accessibilityHidden(true)
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.9)) { settled = true }
        }
    }
}

struct TrainingBackdrop: View {
    var body: some View {
        TrainingTheme.background
            .ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
    }
}

struct HybridBrand: View {
    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(TrainingTheme.accent)
                HStack(spacing: 3) {
                    Capsule().fill(TrainingTheme.onAccent.opacity(0.65)).frame(width: 5, height: 15)
                    Capsule().fill(TrainingTheme.onAccent).frame(width: 5, height: 23)
                    Capsule().fill(TrainingTheme.onAccent.opacity(0.65)).frame(width: 5, height: 15)
                }.rotationEffect(.degrees(22))
            }.frame(width: 38, height: 38).accessibilityHidden(true)
            Text("SUREFIT").font(.headline.weight(.bold)).tracking(1.5)
            Text("HYROX").font(.caption2.weight(.medium)).tracking(1)
                .foregroundStyle(TrainingTheme.accent)
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("Surefit Hyrox")
    }
}

struct TrainingMetricWell: View {
    let value: String
    let label: String
    let symbol: String
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: symbol).font(.subheadline).foregroundStyle(TrainingTheme.accent)
                .accessibilityHidden(true)
            Text(value).font(.headline.monospacedDigit()).fixedSize(horizontal: false, vertical: true)
            Text(label).font(.caption).foregroundStyle(TrainingTheme.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(13)
        .background(TrainingTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(TrainingTheme.border.opacity(0.7)))
        .accessibilityElement(children: .combine)
    }
}

struct TrainingCardButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

struct TrainingQuickActions: View {
    let library: () -> Void
    let history: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            action("Workout library", detail: "Find your rhythm", symbol: "square.grid.2x2", open: library)
            action("Your history", detail: "Every effort counts", symbol: "clock.arrow.circlepath", open: history)
        }
    }
    private func action(_ title: String, detail: String, symbol: String, open: @escaping () -> Void) -> some View {
        Button(action: open) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: symbol).font(.title3).foregroundStyle(TrainingTheme.accent)
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(TrainingTheme.secondary)
                }.accessibilityHidden(true)
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail).font(.caption).foregroundStyle(TrainingTheme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading).trainingPanel(padding: 16)
        }
        .buttonStyle(TrainingCardButtonStyle()).accessibilityElement(children: .combine)
    }
}