// Copie figée du calcul validé sur pellicule le 2026-12-25. Ne pas modifier.
import Foundation
enum Reference {


/// Vitesse gravée sur la bague de l'obturateur.
struct ShutterSpeed: Identifiable, Hashable {
    var id: String { label }
    let label: String
    let seconds: Double
}

/// Qualité de la correspondance entre la vitesse idéale et la vitesse gravée.
enum PairQuality {
    case exact       // moins de 1/3 de diaph d'écart
    case close       // moins de 2/3
    case loose       // au-delà
    case bulb        // il faut la pose B
    case tooBright   // même à 1/500 la photo est surexposée
}

struct ExposurePair: Identifiable {
    var id: Double { aperture }
    let aperture: Double
    let shutter: ShutterSpeed?
    /// Écart en diaphragmes. Positif = la vitesse gravée surexpose.
    let deltaStops: Double
    /// Temps exact que demande la mesure, en secondes.
    let idealSeconds: Double
    let quality: PairQuality
    let recommended: Bool
}

enum Meter {
    /// Échelle gravée de l'objectif 80 mm f/3.5 de référence.
    static let apertures: [Double] = [3.5, 4, 5.6, 8, 11, 16, 22, 32]

    /// Obturateur Copal SV : 1 s à 1/500 s, plus la pose B.
    /// La liste va de la plus lente à la plus rapide.
    static let shutterSpeeds: [ShutterSpeed] = [
        ShutterSpeed(label: "1s",    seconds: 1),
        ShutterSpeed(label: "1/2",   seconds: 1.0 / 2),
        ShutterSpeed(label: "1/4",   seconds: 1.0 / 4),
        ShutterSpeed(label: "1/8",   seconds: 1.0 / 8),
        ShutterSpeed(label: "1/15",  seconds: 1.0 / 15),
        ShutterSpeed(label: "1/30",  seconds: 1.0 / 30),
        ShutterSpeed(label: "1/60",  seconds: 1.0 / 60),
        ShutterSpeed(label: "1/125", seconds: 1.0 / 125),
        ShutterSpeed(label: "1/250", seconds: 1.0 / 250),
        ShutterSpeed(label: "1/500", seconds: 1.0 / 500),
    ]

    static let fastest = shutterSpeeds.last!   // 1/500
    static let slowest = shutterSpeeds.first!  // 1s

    /// Sensibilités de film courantes en 120.
    static let filmSpeeds: [Int] = [25, 50, 64, 100, 125, 160, 200, 400, 800, 1600, 3200]

    /// EV à la sensibilité du film, à partir de l'EV mesuré à 100 ISO.
    /// Une correction de +1 expose le film deux fois plus : l'EV baisse de 1.
    static func ev(atFilmSpeed iso: Int, ev100: Double, correction: Int = 0) -> Double {
        ev100 + log2(Double(iso) / 100.0) - Double(correction)
    }

    /// Un couple diaph/vitesse par diaphragme gravé, pour un EV donné.
    static func pairs(evAtFilmSpeed ev: Double) -> [ExposurePair] {
        var rows: [ExposurePair] = apertures.map { n in
            let ideal = (n * n) / pow(2, ev)

            // Plus lent que 1 s : seule la pose B reste.
            if ideal > slowest.seconds {
                return ExposurePair(aperture: n, shutter: nil, deltaStops: 0,
                                    idealSeconds: ideal, quality: .bulb, recommended: false)
            }

            let nearest = shutterSpeeds.min {
                abs(log2($0.seconds / ideal)) < abs(log2($1.seconds / ideal))
            }!
            let delta = log2(nearest.seconds / ideal)

            let quality: PairQuality
            if ideal < fastest.seconds && delta > 1.0 / 3.0 {
                quality = .tooBright
            } else if abs(delta) <= 1.0 / 3.0 {
                quality = .exact
            } else if abs(delta) <= 2.0 / 3.0 {
                quality = .close
            } else {
                quality = .loose
            }

            return ExposurePair(aperture: n, shutter: nearest, deltaStops: delta,
                                idealSeconds: ideal, quality: quality, recommended: false)
        }

        if let best = bestIndex(in: rows) {
            rows[best] = ExposurePair(aperture: rows[best].aperture, shutter: rows[best].shutter,
                                      deltaStops: rows[best].deltaStops, idealSeconds: rows[best].idealSeconds,
                                      quality: rows[best].quality, recommended: true)
        }
        return rows
    }

    /// Note d'un couple : plus elle est basse, meilleur il est. `nil` si le
    /// couple est inutilisable.
    ///
    /// Un écart sous le tiers de diaphragme ne se voit pas sur du négatif : il ne
    /// coûte rien. Au-delà, il pèse. Ensuite vient la tenue à main levée, puis la
    /// préférence pour le milieu de l'échelle, là où le Yashinon est le meilleur.
    private static func score(_ row: ExposurePair) -> Double? {
        guard let shutter = row.shutter, row.quality != .tooBright else { return nil }
        var score = max(0, abs(row.deltaStops) - 1.0 / 3.0) * 3.0
        // 1/60 est la limite raisonnable à main levée avec un 80 mm au niveau
        // de la taille. En dessous, le flou de bougé devient probable.
        if shutter.seconds > 1.0 / 60.0 {
            score += 2.0 + log2(shutter.seconds * 60.0)
        }
        score += abs(log2(row.aperture / 8.0)) * 0.6
        return score
    }

    private static func bestIndex(in rows: [ExposurePair]) -> Int? {
        var bestScore = Double.greatestFiniteMagnitude
        var best: Int?
        for (i, row) in rows.enumerated() {
            guard let s = score(row) else { continue }
            if s < bestScore { bestScore = s; best = i }
        }
        return best
    }

    /// Les meilleurs couples, au plus `count`, rendus dans l'ordre des
    /// diaphragmes gravés : on lit ainsi l'échange profondeur de champ contre
    /// vitesse comme sur la bague du boîtier.
    ///
    /// Quand la lumière manque et qu'aucune vitesse gravée ne convient, on rend
    /// les poses B les plus courtes plutôt que rien.
    static func bestPairs(evAtFilmSpeed ev: Double, count: Int = 3) -> [ExposurePair] {
        let all = pairs(evAtFilmSpeed: ev)

        let usable = all.compactMap { row -> (row: ExposurePair, score: Double)? in
            guard let s = score(row) else { return nil }
            return (row, s)
        }

        if usable.isEmpty {
            let bulbs = all.filter { $0.quality == .bulb }
            return Array(bulbs.sorted { $0.idealSeconds < $1.idealSeconds }.prefix(count))
                .sorted { $0.aperture < $1.aperture }
        }

        return usable.sorted { $0.score < $1.score }
            .prefix(count)
            .map(\.row)
            .sorted { $0.aperture < $1.aperture }
    }

    /// Les meilleurs couples, en gardant une place au diaphragme choisi, même
    /// surexposé : un choix ne disparaît jamais sans le dire.
    static func bestPairs(evAtFilmSpeed ev: Double, keeping chosen: Double?, count: Int = 3) -> [ExposurePair] {
        let best = bestPairs(evAtFilmSpeed: ev, count: count)
        guard let row = pairs(evAtFilmSpeed: ev).first(where: { $0.aperture == chosen }),
              !best.contains(where: { $0.aperture == row.aperture }) else { return best }
        return (bestPairs(evAtFilmSpeed: ev, count: count - 1) + [row])
            .sorted { $0.aperture < $1.aperture }
    }

    /// Le diaphragme gravé le plus proche qui a une vitesse gravée, quand celui
    /// choisi n'en a pas. `nil` si le choix convient ou si rien ne convient.
    static func fallback(for chosen: Double, in rows: [ExposurePair]) -> ExposurePair? {
        func usable(_ row: ExposurePair) -> Bool { row.quality != .tooBright && row.quality != .bulb }
        guard let row = rows.first(where: { $0.aperture == chosen }), !usable(row) else { return nil }
        return rows.filter(usable).min {
            abs(log2($0.aperture / chosen)) < abs(log2($1.aperture / chosen))
        }
    }

    /// Écart arrondi au tiers de diaphragme, pour l'affichage.
    static func formatStops(_ stops: Double) -> String {
        let thirds = (stops * 3).rounded()
        if thirds == 0 { return "juste" }
        let whole = Int(abs(thirds)) / 3
        let rest = Int(abs(thirds)) % 3
        let sign = thirds > 0 ? "+" : "−"
        var text = ""
        if whole > 0 { text += "\(whole)" }
        if rest > 0 { text += whole > 0 ? " \(rest)/3" : "\(rest)/3" }
        return "\(sign)\(text) IL"
    }

    /// Durée de pose B, en texte lisible.
    static func formatSeconds(_ s: Double) -> String {
        if s < 59.95 { return String(format: "%.1f s", s).replacingOccurrences(of: ".", with: ",") }
        let total = Int(s.rounded())
        return "\(total / 60) min \(total % 60) s"
    }
}
}
