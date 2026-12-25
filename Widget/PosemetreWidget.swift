import ActivityKit
import SwiftUI
import WidgetKit

@main
struct PosemetreWidgets: WidgetBundle {
    var body: some Widget {
        HeldReadingActivity()
        BulbTimerActivity()
    }
}

struct HeldReadingActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: HeldReadingAttributes.self) { context in
            LockScreenCard(reading: context.state, isStale: context.isStale)
                .activityBackgroundTint(.black.opacity(0.8))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            let color: Color = context.isStale ? .orange : context.state.main.map(context.state.color) ?? .white
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.state.settingsLabel)
                        .font(.caption.weight(.medium))
                        .padding(.leading, 6)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.measuredAt, style: .time)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(context.isStale ? .orange : .white)
                        .padding(.trailing, 6)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ChoicesRow(reading: context.state, shutterSize: 26)
                        .opacity(context.isStale ? 0.5 : 1)
                }
            } compactLeading: {
                Text(context.state.main?.aperture ?? "—")
                    .font(.system(.body, design: .rounded).weight(.medium))
            } compactTrailing: {
                Text(context.state.main?.shutter ?? "—")
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(color)
                    .minimumScaleFactor(0.6)
            } minimal: {
                Image(systemName: "camera.aperture").foregroundStyle(color)
            }
            .keylineTint(color)
        }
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
