import SwiftUI
import WidgetKit

@main
struct TrainingWidgetsBundle: WidgetBundle {
    var body: some Widget {
        TodaySessionWidget()
        WeekPlanWidget()
        WorkoutLiveActivityWidget()
    }
}