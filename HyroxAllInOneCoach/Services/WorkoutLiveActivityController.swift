import ActivityKit
import Foundation

@MainActor
enum WorkoutLiveActivityController {
    static func start(session: ActiveSession) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        Task { await end(dismiss: true) }
        let attributes = WorkoutActivityAttributes(workoutTitle: session.workout.title)
        let state = contentState(for: session)
        do {
            _ = try Activity.request(attributes: attributes, content: .init(state: state, staleDate: nil), pushType: nil)
        } catch {
            NSLog("Live Activity start failed: %@", String(describing: error))
        }
    }

    static func sync(session: ActiveSession) async {
        let state = contentState(for: session)
        let content = ActivityContent(state: state, staleDate: nil)
        for activity in Activity<WorkoutActivityAttributes>.activities {
            await activity.update(content)
        }
    }

    static func end(dismiss: Bool = false) async {
        for activity in Activity<WorkoutActivityAttributes>.activities {
            let final = activity.content.state
            await activity.end(.init(state: final, staleDate: nil), dismissalPolicy: dismiss ? .immediate : .default)
        }
    }

    private static func contentState(for session: ActiveSession) -> WorkoutActivityAttributes.ContentState {
        let current = session.current?.step.title ?? "Workout"
        let nextIndex = session.cursor + 1
        let next = session.steps.indices.contains(nextIndex) ? session.steps[nextIndex].step.title : nil
        return WorkoutActivityAttributes.ContentState(
            stepTitle: current,
            stepIndex: session.cursor,
            stepCount: max(1, session.steps.count),
            elapsedSeconds: Int(session.totalElapsed(at: Date()).rounded()),
            nextTitle: next,
            isPaused: session.isPaused)
    }
}