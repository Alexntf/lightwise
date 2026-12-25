import SwiftUI

// Un seul sens par couleur : vert = conseillé, blanc = choisi, jaune = figé ou
// point de mesure, orange = attention, rouge = mal exposé.

extension ExposurePair {
    var apertureLabel: String { Format.aperture(aperture) }

    var shutterLabel: String {
        if let shutter, !needsBulb { return shutter.label }
        // À la main, une fraction de seconde n'a pas de sens au-delà de 10 s.
        return "B " + (bulbSeconds < 10 ? Format.seconds(bulbSeconds) : Format.wholeSeconds(bulbSeconds))
    }

    /// Pour la bague, où la place manque : « 500 » veut dire 1/500, comme sur l'appareil.
    var shortShutterLabel: String {
        if let shutter, !needsBulb {
            // « 2 » se lirait 2 s : les vitesses lentes gardent leur fraction.
            return shutter.seconds > 0.1 ? shutter.label : shutter.label.replacingOccurrences(of: "1/", with: "")
        }
        return bulbSeconds < 59.5 ? Format.wholeSeconds(bulbSeconds)
            : String(localized: "\(String(Int((bulbSeconds / 60).rounded()))) min")
    }

    var shutterColor: Color {
        if isMisexposed { return .red }
        return motion.needsCare ? .orange : .white
    }

    /// « surexposé de 1 1/3 IL », quand le réglage ne convient pas.
    var misexposureLabel: String {
        let gap = Format.thirds(deltaStops) ?? "0"
        return quality == .tooBright ? String(localized: "surexposé de \(gap) IL") : String(localized: "sous-exposé de \(gap) IL")
    }

    /// Écart avec l'exposition mesurée, ou `nil` s'il ne se voit pas : 1/3 de
    /// diaphragme ne se voit pas sur un négatif, mais se voit sur une diapo.
    var gapLabel: String? {
        guard quality != .bulb, !isMisexposed, let gap = Format.thirds(deltaStops),
              onSlide || abs(deltaStops) >= 0.5 else { return nil }
        return deltaStops > 0 ? String(localized: "photo un peu plus claire (+\(gap))")
            : String(localized: "photo un peu plus sombre (−\(gap))")
    }
}
