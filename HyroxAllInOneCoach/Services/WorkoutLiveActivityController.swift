import ActivityKit
import Foundation

@MainActor
enum WorkoutLiveActivityController {
    private static var activity: Activity<WorkoutActivityAttributes>?

    static func start(session: ActiveSession) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        end(dismiss: true)
        let attributes = WorkoutActivityAttributes(workoutTitle: session.workout.title)
        let state = contentState(for: session)
        do {
            activity = try Activity.request(attributes: attributes, content: .init(state: state, staleDate: nil), pushType: nil)
        } catch {
            NSLog("Live Activity start failed: %@", String(describing: error))
        }
    }

    static func sync(session: ActiveSession) {
        guard let activity else { return }
        let state = contentState(for: session)
        Task { @MainActor in
            await activity.update(.init(state: state, staleDate: nil))
        }
    }

    static func end(dismiss: Bool = false) {
        guard let activity else { return }
        let final = activity.content.state
        self.activity = nil
        Task { @MainActor in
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