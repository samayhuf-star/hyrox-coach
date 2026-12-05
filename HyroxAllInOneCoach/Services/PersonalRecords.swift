import Foundation

struct PersonalRecordRow: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let value: String
    let recordedAt: Date
}

struct PersonalRecordsSnapshot: Equatable, Sendable {
    let stationBests: [PersonalRecordRow]
    let raceRehearsalBest: PersonalRecordRow?
}

enum PersonalRecords {
    static func snapshot(sessions: [SessionRecord], units: UnitSystem) -> PersonalRecordsSnapshot {
        let qualifying = sessions.filter { $0.qualifiesForProgress }
        var stationMap: [String: (row: PersonalRecordRow, sort: Double)] = [:]
        for session in qualifying {
            for result in session.results where result.status == .completed {
                guard let step = session.workout.expandedSteps.first(where: { $0.step.id == result.stepID })?.step,
                      step.exerciseID != "rest",
                      let station = HyroxStation.raceOrder.first(where: { $0.exerciseID == step.exerciseID }),
                      let metric = metricValue(step: step, result: result, units: units) else { continue }
                let key = station.rawValue
                if let existing = stationMap[key], metric.sortKey <= existing.sort { continue }
                stationMap[key] = (PersonalRecordRow(id: key, title: station.title, value: metric.label, recordedAt: session.startedAt), metric.sortKey)
            }
        }
        let stationBests = stationMap.values.map(\.row).sorted { $0.title < $1.title }
        let raceBest = qualifying
            .filter { $0.workout.family == .raceRehearsal }
            .min(by: { $0.durationSeconds < $1.durationSeconds })
            .map {
                PersonalRecordRow(id: "race_rehearsal", title: "Race rehearsal", value: TrainingFormat.clock($0.durationSeconds),
                                recordedAt: $0.startedAt)
            }
        return PersonalRecordsSnapshot(stationBests: stationBests, raceRehearsalBest: raceBest)
    }

    static func newKeys(session: SessionRecord, allSessions: [SessionRecord], units: UnitSystem) -> Set<String> {
        let prior = allSessions.filter { $0.id != session.id }
        let before = snapshot(sessions: prior, units: units)
        let after = snapshot(sessions: prior + [session], units: units)
        var keys = Set<String>()
        for row in after.stationBests where row.recordedAt == session.startedAt {
            if before.stationBests.first(where: { $0.id == row.id })?.value != row.value { keys.insert(row.id) }
        }
        if let race = after.raceRehearsalBest, race.recordedAt == session.startedAt,
           before.raceRehearsalBest?.value != race.value {
            keys.insert(race.id)
        }
        return keys
    }

    private struct Metric {
        let label: String
        let sortKey: Double
    }

    private static func metricValue(step: WorkoutStep, result: StepResult, units: UnitSystem) -> Metric? {
        if step.targetKind == .time {
            let seconds = result.elapsedSeconds > 0 ? result.elapsedSeconds : step.target
            return Metric(label: TrainingFormat.clock(seconds), sortKey: -seconds)
        }
        if step.targetKind == .distance {
            let meters = result.actualTarget ?? step.target
            let shown = units.displayDistance(meters)
            return Metric(label: "\(TrainingFormat.number(shown)) \(units.distanceUnit)", sortKey: -meters)
        }
        let reps = result.actualTarget ?? step.target
        return Metric(label: "\(Int(reps)) reps", sortKey: -reps)
    }
}