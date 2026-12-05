import SwiftUI
import WidgetKit

struct WeekPlanWidget: Widget {
    let kind = "WeekPlanWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TrainingWidgetProvider()) { entry in
            WeekPlanWidgetView(entry: entry)
        }
        .configurationDisplayName("Weekly plan")
        .description("Sessions done toward your weekly aim.")
        .supportedFamilies([.systemMedium])
    }
}

private struct WeekPlanWidgetView: View {
    let entry: TrainingWidgetEntry

    var body: some View {
        let done = entry.payload?.weekDone ?? 0
        let planned = max(1, entry.payload?.weekPlanned ?? 3)
        let accent = Color(red: 0.96, green: 0.82, blue: 0)
        return ZStack {
            Color.black
            VStack(alignment: .leading, spacing: 12) {
                Text("THIS WEEK")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(accent)
                Text("\(done)/\(planned) sessions")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.15))
                        Capsule().fill(accent)
                            .frame(width: geo.size.width * CGFloat(min(1, Double(done) / Double(planned))))
                    }
                }
                .frame(height: 8)
                if let focus = entry.payload?.focusStationTitle {
                    Text("Focus: \(focus)")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
            }
            .padding()
        }
        .containerBackground(for: .widget) { Color.black }
    }
}