import Foundation

/// Vitesse d'obturation, avec l'étiquette gravée sur un appareil.
struct ShutterSpeed: Identifiable, Hashable, Codable {
    var id: String { label }
    /// Enregistrée avec une mesure figée : elle ne se traduit pas.
    let label: String
    let seconds: Double

    /// Vitesse rapide : `fraction(125)` = 1/125.
    static func fraction(_ n: Int) -> ShutterSpeed { .init(label: "1/\(n)", seconds: 1.0 / Double(n)) }
    static func whole(_ s: Int) -> ShutterSpeed { .init(label: "\(s)s", seconds: Double(s)) }

    /// Série actuelle, et série d'avant les années 60.
    static let modern = [30, 15, 8, 4, 2, 1].map(whole)
        + [2, 4, 8, 15, 30, 60, 125, 250, 500, 1000, 2000, 4000, 8000].map(fraction)
    static let vintage = [whole(1)] + [2, 5, 10, 25, 50, 100, 250, 500, 1000].map(fraction)

    /// Les vitesses gravées entre deux bornes. La plus rapide peut sortir de la
    /// série, comme 1/400.
    static func range(_ slowest: ShutterSpeed, _ fastest: ShutterSpeed, vintage old: Bool = false) -> [ShutterSpeed] {
        (old ? vintage : modern).filter {
            $0.seconds <= slowest.seconds * 1.001 && log2($0.seconds / fastest.seconds) >= 0.6
        } + [fastest]
    }
}

/// Forme de la photo, dessinée sur l'aperçu. Elle donne aussi l'objectif
/// standard du format, pour les repères de flou et de bougé.
enum PhotoFormat: String, CaseIterable {
    case none, landscape35, portrait35, square120

    /// Largeur / hauteur. `nil` : pas de cadre.
    var ratio: Double? {
        switch self {
        case .none:        nil
        case .landscape35: 36.0 / 24
        case .portrait35:  24.0 / 36
        case .square120:   1
        }
    }

    var focal: Double { self == .square120 ? 80 : 50 }

    var next: PhotoFormat {
        let all = Self.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }
}

/// Les réglages proposés.
struct Setup: Hashable {
    /// Du plus ouvert au plus fermé.
    let apertures: [Double]
    /// De la plus lente à la plus rapide.
    let speeds: [ShutterSpeed]
    /// Focale de référence, en mm.
    let focal: Double
    /// Les réglages que presque tous les appareils ont. Le mode Conseil les
    /// propose d'abord. `nil` : tous.
    var commonApertures: ClosedRange<Double>?
    var fastestCommon: Double?

    /// Pour tout le monde : f/1,4 à f/32, 30 s à 1/8000.
    static func universal(_ format: PhotoFormat) -> Setup {
        Setup(apertures: [1.4, 2, 2.8, 4, 5.6, 8, 11, 16, 22, 32],
              speeds: ShutterSpeed.modern,
              focal: format.focal, commonApertures: 2.8...22, fastestCommon: 1.0 / 500)
    }

    /// Vitesse la plus lente tenable à la main. 1/60 avec l'objectif standard,
    /// 50 mm en 35 mm ou 80 mm en 6×6 : les deux cadrent presque pareil.
    var handheldLimit = 1.0 / 60

    func isCommon(_ row: ExposurePair) -> Bool {
        (commonApertures?.contains(row.aperture) ?? true) && (row.shutter?.seconds ?? 1) >= (fastestCommon ?? 0)
    }
}
