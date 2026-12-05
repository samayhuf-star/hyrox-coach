import SwiftUI
import UIKit

/// Dec 2026 palette, locked to the App Store icon: a gold-to-amber "8" on near-black.
/// Dark mode is the default; light mode uses paper and ink with a darker gold for text contrast.
enum TrainingTheme {
    // Surfaces
    static let background = adaptive(0xF6F4EE, dark: 0x0A0A0C)
    static let elevated = adaptive(0xEFECE4, dark: 0x121214)
    static let surface = adaptive(0xFFFFFF, dark: 0x16161A)
    static let inset = adaptive(0xF1EEE6, dark: 0x0F0F12)
    static let border = adaptive(0xE0DCD1, dark: 0x2A2A32)
    static let shadow = adaptive(0x8A7A55, dark: 0x000000)

    // Text
    static let primary = adaptive(0x16161A, dark: 0xF5F5F2)
    static let secondary = adaptive(0x5E5E57, dark: 0xA3A39A)

    // Accents
    /// Gold for text, icons, rings and selection. Darker in light mode so it reads at WCAG AA on paper.
    static let accent = adaptive(0x8F6200, dark: 0xF5C044)
    /// Amber end of the icon gradient.
    static let accentDeep = adaptive(0xA34F00, dark: 0xFF8A00)
    /// Text and icons that sit on a gold or lime fill. Same ink in both modes.
    static let onAccent = Color(hex: 0x0A0A0C)
    /// Soft gold wash behind selected rows and chips.
    static let accentSoft = adaptive(0xF7E9C4, dark: 0x2A2312)
    /// Lime: done, completed stations, rest complete, positive progress.
    static let success = adaptive(0x3F6212, dark: 0xC6F135)
    static let successSoft = adaptive(0xE6F2C9, dark: 0x1E2510)
    /// Cool tone for rest so it never looks like work.
    static let rest = adaptive(0x0A6A94, dark: 0x5AC8FA)
    static let restSoft = adaptive(0xDCEEF6, dark: 0x0E2230)
    /// Strength days on the plan.
    static let steel = adaptive(0x46546A, dark: 0xB8C4D6)
    /// Destructive and warning, used sparingly.
    static let danger = adaptive(0xB3261E, dark: 0xFF5A4E)

    // Fills that look the same in both modes (ink text on top meets AA).
    static let goldFill = Color(hex: 0xF5C044)
    static let amberFill = Color(hex: 0xFF8A00)
    static let limeFill = Color(hex: 0xC6F135)
    static let actionGradient = LinearGradient(colors: [goldFill, amberFill],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
    static let markGradient = LinearGradient(colors: [Color(hex: 0xEEF53A), goldFill, amberFill],
                                             startPoint: .topLeading, endPoint: .bottomTrailing)
    /// Near-black tile behind the "8" mark, matching the app icon in both modes.
    static let markTile = Color(hex: 0x111114)

    static func adaptive(_ light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 255) / 255,
                           green: CGFloat((hex >> 8) & 255) / 255,
                           blue: CGFloat(hex & 255) / 255, alpha: 1)
        })
    }
}

/// Shared spacing and shape so every screen lines up.
enum TrainingLayout {
    static let gutter: CGFloat = 20
    static let cardRadius: CGFloat = 22
    static let heroRadius: CGFloat = 26
    static let controlRadius: CGFloat = 16
    static let maxWidth: CGFloat = 640
}

/// Dark first. People can choose light or follow the system in Profile.
enum TrainingAppearance: String, CaseIterable, Identifiable {
    case dark, light, system
    static let storageKey = "appearance.mode"
    var id: String { rawValue }
    var title: String {
        switch self {
        case .dark: "Dark"
        case .light: "Light"
        case .system: "System"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .dark: .dark
        case .light: .light
        case .system: nil
        }
    }
}

extension Font {
    /// Condensed display face for hero titles, numbers and buttons. Scales with Dynamic Type.
    static func trainingDisplay(_ style: Font.TextStyle = .largeTitle) -> Font {
        let size: CGFloat
        switch style {
        case .largeTitle: size = 46
        case .title: size = 36
        case .title2: size = 28
        case .title3: size = 22
        default: size = 19
        }
        return .custom("BarlowCondensed-Bold", size: size, relativeTo: style)
    }
    /// Tabular display numerals for clocks and big stats.
    static func trainingNumber(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("BarlowCondensed-Bold", size: size, relativeTo: style).monospacedDigit()
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 255) / 255,
                  green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

struct TrainingScreenModifier: ViewModifier {
    @AppStorage(TrainingAppearance.storageKey) private var appearance = TrainingAppearance.dark.rawValue
    func body(content: Content) -> some View {
        content
            .background(TrainingTheme.background)
            .foregroundStyle(TrainingTheme.primary)
            .tint(TrainingTheme.accent)
            .preferredColorScheme((TrainingAppearance(rawValue: appearance) ?? .dark).colorScheme)
    }
}

extension View {
    /// Standard card: surface, hairline border, very soft shadow.
    func trainingPanel(padding: CGFloat = 20, radius: CGFloat = TrainingLayout.cardRadius) -> some View {
        self.padding(padding)
            .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(TrainingTheme.border, lineWidth: 1))
            .shadow(color: TrainingTheme.shadow.opacity(0.10), radius: 12, y: 4)
    }
    func trainingScreen() -> some View { modifier(TrainingScreenModifier()) }
    /// Display-title treatment: condensed, uppercase, tight tracking.
    func trainingTitle(_ style: Font.TextStyle = .largeTitle) -> some View {
        self.font(.trainingDisplay(style)).textCase(.uppercase).tracking(-0.6)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct TrainingButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary, quiet, destructive }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    var kind: Kind = .primary
    var height: CGFloat = 56
    init(prominent: Bool = true, height: CGFloat = 56) {
        kind = prominent ? .primary : .secondary
        self.height = height
    }
    init(_ kind: Kind, height: CGFloat = 56) {
        self.kind = kind
        self.height = height
    }
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.trainingDisplay(.title3))
            .textCase(.uppercase)
            .tracking(0.4)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: height)
            .padding(.horizontal, 18)
            .foregroundStyle(foreground)
            .background { background }
            .overlay {
                if kind == .secondary || kind == .destructive {
                    RoundedRectangle(cornerRadius: TrainingLayout.controlRadius, style: .continuous)
                        .strokeBorder(kind == .destructive ? TrainingTheme.danger.opacity(0.6) : TrainingTheme.border, lineWidth: 1.5)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: TrainingLayout.controlRadius, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.45)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.75), value: configuration.isPressed)
    }
    private var foreground: Color {
        switch kind {
        case .primary: TrainingTheme.onAccent
        case .secondary: TrainingTheme.primary
        case .quiet: TrainingTheme.accent
        case .destructive: TrainingTheme.danger
        }
    }
    @ViewBuilder private var background: some View {
        let shape = RoundedRectangle(cornerRadius: TrainingLayout.controlRadius, style: .continuous)
        switch kind {
        case .primary: shape.fill(TrainingTheme.actionGradient)
        case .secondary: shape.fill(TrainingTheme.surface)
        case .quiet: shape.fill(TrainingTheme.accentSoft)
        case .destructive: shape.fill(TrainingTheme.danger.opacity(0.08))
        }
    }
}

struct Eyebrow: View {
    let text: String
    var color: Color = TrainingTheme.secondary
    var body: some View {
        Text(text.uppercased())
            .font(.caption.weight(.bold))
            .tracking(1.4)
            .foregroundStyle(color)
    }
}

enum TrainingTone {
    case gold, success, rest, neutral, danger
    var color: Color {
        switch self {
        case .gold: TrainingTheme.accent
        case .success: TrainingTheme.success
        case .rest: TrainingTheme.rest
        case .neutral: TrainingTheme.secondary
        case .danger: TrainingTheme.danger
        }
    }
    var wash: Color {
        switch self {
        case .gold: TrainingTheme.accentSoft
        case .success: TrainingTheme.successSoft
        case .rest: TrainingTheme.restSoft
        case .neutral: TrainingTheme.inset
        case .danger: TrainingTheme.danger.opacity(0.12)
        }
    }
}

struct StatusPill: View {
    let text: String
    var symbol: String?
    var tone: TrainingTone = .gold
    var body: some View {
        HStack(spacing: 5) {
            if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
            Text(text)
        }
        .font(.caption.weight(.bold))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .foregroundStyle(tone.color)
        .background(tone.wash, in: Capsule())
        .accessibilityElement(children: .combine)
    }
}

struct SectionHeading: View {
    let title: String
    var subtitle: String?
    var actionTitle: String?
    var action: (() -> Void)?
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.title3.weight(.bold)).accessibilityAddTraits(.isHeader)
                if let subtitle { Text(subtitle).font(.subheadline).foregroundStyle(TrainingTheme.secondary) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold)).foregroundStyle(TrainingTheme.accent)
                    .frame(minHeight: 44)
            }
        }
    }
}

struct SymbolTile: View {
    let symbol: String
    var tone: TrainingTone = .gold
    var size: CGFloat = 48
    var body: some View {
        Image(systemName: symbol)
            .font(.title3.weight(.semibold))
            .foregroundStyle(tone.color)
            .frame(width: size, height: size)
            .background(tone.wash, in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
            .accessibilityHidden(true)
    }
}

struct ChoiceRow: View {
    let title: String
    var detail: String? = nil
    var symbol: String? = nil
    var multiSelect = false
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 14) {
                if let symbol {
                    SymbolTile(symbol: symbol, tone: selected ? .gold : .neutral, size: 44)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.body.weight(.semibold)).foregroundStyle(TrainingTheme.primary)
                    if let detail { Text(detail).font(.subheadline).foregroundStyle(TrainingTheme.secondary) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: indicator)
                    .font(.title2).foregroundStyle(selected ? TrainingTheme.accent : TrainingTheme.border)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .frame(minHeight: 60)
            .background(selected ? TrainingTheme.accentSoft : TrainingTheme.surface,
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(selected ? TrainingTheme.accent : TrainingTheme.border, lineWidth: selected ? 1.5 : 1))
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
    private var indicator: String {
        if multiSelect { return selected ? "checkmark.square.fill" : "square" }
        return selected ? "checkmark.circle.fill" : "circle"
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

/// Round 44 pt icon button used in headers.
struct CircleIconButton: View {
    let symbol: String
    let label: String
    var tone: TrainingTone = .neutral
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.body.weight(.semibold))
                .foregroundStyle(tone == .neutral ? TrainingTheme.primary : tone.color)
                .frame(width: 44, height: 44)
                .background(TrainingTheme.surface, in: Circle())
                .overlay(Circle().strokeBorder(TrainingTheme.border))
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityLabel(label)
    }
}

/// Apple Fitness-style ring. Progress is clamped to 0...1.
struct ProgressRing: View {
    let progress: Double
    var color: Color = TrainingTheme.accent
    var lineWidth: CGFloat = 10
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.18), lineWidth: lineWidth)
            Circle().trim(from: 0, to: appeared || reduceMotion ? min(1, max(0, progress)) : 0)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.85), value: progress)
        }
        .padding(lineWidth / 2)
        .accessibilityHidden(true)
        .onAppear { withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.85)) { appeared = true } }
    }
}
