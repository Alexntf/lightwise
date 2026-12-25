import SwiftUI
import WidgetKit

/// Sur l'écran verrouillé, sous l'heure : le dernier réglage figé. Un appui
/// ouvre l'app et relance une mesure.
struct HeldReadingWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "heldReading", provider: HeldProvider()) { entry in
            HeldWidgetView(entry: entry)
                .containerBackground(.clear, for: .widget)
                .widgetURL(HeldReading.measureURL)
        }
        .configurationDisplayName("Dernière mesure")
        .description("Votre réglage. Un appui relance une mesure.")
        .supportedFamilies([.accessoryRectangular, .accessoryCircular])
    }
}

struct HeldEntry: TimelineEntry {
    let date: Date
    var reading: HeldReading?
    var isStale = false
}

struct HeldProvider: TimelineProvider {
    private static let example = HeldReading(ev100: 12, filmSpeed: 400, correction: 0, measuredAt: .now, chosenAperture: nil,
                                             choices: [.init(aperture: "f/8", shutter: "1/125", highlighted: true)])

    func placeholder(in context: Context) -> HeldEntry { .init(date: .now, reading: Self.example) }

    func getSnapshot(in context: Context, completion: @escaping (HeldEntry) -> Void) {
        completion(.init(date: .now, reading: context.isPreview ? Self.example : HeldReading.load()))
    }

    /// Trois moments : récente, ancienne après 15 min, effacée après 1 h.
    func getTimeline(in context: Context, completion: @escaping (Timeline<HeldEntry>) -> Void) {
        guard let reading = HeldReading.load(), reading.expiresAt > .now else {
            return completion(.init(entries: [.init(date: .now)], policy: .never))
        }
        let staleAt = reading.measuredAt.addingTimeInterval(HeldReading.staleAfter)
        var entries = [HeldEntry(date: .now, reading: reading, isStale: staleAt <= .now)]
        if staleAt > .now { entries.append(.init(date: staleAt, reading: reading, isStale: true)) }
        entries.append(.init(date: reading.expiresAt))
        completion(.init(entries: entries, policy: .never))
    }
}

struct HeldWidgetView: View {
    let entry: HeldEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if family == .accessoryCircular { circle } else { rectangle }
    }

    private var icon: Image { Image(systemName: "camera.metering.center.weighted") }

    @ViewBuilder
    private var rectangle: some View {
        if let reading = entry.reading, let main = reading.main {
            VStack(alignment: .leading, spacing: 1) {
                HStack(alignment: .firstTextBaseline, spacing: 9) {
                    Text(main.aperture)
                    Text(main.shutter)
                }
                .font(.system(size: 27, weight: .semibold, design: .rounded))
                .opacity(entry.isStale ? 0.6 : 1)
                .widgetAccentable()
                (entry.isStale ? Text("Figé à \(reading.measuredAt, style: .time) · ancien") : Text("Figé à \(reading.measuredAt, style: .time)"))
                    .font(.caption.weight(.medium))
                Label { Text("Remesurer") } icon: { icon }
                    .font(.caption.weight(.semibold))
            }
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            Label { Text("Mesurer") } icon: { icon }
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var circle: some View {
        ZStack {
            AccessoryWidgetBackground()
            if let main = entry.reading?.main, !entry.isStale {
                VStack(spacing: 0) {
                    Text(main.aperture)
                    Text(main.shutter)
                }
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(6)
            } else {
                icon.font(.title2)
            }
        }
        .accessibilityLabel("Mesurer")
    }
}
