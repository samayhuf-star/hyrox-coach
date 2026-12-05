import Foundation

struct WidgetTrainingPayload: Codable, Sendable, Equatable {
    var todayWorkoutTitle: String
    var todayMinutes: Int
    var weekDone: Int
    var weekPlanned: Int
    var raceDaysRemaining: Int?
    var raceDateISO: String?
    var focusStationTitle: String?
    var updatedAt: TimeInterval
}

enum TrainingWidgetSync {
    static func write(_ payload: WidgetTrainingPayload) {
        guard let defaults = TrainingAppGroup.defaults else { return }
        if let data = try? JSONEncoder().encode(payload) {
            defaults.set(data, forKey: TrainingAppGroup.widgetPayloadKey)
        }
    }

    static func read() -> WidgetTrainingPayload? {
        guard let defaults = TrainingAppGroup.defaults,
              let data = defaults.data(forKey: TrainingAppGroup.widgetPayloadKey) else { return nil }
        return try? JSONDecoder().decode(WidgetTrainingPayload.self, from: data)
    }
}