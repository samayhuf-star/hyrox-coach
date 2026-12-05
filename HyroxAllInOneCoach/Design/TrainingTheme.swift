import SwiftUI
import UIKit

enum TrainingTheme {
    // Repz-inspired athletic palette: true black dark mode, signal yellow accent.
    static let background = adaptive(0xF2F2F7, dark: 0x000000)
    static let surface = adaptive(0xFFFFFF, dark: 0x1C1C1E)
    static let surfaceElevated = adaptive(0xFFFFFF, dark: 0x2C2C2E)
    static let border = adaptive(0xD1D1D6, dark: 0x3A3A3C)
    static let primary = adaptive(0x000000, dark: 0xFFFFFF)
    static let secondary = adaptive(0x636366, dark: 0xA1A1A6)
    static let accent = adaptive(0xD4AF00, dark: 0xF5D000)
    static let mint = adaptive(0x248A7A, dark: 0x3DDC97)
    static let onAccent = adaptive(0x000000, dark: 0x000000)
    static let blue = adaptive(0x0A84FF, dark: 0x64D2FF)
    static let lavender = adaptive(0xC7C7CC, dark: 0x48484A)
    static let inset = adaptive(0xE5E5EA, dark: 0x1C1C1E)
    static let accentSoft = adaptive(0xFFF9D6, dark: 0x2A2600)
    static let heroBase = adaptive(0x1C1C1E, dark: 0x000000)
    static let glowViolet = adaptive(0xF5D000, dark: 0xF5D000)
    static let glowBlue = adaptive(0x3A3A3C, dark: 0x1C1C1E)
    static let shadow = adaptive(0x000000, dark: 0x000000)
    static let actionGradient = LinearGradient(
        colors: [Color(hex: 0xF5D000), Color(hex: 0xE5B800)],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    private static func adaptive(_ light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 255) / 255,
                           green: CGFloat((hex >> 8) & 255) / 255,
                           blue: CGFloat(hex & 255) / 255, alpha: 1)
        })
    }
}

enum TrainingTypography {
  private static var hasBarlow: Bool {
        UIFont(name: "BarlowCondensed-Bold", size: 17) != nil
    }

    static func display(size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        if hasBarlow {
            return .custom("BarlowCondensed-Bold", size: size, relativeTo: style)
        }
        return .system(size: size, weight: .bold, design: .default)
    }

    static func display(_ style: Font.TextStyle = .largeTitle) -> Font {
        let size: CGFloat
        switch style {
        case .largeTitle: size = 40
        case .title: size = 34
        case .title2: size = 28
        case .title3: size = 22
        default: size = 20
        }
        return display(size: size, relativeTo: style)
    }
}

extension Font {
    static func trainingDisplay(_ style: Font.TextStyle = .largeTitle) -> Font {
        TrainingTypography.display(style)
    }

    static func trainingDisplay(size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        TrainingTypography.display(size: size, relativeTo: style)
    }
}

private extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 255) / 255,
                  green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

extension View {
    func trainingPanel(padding: CGFloat = 20) -> some View {
        self.padding(padding)
            .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(TrainingTheme.border.opacity(0.85), lineWidth: 1))
    }

    func trainingScreen() -> some View {
        self.background(TrainingTheme.background)
            .foregroundStyle(TrainingTheme.primary)
            .tint(TrainingTheme.accent)
    }
}

struct TrainingButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var prominent = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.trainingDisplay(.title3))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
            .foregroundStyle(prominent ? TrainingTheme.onAccent : TrainingTheme.primary)
            .background {
                if prominent {
                    Capsule(style: .continuous).fill(TrainingTheme.actionGradient)
                } else {
                    Capsule(style: .continuous).fill(TrainingTheme.surface)
                }
            }
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(prominent ? Color.white.opacity(0.15) : TrainingTheme.border, lineWidth: 1)
            )
            .shadow(color: prominent ? TrainingTheme.shadow.opacity(0.2) : .clear, radius: 8, y: 4)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct Eyebrow: View {
    let text: String
    var color: Color = TrainingTheme.secondary
    var body: some View {
        Text(text.uppercased())
            .font(.caption.weight(.semibold))
            .tracking(1.4)
            .foregroundStyle(color)
            .accessibilityLabel(text)
    }
}

struct StatusPill: View {
    let text: String
    var symbol: String?
    var body: some View {
        HStack(spacing: 5) {
            if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .foregroundStyle(TrainingTheme.accent)
        .background(TrainingTheme.accentSoft, in: Capsule())
        .accessibilityElement(children: .combine)
    }
}

struct SectionHeading: View {
    let title: String
    var subtitle: String?
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(TrainingTheme.accent)
                .frame(width: 4)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.title3.weight(.bold))
                    .textCase(.uppercase)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle).font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SymbolTile: View {
    let symbol: String
    var body: some View {
        Image(systemName: symbol)
            .font(.title3)
            .foregroundStyle(TrainingTheme.accent)
            .frame(width: 48, height: 48)
            .background(TrainingTheme.accentSoft.opacity(0.65), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .accessibilityHidden(true)
    }
}

struct ChoiceRow: View {
    let title: String
    var detail: String? = nil
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.body.weight(.medium)).foregroundStyle(TrainingTheme.primary)
                    if let detail { Text(detail).font(.subheadline).foregroundStyle(TrainingTheme.secondary) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title2).foregroundStyle(selected ? TrainingTheme.accent : TrainingTheme.secondary)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .frame(minHeight: 56)
            .background(
                selected ? TrainingTheme.accentSoft : TrainingTheme.surface,
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(selected ? TrainingTheme.accent.opacity(0.55) : TrainingTheme.border)
            )
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct SafetyNote: View {
    var body: some View {
        Label("Train at your pace. Take extra rest whenever you need it. Stop if you feel pain or dizziness.", systemImage: "heart")
            .font(.subheadline)
            .foregroundStyle(TrainingTheme.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}