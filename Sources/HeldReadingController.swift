import ActivityKit
import Foundation

/// Garde la mesure figée visible dans la Dynamic Island et sur l'écran
/// verrouillé. Sans autorisation « Activités en direct », ne fait rien.
@MainActor
final class HeldReadingController {
    private var current: Activity<HeldReadingAttributes>?
    /// Les appels ActivityKit sont asynchrones : cette file garde leur ordre.
    private var queue: Task<Void, Never>?

    /// Mesure encore affichée si iOS a fermé l'app entre-temps. Rend la
    /// mesure à remettre à l'écran, et retire les mesures trop anciennes.
    func restore() -> HeldReading? {
        guard current == nil else { return nil }
        for activity in Activity<HeldReadingAttributes>.activities {
            if current == nil, isShown(activity), activity.content.state.expiresAt > .now {
                current = activity
            } else {
                end(activity)
            }
        }
        return current?.content.state
    }

    func show(ev100: Double, measuredAt: Date, setup: Setup, film: FilmStock?, filmSpeed: Int, correction: Int, fixed: FixedSetting?) {
        let shown = current.flatMap { isShown($0) ? $0 : nil }
        let ev = Film.ev(iso: filmSpeed, ev100: ev100, correction: correction)
        let rows = setup.heldPairs(ev: ev, fixed: fixed).corrected(for: film)
        var chosenAperture: Double?, chosenShutter: String?
        switch fixed {
        case .aperture(let value): chosenAperture = value
        case .shutter(let speed):  chosenShutter = speed.label
        case nil: break
        }
        let reading = HeldReading(
            ev100: ev100,
            filmSpeed: filmSpeed,
            correction: correction,
            measuredAt: measuredAt,
            chosenAperture: chosenAperture,
            chosenShutter: chosenShutter,
            gear: film?.shortName,
            choices: rows.map {
                .init(aperture: $0.apertureLabel, shutter: $0.shutterLabel, highlighted: fixed?.matches($0) ?? $0.recommended,
                      overexposed: $0.isMisexposed)
            }
        )
        // Trop de lumière même au réglage extrême : rien d'utile à montrer.
        guard !reading.choices.isEmpty else { return hide() }

        let content = ActivityContent(state: reading, staleDate: reading.expiresAt)
        if let shown {
            enqueue { await shown.update(content) }
        } else if ActivityAuthorizationInfo().areActivitiesEnabled {
            current = try? Activity.request(attributes: HeldReadingAttributes(), content: content)
        }
    }

    func hide() {
        if let current { end(current) }
        current = nil
    }

    private func isShown(_ activity: Activity<HeldReadingAttributes>) -> Bool {
        activity.activityState == .active || activity.activityState == .stale
    }

    private func end(_ activity: Activity<HeldReadingAttributes>) {
        enqueue { await activity.end(nil, dismissalPolicy: .immediate) }
    }

    private func enqueue(_ work: @escaping () async -> Void) {
        let before = queue
        queue = Task {
            await before?.value
            await work()
        }
    }
}
