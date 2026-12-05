import SwiftUI

/// Hero background: near-black card with a soft gold-to-amber glow, like light behind the icon's "8".
struct TrainingGlow: View {
    var intensity: Double = 1
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            ZStack {
                TrainingTheme.surface
                RadialGradient(colors: [TrainingTheme.goldFill.opacity(glow * 0.30), .clear],
                               center: .topTrailing, startRadius: 0, endRadius: width * 0.9)
                RadialGradient(colors: [TrainingTheme.amberFill.opacity(glow * 0.16), .clear],
                               center: UnitPoint(x: 0.1, y: 1.1), startRadius: 0, endRadius: width * 0.8)
                streaks(width: width)
            }
            .clipped()
        }
        .allowsHitTesting(false).accessibilityHidden(true)
    }
    private var glow: Double { (colorScheme == .dark ? 1 : 0.7) * intensity }
    /// Three faint motion streaks echoing the mark.
    private func streaks(width: CGFloat) -> some View {
        VStack(alignment: .trailing, spacing: 12) {
            Capsule().fill(TrainingTheme.limeFill.opacity(glow * 0.22)).frame(width: width * 0.28, height: 8)
            Capsule().fill(TrainingTheme.goldFill.opacity(glow * 0.16)).frame(width: width * 0.36, height: 8)
            Capsule().fill(TrainingTheme.amberFill.opacity(glow * 0.12)).frame(width: width * 0.22, height: 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
        .padding(.top, 26).padding(.trailing, -width * 0.04)
    }
}

/// Full-screen background: flat near-black with a faint gold glow at the top.
struct TrainingBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        TrainingTheme.background
            .overlay(alignment: .top) {
                RadialGradient(colors: [TrainingTheme.goldFill.opacity(colorScheme == .dark ? 0.10 : 0.12), .clear],
                               center: .top, startRadius: 0, endRadius: 420)
                    .frame(height: 420)
            }
            .ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
    }
}

struct TrainingMetricWell: View {
    let value: String
    let label: String
    let symbol: String
    var tone: TrainingTone = .gold
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol).font(.subheadline.weight(.semibold)).foregroundStyle(tone.color)
                .accessibilityHidden(true)
            Text(value).font(.headline.monospacedDigit()).fixedSize(horizontal: false, vertical: true)
            Text(label).font(.caption).foregroundStyle(TrainingTheme.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(14)
        .background(TrainingTheme.inset, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(TrainingTheme.border.opacity(0.7)))
        .accessibilityElement(children: .combine)
    }
}

/// Big number stat used on Today, Progress and the summary.
struct BigStat: View {
    let value: String
    let label: String
    var tone: TrainingTone = .neutral
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.trainingNumber(34, relativeTo: .title))
                .foregroundStyle(tone == .neutral ? TrainingTheme.primary : tone.color)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(label.uppercased()).font(.caption2.weight(.bold)).tracking(1)
                .foregroundStyle(TrainingTheme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct TrainingCardButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

/// Shortcut card for the Today grid: icon, title and a short line.
struct ShortcutCard: View {
    let title: String
    let detail: String
    let symbol: String
    var tone: TrainingTone = .gold
    var badge: String?
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    SymbolTile(symbol: symbol, tone: tone, size: 42)
                    Spacer(minLength: 4)
                    if let badge {
                        Text(badge).font(.caption2.weight(.heavy)).tracking(1)
                            .foregroundStyle(TrainingTheme.accent)
                    } else {
                        Image(systemName: "arrow.up.right").font(.caption.weight(.bold))
                            .foregroundStyle(TrainingTheme.secondary).accessibilityHidden(true)
                    }
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.subheadline.weight(.bold)).foregroundStyle(TrainingTheme.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(detail).font(.caption).foregroundStyle(TrainingTheme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .trainingPanel(padding: 16)
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
