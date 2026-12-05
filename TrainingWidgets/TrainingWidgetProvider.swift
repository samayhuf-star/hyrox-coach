import WidgetKit

struct TrainingWidgetEntry: TimelineEntry {
    let date: Date
    let payload: WidgetTrainingPayload?
}

struct TrainingWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> TrainingWidgetEntry {
        TrainingWidgetEntry(date: .now, payload: sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (TrainingWidgetEntry) -> Void) {
        completion(TrainingWidgetEntry(date: .now, payload: TrainingWidgetSync.read() ?? sample))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TrainingWidgetEntry>) -> Void) {
        let entry = TrainingWidgetEntry(date: .now, payload: TrainingWidgetSync.read() ?? sample)
        let next = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private var sample: WidgetTrainingPayload {
        WidgetTrainingPayload(todayWorkoutTitle: "Build your engine", todayMinutes: 25, weekDone: 1,
                              weekPlanned: 3, raceDaysRemaining: 42, raceDateISO: nil, focusStationTitle: "Row",
                              updatedAt: Date().timeIntervalSince1970)
    }
}