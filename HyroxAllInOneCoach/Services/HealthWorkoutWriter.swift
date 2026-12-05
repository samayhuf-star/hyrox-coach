import Foundation
#if canImport(HealthKit)
import HealthKit
#endif

enum HealthWorkoutWriter {
    static func requestAuthorizationIfNeeded() async -> Bool {
        #if canImport(HealthKit)
        guard HKHealthStore.isHealthDataAvailable() else { return false }
        let store = HKHealthStore()
        let type = HKObjectType.workoutType()
        return await withCheckedContinuation { continuation in
            store.requestAuthorization(toShare: [type], read: []) { success, _ in
                continuation.resume(returning: success)
            }
        }
        #else
        return false
        #endif
    }

    static func save(session: SessionRecord) async {
        #if canImport(HealthKit)
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let store = HKHealthStore()
        let energy = HKQuantity(unit: .kilocalorie(), doubleValue: max(1, session.durationSeconds / 60 * 8))
        let workout = HKWorkout(activityType: .functionalStrengthTraining, start: session.startedAt, end: session.endedAt,
                                duration: session.durationSeconds, totalEnergyBurned: energy, totalDistance: nil, metadata: [
                                    HKMetadataKeyWorkoutBrandName: "Surefit Hyrox",
                                    "WorkoutTitle": session.workout.title,
                                ])
        try? await store.save(workout)
        #endif
    }
}