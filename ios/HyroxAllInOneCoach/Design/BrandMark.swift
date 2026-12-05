import SwiftUI

/// The Hybrid Trainer mark: the gold "8" (eight race stations) with motion streaks, drawn from the
/// same geometry as `AppIcon.png` so the in-app mark and App Store icon stay identical.
/// Coordinates are in the icon's 1024 × 1024 space.
struct BrandMark: View {
    var size: CGFloat = 64
    /// Near-black rounded tile behind the mark, like the app icon. Keeps the mark legible in light mode.
    var tile = true
    var streaks = true

    var body: some View {
        ZStack {
            if tile {
                RoundedRectangle(cornerRadius: size * 0.2237, style: .continuous)
                    .fill(TrainingTheme.markTile)
                    .overlay {
                        RadialGradient(colors: [Color(hex: 0x3A3A1C).opacity(0.9), .clear],
                                       center: UnitPoint(x: 0.52, y: 0.55), startRadius: 0, endRadius: size * 0.5)
                            .clipShape(RoundedRectangle(cornerRadius: size * 0.2237, style: .continuous))
                    }
            }
            Canvas { context, canvasSize in
                let scale = min(canvasSize.width, canvasSize.height) / 1024
                let origin = CGPoint(x: (canvasSize.width - 1024 * scale) / 2, y: (canvasSize.height - 1024 * scale) / 2)
                func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                    CGPoint(x: origin.x + x * scale, y: origin.y + y * scale)
                }
                func loop(center: CGPoint, width: CGFloat, height: CGFloat) -> Path {
                    let rect = CGRect(x: -width * scale / 2, y: -height * scale / 2, width: width * scale, height: height * scale)
                    return Path(ellipseIn: rect)
                        .applying(CGAffineTransform(rotationAngle: -.pi * 0.22))
                        .applying(CGAffineTransform(translationX: center.x, y: center.y))
                }
                let gold = GraphicsContext.Shading.linearGradient(
                    Gradient(colors: [Color(hex: 0xEEF53A), Color(hex: 0xF5C044), Color(hex: 0xFF8A00)]),
                    startPoint: point(340, 220), endPoint: point(740, 850))
                if streaks {
                    let bars: [(CGFloat, CGFloat, CGFloat, Color)] = [
                        (113, 375, 174, Color(hex: 0xE2F53A)),
                        (83, 495, 184, Color(hex: 0xF5C044).opacity(0.62)),
                        (133, 615, 164, Color(hex: 0xFF8A00).opacity(0.38))
                    ]
                    for bar in bars {
                        let rect = CGRect(origin: point(bar.0, bar.1), size: CGSize(width: bar.2 * scale, height: 33 * scale))
                        context.fill(Path(roundedRect: rect, cornerRadius: 16.5 * scale), with: .color(bar.3))
                    }
                }
                context.stroke(loop(center: point(572, 364), width: 250, height: 212), with: gold, lineWidth: 84 * scale)
                context.stroke(loop(center: point(532, 652), width: 322, height: 300), with: gold, lineWidth: 86 * scale)
            }
            .padding(tile ? size * 0.04 : 0)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Mark plus wordmark for headers.
struct HybridBrand: View {
    var markSize: CGFloat = 36
    var body: some View {
        HStack(spacing: 10) {
            BrandMark(size: markSize)
            VStack(alignment: .leading, spacing: -2) {
                Text("HYBRID").font(.trainingDisplay(.title3)).tracking(1.2)
                Text("TRAINER").font(.caption2.weight(.bold)).tracking(2.4)
                    .foregroundStyle(TrainingTheme.accent)
            }
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("Hybrid Trainer")
    }
}

/// Large mark with a soft gold halo for launch, onboarding and empty states.
struct BrandHalo: View {
    var size: CGFloat = 120
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    var body: some View {
        BrandMark(size: size)
            .shadow(color: TrainingTheme.goldFill.opacity(0.28), radius: size * 0.22)
            .scaleEffect(appeared || reduceMotion ? 1 : 0.9)
            .opacity(appeared || reduceMotion ? 1 : 0)
            .onAppear { withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.8)) { appeared = true } }
            .accessibilityHidden(true)
    }
}
