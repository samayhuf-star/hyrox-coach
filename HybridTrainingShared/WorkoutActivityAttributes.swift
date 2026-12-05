import Foundation
import ActivityKit

struct WorkoutActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var stepTitle: String
        var stepIndex: Int
        var stepCount: Int
        var elapsedSeconds: Int
        var nextTitle: String?
        var isPaused: Bool
    }

    var workoutTitle: String
}