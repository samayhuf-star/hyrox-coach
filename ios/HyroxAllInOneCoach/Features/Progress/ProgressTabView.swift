import SwiftUI

/// Progress at a glance: this week's rings, the six-week block, the training mix, streak, XP,
/// badges and history. Deeper insights stay behind Hybrid Plus.
struct ProgressTabView: View {
    @Environment(PlusPurchaseStore.self) private var plus
    let repository: TrainingRepository
    let engine: WorkoutSessionEngine
    let actions: ShellActions
    private var journey: TrainingJourney { repository.state.journey ?? TrainingJourney() }
    private var rewards: TrainingRewards { TrainingRewards(sessions: repository.sessions) }

    var body: some View {
        let board = TrainingPlanBoard(sessions: repository.sessions, weeklyDays: journey.weeklyDays)
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                WeekRingsCard(days: repository.weekDays(), sessions: repository.sessions, journey: journey,
                              timeBudget: repository.preferences.timeBudget) { actions.select(.plan) }
                    .trainingReveal()
                BlockChart(board: board).trainingReveal(delay: 0.04)
                MixCard(sessions: repository.sessions).trainingReveal(delay: 0.06)
                if journey.rewardsEnabled {
                    LevelCard(rewards: rewards) { actions.open(.rewards) }.trainingReveal(delay: 0.08)
                    badges
                }
                insightsCard
                history
                ShortcutCard(title: "Weekly rhythm & rewards", detail: "Change training days, goal and whether XP and badges show.",
                             symbol: "slider.horizontal.3", tone: .neutral) { actions.open(.journey) }
            }
            .padding(.horizontal, TrainingLayout.gutter).padding(.top, 8).padding(.bottom, 24)
            .frame(maxWidth: TrainingLayout.maxWidth).frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }

    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: "Your training", color: TrainingTheme.accent)
                Text("Progress").trainingTitle()
            }
            Spacer()
            let streak = TrainingStreak.activeWeeks(sessions: repository.sessions)
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(streak)").font(.trainingNumber(40, relativeTo: .title)).foregroundStyle(streak > 0 ? TrainingTheme.accent : TrainingTheme.secondary)
                Text(streak == 1 ? "WEEK STREAK" : "WEEKS STREAK").font(.caption2.weight(.heavy)).tracking(1)
                    .foregroundStyle(TrainingTheme.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(streak) week streak")
        }
    }

    @ViewBuilder private var badges: some View {
        let list = rewards.badges
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Badges", subtitle: "\(list.filter(\.earned).count) of \(list.count) earned",
                           actionTitle: "All rewards") { actions.open(.rewards) }
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(list) { badge in BadgeChip(badge: badge) }
                }
                .padding(.vertical, 2)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var insightsCard: some View {
        Button { actions.open(plus.isPlus ? .feature(.insights) : .plus) } label: {
            HStack(spacing: 14) {
                SymbolTile(symbol: PlusFeature.insights.symbol, tone: .gold, size: 48)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("Progress insights").font(.headline).foregroundStyle(TrainingTheme.primary)
                        if !plus.isPlus { PlusBadge() }
                    }
                    Text(plus.isPlus ? "Trends, station balance and your strongest weeks."
                                     : "Unlock trends, station balance and your strongest weeks with Hybrid Plus.")
                        .font(.subheadline).foregroundStyle(TrainingTheme.secondary)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: plus.isPlus ? "chevron.right" : "lock.fill").foregroundStyle(TrainingTheme.secondary)
            }
            .trainingPanel(padding: 16)
        }
        .buttonStyle(TrainingCardButtonStyle())
    }

    @ViewBuilder private var history: some View {
        let recent = Array(repository.sessions.prefix(5))
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "History", subtitle: recent.isEmpty ? "Saved sessions show up here." : nil,
                           actionTitle: repository.sessions.count > recent.count ? "See all" : nil) { actions.open(.history) }
            if recent.isEmpty {
                Button(action: actions.start) {
                    Label("Start today’s workout", systemImage: "play.fill")
                }
                .buttonStyle(TrainingButtonStyle(.primary))
            }
            ForEach(recent) { record in
                Button { actions.open(.session(record)) } label: {
                    SessionHistoryRow(record: record).trainingPanel(padding: 16)
                }
                .buttonStyle(TrainingCardButtonStyle())
            }
        }
    }
}

/// Six bars, one per week of the block: planned sessions as the track, finished sessions filled.
private struct BlockChart: View {
    let board: TrainingPlanBoard
    @ScaledMetric(relativeTo: .body) private var chartHeight = 120.0
    var body: some View {
        let maxCount = max(1, board.weeks.map { max($0.plannedCount, $0.doneCount) }.max() ?? 1)
        let done = board.weeks.reduce(0) { $0 + $1.doneCount }
        let planned = board.weeks.reduce(0) { $0 + $1.plannedCount }
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Six-week block").font(.headline)
                    Text("Planned sessions vs. sessions done").font(.caption).foregroundStyle(TrainingTheme.secondary)
                }
                Spacer()
                Text("\(done)/\(planned)").font(.trainingNumber(30, relativeTo: .title2))
            }
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(board.weeks.enumerated()), id: \.element.id) { index, week in
                    VStack(spacing: 6) {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 8, style: .continuous).fill(TrainingTheme.inset)
                                .frame(height: chartHeight * CGFloat(week.plannedCount) / CGFloat(maxCount))
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(week.doneCount >= week.plannedCount && week.plannedCount > 0
                                      ? AnyShapeStyle(TrainingTheme.success) : AnyShapeStyle(TrainingTheme.actionGradient))
                                .frame(height: chartHeight * CGFloat(week.doneCount) / CGFloat(maxCount))
                        }
                        .frame(height: chartHeight, alignment: .bottom)
                        .overlay(alignment: .top) {
                            if week.isCurrent {
                                Text("NOW").font(.caption2.weight(.heavy)).foregroundStyle(TrainingTheme.accent).offset(y: -16)
                            }
                        }
                        Text("W\(index + 1)").font(.caption.weight(.bold).monospacedDigit())
                            .foregroundStyle(week.isCurrent ? TrainingTheme.primary : TrainingTheme.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Week \(index + 1)\(week.isCurrent ? ", this week" : "")")
                    .accessibilityValue("\(week.doneCount) of \(week.plannedCount) sessions done")
                }
            }
            .padding(.top, 14)
        }
        .trainingPanel()
    }
}

/// Run / strength / race-style split of everything saved in the last six weeks.
private struct MixCard: View {
    let sessions: [SessionRecord]
    var body: some View {
        let since = Calendar.current.date(byAdding: .weekOfYear, value: -6, to: .now) ?? .now
        let recent = sessions.filter { $0.qualifiesForProgress && $0.startedAt >= since }
        let kinds: [PlanDayKind] = [.run, .strength, .raceStyle]
        let counts = kinds.map { kind in recent.filter { PlanDayKind(family: $0.workout.family) == kind }.count }
        let total = max(1, counts.reduce(0, +))
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Training mix").font(.headline)
                Text(recent.isEmpty ? "Your split appears after your first saved session." : "Last six weeks · \(recent.count) sessions")
                    .font(.caption).foregroundStyle(TrainingTheme.secondary)
            }
            GeometryReader { geometry in
                HStack(spacing: 3) {
                    if recent.isEmpty {
                        Capsule().fill(TrainingTheme.inset)
                    } else {
                        ForEach(Array(kinds.enumerated()), id: \.offset) { index, kind in
                            if counts[index] > 0 {
                                Capsule().fill(kind.fill)
                                    .frame(width: max(8, (geometry.size.width - 6) * CGFloat(counts[index]) / CGFloat(total)))
                            }
                        }
                    }
                }
            }
            .frame(height: 14)
            .accessibilityHidden(true)
            HStack(spacing: 0) {
                ForEach(Array(kinds.enumerated()), id: \.offset) { index, kind in
                    VStack(alignment: .leading, spacing: 2) {
                        Label(kind.title, systemImage: kind.symbol).font(.caption.weight(.semibold)).foregroundStyle(kind.color)
                        Text("\(counts[index])").font(.trainingNumber(28, relativeTo: .title3))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .trainingPanel()
    }
}

private struct LevelCard: View {
    let rewards: TrainingRewards
    let open: () -> Void
    var body: some View {
        Button(action: open) {
            HStack(spacing: 16) {
                ZStack {
                    ProgressRing(progress: Double(rewards.levelXP) / 250, color: TrainingTheme.accent, lineWidth: 8)
                    VStack(spacing: -2) {
                        Text("LVL").font(.caption2.weight(.heavy)).foregroundStyle(TrainingTheme.secondary)
                        Text("\(rewards.level)").font(.trainingNumber(30, relativeTo: .title2))
                    }
                }
                .frame(width: 76, height: 76)
                VStack(alignment: .leading, spacing: 4) {
                    Text(rewards.levelTitle).font(.headline).foregroundStyle(TrainingTheme.primary)
                    Text("\(rewards.totalXP) XP total").font(.subheadline.monospacedDigit()).foregroundStyle(TrainingTheme.accent)
                    Text("\(rewards.nextLevelXP) XP to level \(rewards.level + 1). XP rewards showing up, not speed.")
                        .font(.caption).foregroundStyle(TrainingTheme.secondary)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .trainingPanel()
        }
        .buttonStyle(TrainingCardButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens rewards.")
    }
}

private struct BadgeChip: View {
    let badge: TrainingBadge
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                Circle().fill(badge.earned ? AnyShapeStyle(TrainingTheme.actionGradient) : AnyShapeStyle(TrainingTheme.inset))
                Image(systemName: badge.symbol).font(.title3.weight(.bold))
                    .foregroundStyle(badge.earned ? TrainingTheme.onAccent : TrainingTheme.secondary)
            }
            .frame(width: 48, height: 48)
            Text(badge.title).font(.subheadline.weight(.semibold)).lineLimit(2)
            if badge.earned {
                Label("Earned", systemImage: "checkmark").font(.caption2.weight(.heavy)).foregroundStyle(TrainingTheme.success)
            } else {
                ProgressView(value: badge.progress).tint(TrainingTheme.accent)
                Text("\(min(badge.current, badge.target))/\(badge.target)").font(.caption2.monospacedDigit())
                    .foregroundStyle(TrainingTheme.secondary)
            }
        }
        .padding(14)
        .frame(width: 140, alignment: .topLeading)
        .frame(minHeight: 150, alignment: .topLeading)
        .background(TrainingTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(badge.earned ? TrainingTheme.accent.opacity(0.5) : TrainingTheme.border))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(badge.title), \(badge.earned ? "earned" : "\(badge.current) of \(badge.target)"). \(badge.detail)")
    }
}
