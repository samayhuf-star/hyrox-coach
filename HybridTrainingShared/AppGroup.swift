import Foundation

enum TrainingAppGroup {
    static let identifier = "group.com.superapp.hyroxallinonecoachyzr40.shared"
    static let widgetPayloadKey = "widget_training_payload_v1"

    static var defaults: UserDefaults? {
        UserDefaults(suiteName: identifier)
    }
}