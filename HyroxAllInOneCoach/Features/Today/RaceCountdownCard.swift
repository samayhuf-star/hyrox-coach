import SwiftUI

struct RaceCountdownCard: View {
    let journey: TrainingJourney

    var body: some View {
        if let raceDate = journey.raceDate {
            let days = Calendar.current.dateComponents(
                [.day],
                from: Calendar.current.startOfDay(for: .now),
                to: Calendar.current.startOfDay(for: raceDate)
            ).day ?? 0
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: "Race countdown", color: TrainingTheme.accent)
                    Text(days == 0 ? "Race day" : days < 0 ? "Race passed" : "\(days) days to go")
                        .font(.title2.weight(.bold))
                    Text(raceDate, format: .dateTime.weekday(.wide).month(.wide).day().year())
                        .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                    Text(journey.division.title)
                        .font(.caption.weight(.semibold)).foregroundStyle(TrainingTheme.accent)
                }
                Spacer(minLength: 0)
                Image(systemName: "flag.checkered")
                    .font(.title)
                    .foregroundStyle(TrainingTheme.accent)
                    .accessibilityHidden(true)
            }
            .trainingPanel(padding: 16)
            .accessibilityElement(children: .combine)
        }
    }
}