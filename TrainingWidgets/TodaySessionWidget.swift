import SwiftUI
import WidgetKit

struct TodaySessionWidget: Widget {
    let kind = "TodaySessionWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TrainingWidgetProvider()) { entry in
            TodaySessionWidgetView(entry: entry)
        }
        .configurationDisplayName("Today’s session")
        .description("Your next workout and race countdown.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct TodaySessionWidgetView: View {
    let entry: TrainingWidgetEntry

    var body: some View {
        ZStack {
            Color.black
            VStack(alignment: .leading, spacing: 8) {
                Text("SUREFIT")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color(red: 0.96, green: 0.82, blue: 0))
                Text(entry.payload?.todayWorkoutTitle ?? "Open Surefit Hyrox")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                if let days = entry.payload?.raceDaysRemaining {
                    Text(days == 0 ? "Race day" : "\(days) days to race")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(red: 0.96, green: 0.82, blue: 0))
                }
                Spacer(minLength: 0)
                Text("~\(entry.payload?.todayMinutes ?? 25) min")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            .padding()
        }
        .containerBackground(for: .widget) { Color.black }
    }
}