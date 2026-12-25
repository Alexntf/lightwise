import ActivityKit
import SwiftUI
import WidgetKit

@main
struct LightwiseWidgets: WidgetBundle {
    var body: some Widget {
        HeldReadingWidget()
        BulbTimerActivity()
    }
}

/// Le temps qui reste avant de fermer l'obturateur.
struct BulbTimerActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BulbTimerAttributes.self) { context in
            HStack {
                Label("Pose B", systemImage: "timer").font(.headline)
                Spacer()
                countdown(context).font(.system(size: 40, weight: .semibold, design: .rounded))
            }
            .padding(16)
            .foregroundStyle(.white)
            .activityBackgroundTint(.black.opacity(0.8))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("Pose B", systemImage: "timer").padding(.leading, 6)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    countdown(context).font(.system(size: 30, weight: .semibold, design: .rounded)).padding(.trailing, 6)
                }
            } compactLeading: {
                Image(systemName: "timer")
            } compactTrailing: {
                countdown(context).frame(width: 48)
            } minimal: {
                Image(systemName: "timer")
            }
        }
    }

    @ViewBuilder
    private func countdown(_ context: ActivityViewContext<BulbTimerAttributes>) -> some View {
        if context.isStale {
            Text("Fermez").foregroundStyle(.orange)
        } else {
            Text(timerInterval: context.state.opensAt...context.state.closesAt, countsDown: true)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
        }
    }
}
