import Foundation
import WidgetKit

enum TrainingWidgetPublisher {
    static func publish(snapshot: TrainingSnapshot) {
        let journey = snapshot.journey ?? TrainingJourney()
        let board = TrainingPlanBoard(sessions: snapshot.sessions, weeklyDays: journey.weeklyDays)
        let week = board.current
        let today = snapshot.workouts.first { $0.id == snapshot.selectedWorkoutID }
        var raceDays: Int?
        if let raceDate = journey.raceDate {
            let start = Calendar.current.startOfDay(for: Date())
            let end = Calendar.current.startOfDay(for: raceDate)
            raceDays = Calendar.current.dateComponents([.day], from: start, to: end).day
        }
        let payload = WidgetTrainingPayload(
            todayWorkoutTitle: today?.title ?? "Choose a session",
            todayMinutes: today?.estimatedMinutes ?? snapshot.preferences.timeBudget,
            weekDone: week?.doneCount ?? 0,
            weekPlanned: week?.plannedCount ?? journey.weeklyDays,
            raceDaysRemaining: raceDays,
            raceDateISO: journey.raceDate.map { ISO8601DateFormatter().string(from: $0) },
            focusStationTitle: journey.focusStation?.title,
            updatedAt: Date().timeIntervalSince1970)
        TrainingWidgetSync.write(payload)
        WidgetCenter.shared.reloadAllTimelines()
    }
}