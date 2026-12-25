import ActivityKit
import Foundation
import WidgetKit

/// Garde la dernière mesure figée : pour le widget de l'écran verrouillé, et
/// pour la remettre à l'écran si iOS ferme l'app.
@MainActor
final class HeldReadingController {
    /// Vrai quand l'app a repris la mesure directe : le widget garde l'ancien
    /// réglage, mais il ne revient pas figer l'écran au lancement suivant.
    private let releasedKey = "heldReleased"
    private var shown: HeldReading?

    /// La mesure à remettre à l'écran, si elle est encore figée et récente.
    func restore() -> HeldReading? {
        // Une ancienne version affichait une carte : on retire celle qui reste.
        for activity in Activity<HeldReadingAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
        guard !UserDefaults.standard.bool(forKey: releasedKey),
              let reading = HeldReading.load(), reading.expiresAt > .now else { return nil }
        return reading
    }

    func show(ev100: Double, measuredAt: Date, setup: Setup, film: FilmStock?, filmSpeed: Int, correction: Int, fixed: FixedSetting?) {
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
        UserDefaults.standard.set(false, forKey: releasedKey)
        // Trop de lumière même au réglage extrême : rien d'utile à montrer.
        let next = reading.choices.isEmpty ? nil : reading
        guard next == nil || next != shown else { return }
        shown = next
        HeldReading.save(next)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// L'app mesure de nouveau. Le widget garde l'ancien réglage, et sert à
    /// revenir mesurer d'un geste.
    func release() {
        UserDefaults.standard.set(true, forKey: releasedKey)
    }
}
