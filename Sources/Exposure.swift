import Foundation

/// Qualité de la correspondance entre la vitesse idéale et la vitesse gravée.
enum PairQuality {
    case exact       // moins de 1/3 de diaph d'écart
    case close       // moins de 2/3
    case loose       // au-delà
    case bulb        // il faut la pose B
    case tooBright   // même au réglage extrême proposé, c'est surexposé
    case tooDark     // même à la plus grande ouverture, c'est sous-exposé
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
    var recommended = false
    let motion: MotionEffect
    /// Diaphragme qui donnerait le même flou de fond avec un 80 mm.
    let depthAperture: Double

    /// Temps à poser, avant la correction du film.
    var seconds: Double { shutter?.seconds ?? idealSeconds }

    /// Temps à poser sur le film chargé, pour une pose longue.
    var filmSeconds: Double?
    /// Film diapo : il ne pardonne pas les petits écarts.
    var onSlide = false

    var isMisexposed: Bool { quality == .tooBright || quality == .tooDark }

    /// Il faut la pose B : pas de vitesse gravée, ou un film qui demande au
    /// moins 1/3 de diaphragme de plus.
    var needsBulb: Bool { quality == .bulb || (filmSeconds ?? seconds) > seconds * 1.27 }
    var bulbSeconds: Double { filmSeconds ?? seconds }
}

/// Le réglage que l'on impose ; l'autre suit la lumière.
enum FixedSetting: Equatable {
    case aperture(Double)
    case shutter(ShutterSpeed)

    func matches(_ pair: ExposurePair) -> Bool {
        switch self {
        case .aperture(let value): pair.aperture == value
        case .shutter(let speed):  pair.shutter == speed
        }
    }
}

extension Setup {
    /// Un couple par diaphragme gravé, pour un EV à la sensibilité du film.
    func pairs(ev: Double) -> [ExposurePair] {
        var rows = apertures.map { pair(aperture: $0, ev: ev) }
        if let best = ranked(rows).first, let i = rows.firstIndex(where: { $0.aperture == best.aperture }) {
            rows[i].recommended = true
        }
        return rows
    }

    /// Les couples utilisables, du meilleur au moins bon : d'abord ceux que
    /// presque tous les appareils permettent.
    private func ranked(_ rows: [ExposurePair]) -> [ExposurePair] {
        rows.compactMap { row in score(row).map { (row: row, rare: isCommon(row) ? 0 : 1, score: $0) } }
            .sorted { ($0.rare, $0.score) < ($1.rare, $1.score) }
            .map(\.row)
    }

    private func pair(aperture n: Double, ev: Double) -> ExposurePair {
        let ideal = (n * n) / pow(2, ev)
        func make(_ shutter: ShutterSpeed?, _ delta: Double, _ quality: PairQuality) -> ExposurePair {
            ExposurePair(aperture: n, shutter: shutter, deltaStops: delta, idealSeconds: ideal, quality: quality,
                         motion: MotionEffect(shutter: shutter?.seconds, handheldLimit: handheldLimit),
                         depthAperture: n * 80 / focal)
        }
        guard let slowest = speeds.first, let fastest = speeds.last,
              ideal <= slowest.seconds else { return make(nil, 0, .bulb) }

        let nearest = speeds.min {
            abs(log2($0.seconds / ideal)) < abs(log2($1.seconds / ideal))
        }!
        let delta = log2(nearest.seconds / ideal)
        if ideal < fastest.seconds && delta > 1.0 / 3.0 { return make(nearest, delta, .tooBright) }
        if abs(delta) <= 1.0 / 3.0 { return make(nearest, delta, .exact) }
        return make(nearest, delta, abs(delta) <= 2.0 / 3.0 ? .close : .loose)
    }

    /// Note d'un couple : plus elle est basse, meilleur il est. `nil` si le
    /// couple est inutilisable.
    ///
    /// Un écart sous le tiers de diaphragme ne se voit pas sur du négatif : il ne
    /// coûte rien. Au-delà, il pèse. Ensuite vient la tenue à main levée, puis la
    /// préférence pour f/8, où la plupart des objectifs sont à leur meilleur.
    private func score(_ row: ExposurePair) -> Double? {
        guard let shutter = row.shutter, row.quality != .tooBright, row.quality != .tooDark else { return nil }
        var score = max(0, abs(row.deltaStops) - 1.0 / 3.0) * 3.0
        let limit = handheldLimit
        if shutter.seconds > limit { score += 2.0 + log2(shutter.seconds / limit) }
        return score + abs(log2(row.aperture / 8.0)) * 0.6
    }

    /// Les meilleurs couples, dans l'ordre des diaphragmes gravés : on lit ainsi
    /// l'échange profondeur de champ contre vitesse comme sur la bague.
    ///
    /// Quand aucune vitesse gravée ne convient faute de lumière, on rend les
    /// poses B les plus courtes plutôt que rien.
    func bestPairs(ev: Double, count: Int = 3) -> [ExposurePair] {
        let all = pairs(ev: ev)
        let usable = ranked(all)
        let best = usable.isEmpty
            ? all.filter { $0.quality == .bulb }.sorted { $0.idealSeconds < $1.idealSeconds }
            : usable
        return best.prefix(count).sorted { $0.aperture < $1.aperture }
    }

    /// Les meilleurs couples, en gardant une place au diaphragme choisi, même
    /// surexposé : un choix ne disparaît jamais sans le dire.
    func bestPairs(ev: Double, keeping chosen: Double?, count: Int = 3) -> [ExposurePair] {
        let best = bestPairs(ev: ev, count: count)
        guard let row = pairs(ev: ev).first(where: { $0.aperture == chosen }),
              !best.contains(where: { $0.aperture == row.aperture }) else { return best }
        return (bestPairs(ev: ev, count: count - 1) + [row]).sorted { $0.aperture < $1.aperture }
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

    /// Un couple par vitesse gravée : le diaphragme gravé le plus proche.
    /// La vitesse conseillée est celle du mode Conseil.
    func shutterPairs(ev: Double) -> [ExposurePair] {
        let advised = pairs(ev: ev).first { $0.recommended }?.shutter
        return speeds.map { speed in
            let ideal = (speed.seconds * pow(2, ev)).squareRoot()
            let n = apertures.min { abs(log2($0 / ideal)) < abs(log2($1 / ideal)) } ?? ideal
            let delta = 2 * log2(ideal / n)
            let quality: PairQuality
            if n == apertures.first, delta < -1.0 / 3.0 {
                quality = .tooDark
            } else if n == apertures.last, delta > 1.0 / 3.0 {
                quality = .tooBright
            } else {
                quality = abs(delta) <= 1.0 / 3.0 ? .exact : abs(delta) <= 2.0 / 3.0 ? .close : .loose
            }
            return ExposurePair(aperture: n, shutter: speed, deltaStops: delta, idealSeconds: n * n / pow(2, ev),
                                quality: quality,
                                recommended: speed == advised && quality != .tooDark && quality != .tooBright,
                                motion: MotionEffect(shutter: speed.seconds, handheldLimit: handheldLimit),
                                depthAperture: n * 80 / focal)
        }
    }

    /// La vitesse gravée la plus proche qui convient à la lumière, quand celle
    /// choisie ne convient pas.
    static func fallback(for chosen: ShutterSpeed, in rows: [ExposurePair]) -> ExposurePair? {
        func usable(_ row: ExposurePair) -> Bool { row.quality != .tooBright && row.quality != .tooDark }
        guard let row = rows.first(where: { $0.shutter == chosen }), !usable(row) else { return nil }
        func distance(_ row: ExposurePair) -> Double { abs(log2((row.shutter?.seconds ?? 1) / chosen.seconds)) }
        return rows.filter(usable).min { distance($0) < distance($1) }
    }

    /// Les couples à garder sous les yeux une fois la mesure figée.
    func heldPairs(ev: Double, fixed: FixedSetting?) -> [ExposurePair] {
        switch fixed {
        case nil:
            return bestPairs(ev: ev)
        case .aperture(let value):
            return bestPairs(ev: ev, keeping: value)
        case .shutter(let speed):
            // La vitesse choisie et ses voisines, comme sur la bague.
            let rows = shutterPairs(ev: ev)
            guard let i = rows.firstIndex(where: { $0.shutter == speed }) else { return bestPairs(ev: ev) }
            let start = max(0, min(i - 1, rows.count - 3))
            return Array(rows[start..<min(start + 3, rows.count)])
        }
    }

    /// Pourquoi cette vitesse ne convient pas à la lumière. `nil` si elle convient.
    func shutterProblem(with row: ExposurePair) -> String? {
        let speed = row.shutter?.label ?? "", stop = Format.aperture(row.aperture)
        switch row.quality {
        case .tooDark:   return String(localized: "Trop sombre à \(speed) : \(stop) ne suffit pas")
        case .tooBright: return String(localized: "Trop de lumière à \(speed) : \(stop) ne suffit pas")
        default:         return nil
        }
    }

    /// Pourquoi ce diaphragme ne convient pas à la lumière. `nil` s'il convient.
    func problem(with row: ExposurePair) -> String? {
        let stop = Format.aperture(row.aperture)
        switch row.quality {
        case .tooBright:
            return String(localized: "Trop de lumière à \(stop) : \(speeds.last?.label ?? "") ne suffit pas")
        case .bulb:
            // La seconde près suffit pour une raison.
            let time = row.bulbSeconds
            let text = (2..<59.5).contains(time) ? Format.seconds(text: "\(Int(time.rounded()))") : Format.seconds(time)
            return String(localized: "Trop sombre à \(stop) : il faudrait \(text) en pose B")
        default:
            return nil
        }
    }
}
