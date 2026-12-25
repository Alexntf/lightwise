import Foundation

/// Une mesure figée, prête à afficher hors de l'app.
/// Les libellés sont déjà calculés : l'extension n'a aucun calcul à refaire.
struct HeldReading: Codable, Hashable {
    struct Choice: Codable, Hashable {
        let aperture: String
        let shutter: String
        /// Le couple à régler : choisi à la main, sinon conseillé.
        let highlighted: Bool
        /// Optionnel : une mesure figée par une version plus ancienne ne l'a pas.
        /// Vrai aussi quand le couple sous-expose.
        var overexposed: Bool?
    }

    let ev100: Double
    let filmSpeed: Int
    /// Correction d'exposition, déjà comprise dans `choices`.
    let correction: Int
    let measuredAt: Date
    /// Diaphragme choisi à la main, pour le retrouver si iOS ferme l'app.
    let chosenAperture: Double?
    /// Ou la vitesse choisie, par son libellé.
    var chosenShutter: String?
    /// Le film, s'il est choisi. « gear » : nom gardé pour les mesures déjà figées.
    var gear: String?
    let choices: [Choice]

    /// Au-delà, la lumière a trop changé pour s'y fier.
    static let lifetime: TimeInterval = 3600

    static func formatCorrection(_ value: Int) -> String {
        value == 0 ? "0" : (value > 0 ? "+" : "−") + "\(abs(value))"
    }

    /// L'ordre change avec la langue : « 400 ISO », « ISO 400 ». En texte, sinon
    /// iOS écrit « 3 200 ».
    static func formatISO(_ value: Int) -> String { String(localized: "\(String(value)) ISO") }

    /// « 400 ISO », ou « 400 ISO · −1 » avec une correction.
    var settingsLabel: String {
        (gear.map { $0 + " · " } ?? "") + Self.formatISO(filmSpeed) + (correction == 0 ? "" : " · " + Self.formatCorrection(correction))
    }

    var expiresAt: Date { measuredAt.addingTimeInterval(Self.lifetime) }

    /// Le couple à régler. En pose B aucun n'est conseillé : on prend le plus ouvert.
    var main: Choice? { choices.first { $0.highlighted } ?? choices.first }
}
