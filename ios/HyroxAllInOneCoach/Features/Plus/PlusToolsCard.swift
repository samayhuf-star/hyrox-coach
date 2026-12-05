import SwiftUI

/// Opens a Plus tool when the person has Plus, otherwise the paywall focused on that tool.
struct PlusFeatureView: View {
    @Environment(PlusPurchaseStore.self) private var store
    let repository: TrainingRepository
    let feature: PlusFeature
    var workout: WorkoutDefinition? = nil
    var body: some View {
        Group {
            if store.isPlus {
                switch feature {
                case .builder: CustomWorkoutBuilderView(repository: repository, workout: workout)
                case .insights: ProgressInsightsView(repository: repository)
                }
            } else { PlusPaywallView(focus: feature) }
        }
    }
}
