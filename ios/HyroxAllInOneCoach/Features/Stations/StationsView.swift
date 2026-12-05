import SwiftUI

/// The race, station by station: all eight stations plus the run, each with a demo, cues,
/// pacing, the substitutions the app uses and the workouts that train it.
struct StationsView: View {
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    let actions: ShellActions
    @State private var path: [String] = []

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    runCard
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeading(title: "The eight stations", subtitle: "In race order. 1 km of running before each one.")
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(StationGuide.stations) { station in
                                NavigationLink(value: station.id) { StationTile(station: station, workouts: workoutCount(station)) }
                                    .buttonStyle(TrainingCardButtonStyle())
                            }
                        }
                    }
                    ShortcutCard(title: "All movement demos", detail: "Every exercise in the app, with looping demos and cues.",
                                 symbol: "play.rectangle.on.rectangle.fill", tone: .neutral) { actions.open(.demos) }
                    Text("Race formats describe the standard open division. Hybrid Trainer is not affiliated with HYROX.")
                        .font(.footnote).foregroundStyle(TrainingTheme.secondary)
                }
                .padding(.horizontal, TrainingLayout.gutter).padding(.top, 8).padding(.bottom, 24)
                .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                if let station = StationGuide.find(id) {
                    StationDetailView(station: station, repository: repository, engine: engine, actions: actions)
                }
            }
            .trainingScreen()
        }
    }

    private func workoutCount(_ station: StationGuide) -> Int {
        repository.workouts.filter { station.isTrained(by: $0) }.count
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Eyebrow(text: "Race library", color: TrainingTheme.accent)
            Text("Stations").trainingTitle()
            Text("Learn each station, how to pace it, and what to do when you don’t have the kit.")
                .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var runCard: some View {
        let run = StationGuide.run
        return NavigationLink(value: run.id) {
            HStack(spacing: 16) {
                ExerciseDemoThumbnail(exercise: run.exercise, size: 72)
                VStack(alignment: .leading, spacing: 4) {
                    Eyebrow(text: "8 × 1 km", color: TrainingTheme.accent)
                    Text("The run").font(.trainingDisplay(.title)).textCase(.uppercase)
                    Text("Half the race is running. Pace it to arrive at each station ready to work.")
                        .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.body.weight(.bold)).foregroundStyle(TrainingTheme.secondary)
            }
            .padding(18)
            .background { TrainingGlow(intensity: 0.7) }
            .clipShape(RoundedRectangle(cornerRadius: TrainingLayout.heroRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: TrainingLayout.heroRadius, style: .continuous).strokeBorder(TrainingTheme.border))
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityHint("Opens the run guide.")
    }
}

private struct StationTile: View {
    let station: StationGuide
    let workouts: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                Text(station.label).font(.trainingNumber(34, relativeTo: .title)).foregroundStyle(TrainingTheme.accent)
                Spacer()
                ExerciseDemoThumbnail(exercise: station.exercise, size: 48)
            }
            Text(station.exercise.title).font(.headline).foregroundStyle(TrainingTheme.primary)
                .lineLimit(2).multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(station.raceFormat).font(.caption.weight(.semibold)).foregroundStyle(TrainingTheme.secondary).lineLimit(1)
            Text(workouts == 1 ? "1 workout" : "\(workouts) workouts")
                .font(.caption2.weight(.heavy)).textCase(.uppercase).tracking(0.8)
                .foregroundStyle(workouts > 0 ? TrainingTheme.success : TrainingTheme.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 168, alignment: .topLeading)
        .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: TrainingLayout.cardRadius, style: .continuous).strokeBorder(TrainingTheme.border))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Station \(station.number ?? 0), \(station.exercise.title), \(station.raceFormat), \(workouts) workouts")
    }
}

struct StationDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let station: StationGuide
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    let actions: ShellActions

    private var workouts: [WorkoutDefinition] { repository.workouts.filter { station.isTrained(by: $0) } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero
                ExerciseDemoPlayer(exercise: station.exercise) { actions.open(.guide(station.exercise)) }
                infoCard(title: "How to move", symbol: "figure.strengthtraining.functional", text: station.exercise.cues)
                infoCard(title: "Focus", symbol: "scope", text: station.focus)
                infoCard(title: "Pacing", symbol: "speedometer", text: station.pacing)
                substitutions
                trainingWorkouts
                SafetyNote()
            }
            .padding(.horizontal, TrainingLayout.gutter).padding(.top, 8).padding(.bottom, 24)
            .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .navigationTitle(station.exercise.title)
        .navigationBarTitleDisplayMode(.inline)
        .trainingScreen()
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                StatusPill(text: station.number.map { "Station \($0) of 8" } ?? "Between every station",
                           symbol: station.number == nil ? "figure.run" : "flag.fill")
                if let equipment = station.equipment {
                    StatusPill(text: equipment.title, symbol: "wrench.and.screwdriver.fill", tone: .neutral)
                }
            }
            Text(station.exercise.title).trainingTitle()
            Label(station.raceFormat, systemImage: "ruler").font(.headline).foregroundStyle(TrainingTheme.accent)
        }
    }

    private func infoCard(title: String, symbol: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            SymbolTile(symbol: symbol, tone: .gold, size: 40)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(text).font(.body).foregroundStyle(TrainingTheme.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .trainingPanel(padding: 16)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var substitutions: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "No kit? Substitutions", subtitle: station.substitutionNote)
            if station.substitutions.isEmpty {
                Label("No equipment needed. Every workout keeps this one as written.", systemImage: "checkmark.circle.fill")
                    .font(.subheadline).foregroundStyle(TrainingTheme.success)
                    .trainingPanel(padding: 16)
            } else {
                ForEach(station.substitutions) { exercise in
                    Button { actions.open(.guide(exercise)) } label: {
                        HStack(spacing: 12) {
                            ExerciseDemoThumbnail(exercise: exercise, size: 52)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(exercise.title).font(.headline).foregroundStyle(TrainingTheme.primary)
                                Text("Training alternative, not an official race movement")
                                    .font(.caption).foregroundStyle(TrainingTheme.secondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "play.circle.fill").font(.title2).foregroundStyle(TrainingTheme.accent)
                        }
                        .trainingPanel(padding: 12)
                    }
                    .buttonStyle(TrainingCardButtonStyle())
                    .accessibilityHint("Opens the movement guide.")
                }
            }
        }
    }

    @ViewBuilder private var trainingWorkouts: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Workouts that train it",
                           subtitle: workouts.isEmpty ? "None of your current workouts include this station yet." : nil)
            ForEach(workouts) { workout in
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(workout.title).font(.headline)
                        Text("\(workout.estimatedMinutes) min · \(workout.level.title)")
                            .font(.subheadline.monospacedDigit()).foregroundStyle(TrainingTheme.secondary)
                    }
                    Spacer(minLength: 8)
                    Button {
                        actions.startWorkout(workout.id)
                    } label: {
                        Label(engine.active?.workout.id == workout.id ? "Resume" : "Start", systemImage: "play.fill")
                            .font(.subheadline.weight(.heavy)).textCase(.uppercase)
                            .padding(.horizontal, 16).frame(minHeight: 44)
                            .foregroundStyle(TrainingTheme.onAccent)
                            .background(TrainingTheme.actionGradient, in: Capsule())
                    }
                    .buttonStyle(TrainingCardButtonStyle())
                    .disabled(engine.active != nil && engine.active?.workout.id != workout.id)
                    .accessibilityLabel("Start \(workout.title)")
                }
                .trainingPanel(padding: 14)
            }
            if engine.active != nil {
                Text("Finish or end the workout in progress to start a different one.")
                    .font(.footnote).foregroundStyle(TrainingTheme.secondary)
            }
        }
    }
}
