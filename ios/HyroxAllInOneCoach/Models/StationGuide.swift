import Foundation

/// The eight race stations in race order, plus the run between them. UI content only: the exercises,
/// cues and demo clips come from `ExerciseCatalog`, and the substitutions mirror the ones
/// `WorkoutFactory` uses when equipment is missing.
struct StationGuide: Identifiable, Equatable, Sendable {
    let id: String
    /// 1–8 for stations, nil for the run.
    let number: Int?
    let exerciseID: String
    let raceFormat: String
    let focus: String
    let pacing: String
    let equipment: Equipment?
    /// Exercise IDs the app swaps in when the equipment isn't available.
    let substitutionIDs: [String]
    let substitutionNote: String

    var exercise: Exercise { ExerciseCatalog.find(exerciseID) }
    var substitutions: [Exercise] { substitutionIDs.map(ExerciseCatalog.find) }
    var label: String { number.map { String(format: "%02d", $0) } ?? "RUN" }

    static let all: [StationGuide] = [
        StationGuide(id: "skierg", number: 1, exerciseID: "ski", raceFormat: "1,000 m SkiErg",
                     focus: "Long arms, hinge at the hips and let your legs add the drive.",
                     pacing: "Settle into a pace you could hold for twice as long. It sets up the whole race.",
                     equipment: .skiErg, substitutionIDs: ["walk"],
                     substitutionNote: "No SkiErg? Workouts swap in a brisk walk for the same time."),
        StationGuide(id: "sledpush", number: 2, exerciseID: "sled", raceFormat: "50 m sled push",
                     focus: "Arms locked, body low, short driving steps.",
                     pacing: "Keep the sled moving. Stopping and restarting costs the most energy.",
                     equipment: .sled, substitutionIDs: ["march"],
                     substitutionNote: "No sled? Workouts swap in marching in place with high, driving knees."),
        StationGuide(id: "sledpull", number: 3, exerciseID: "sledpull", raceFormat: "50 m sled pull",
                     focus: "Sit back, pull hand over hand, keep the rope away from your feet.",
                     pacing: "Long, steady pulls. Use your legs to lean back and save your grip.",
                     equipment: .sled, substitutionIDs: ["march"],
                     substitutionNote: "No sled? Workouts swap in marching in place for the same time."),
        StationGuide(id: "burpee", number: 4, exerciseID: "burpee", raceFormat: "80 m burpee broad jump",
                     focus: "Chest down, stand up, jump forward and land softly.",
                     pacing: "Small, repeatable jumps. Step back and step up whenever you need to.",
                     equipment: nil, substitutionIDs: [],
                     substitutionNote: "No equipment needed. Step back and step up instead of jumping to make it easier."),
        StationGuide(id: "row", number: 5, exerciseID: "row", raceFormat: "1,000 m row",
                     focus: "Legs, then body, then arms. Return in reverse.",
                     pacing: "Long strokes at a steady rate. Use it to bring your breathing back down.",
                     equipment: .rower, substitutionIDs: ["march"],
                     substitutionNote: "No rower? Workouts swap in marching in place for the same time."),
        StationGuide(id: "carry", number: 6, exerciseID: "carry", raceFormat: "200 m farmer’s carry",
                     focus: "Tall posture, shoulders down, quick steady steps.",
                     pacing: "Walk briskly. Put the weights down before your grip fails, not after.",
                     equipment: .kettlebell, substitutionIDs: ["march"],
                     substitutionNote: "No weights? Workouts swap in marching in place, tall and braced."),
        StationGuide(id: "sandbag", number: 7, exerciseID: "sandbag", raceFormat: "100 m sandbag lunges",
                     focus: "Bag secure on your shoulders, upright torso, controlled knee.",
                     pacing: "Find a rhythm and keep it. Short pauses beat long stops.",
                     equipment: .sandbag, substitutionIDs: ["lunge"],
                     substitutionNote: "No sandbag? Workouts swap in bodyweight reverse lunges."),
        StationGuide(id: "wallball", number: 8, exerciseID: "wallball", raceFormat: "100 wall balls",
                     focus: "Full squat, drive up, throw to the target, catch softly.",
                     pacing: "Break the set early into sets you can repeat, then keep the breaks short.",
                     equipment: .wallBall, substitutionIDs: ["squat"],
                     substitutionNote: "No wall ball? Workouts swap in bodyweight squats."),
        StationGuide(id: "run", number: nil, exerciseID: "run", raceFormat: "8 × 1 km run, one before each station",
                     focus: "Relaxed shoulders, quick light steps, steady breathing.",
                     pacing: "The first run should feel easy. Most of the race is running, so save something.",
                     equipment: .runningSpace, substitutionIDs: ["march"],
                     substitutionNote: "No running space? Workouts swap in marching in place.")
    ]
    static var stations: [StationGuide] { all.filter { $0.number != nil } }
    static var run: StationGuide { all.first { $0.number == nil }! }
    static func find(_ id: String) -> StationGuide? { all.first { $0.id == id } }

    /// True when a workout trains this station, directly or with one of its substitutions standing in.
    func isTrained(by workout: WorkoutDefinition) -> Bool {
        let steps = workout.warmup + workout.main + workout.cooldown
        return steps.contains { step in
            directIDs.contains(step.exerciseID) || (step.substitutionFor.map { matchesName($0) } ?? false)
        }
    }
    /// Reverse lunges are the same pattern as sandbag lunges, so they count without a label.
    private var directIDs: Set<String> { exerciseID == "sandbag" ? ["sandbag", "lunge"] : [exerciseID] }
    private func matchesName(_ name: String) -> Bool {
        let lowered = name.lowercased()
        return lowered == exercise.title.lowercased() || (exerciseID == "run" && lowered.contains("run"))
    }
}
