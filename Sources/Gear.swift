import Foundation

// Mode Pro : les appareils et leurs objectifs.

enum FilmFormat: String, Codable, CaseIterable {
    case half = "18×24", full = "24×36", f44 = "4×4", f645 = "4,5×6", f66 = "6×6", f67 = "6×7", f69 = "6×9"

    /// Image réelle en mm : petit côté, grand côté.
    var sides: (Double, Double) {
        switch self {
        case .half: (18, 24)
        case .full: (24, 36)
        case .f44:  (40, 40)
        case .f645: (42, 56)
        case .f66:  (56, 56)
        case .f67:  (56, 70)
        case .f69:  (56, 84)
        }
    }

    var diagonal: Double {
        let (w, h) = sides
        return (w * w + h * h).squareRoot()
    }
}

struct Lens: Identifiable, Hashable, Codable {
    var id: String
    var focal: Double
    /// Crans entiers gravés, du plus ouvert au plus fermé.
    var apertures: [Double]
    /// `nil` pour l'objectif d'un appareil qui n'en change pas.
    var mount: String?
    /// Marque et gamme, pour les objectifs du catalogue : « Leica », « Summicron-M ».
    var brand: String?
    var series: String?
    /// Ouverture minimale non trouvée dans une source : l'app le dit.
    var toCheck: Bool?

    var name: String {
        (series.map { $0 + " " } ?? "") + "\(Int(focal)) mm " + Format.aperture(apertures.first ?? 0)
    }

    /// « f/3,5 à f/32 »
    var apertureSummary: String {
        String(localized: "\(Format.aperture(apertures.first ?? 0)) à \(Format.aperture(apertures.last ?? 0))")
    }

    var stopList: String { apertures.map(Format.stop).joined(separator: " · ") }

    static let stops: [Double] = [1, 1.4, 2, 2.8, 4, 5.6, 8, 11, 16, 22, 32, 45, 64]

    /// Crans habituels d'une bague. Après une ouverture hors série, le premier
    /// cran trop proche n'est en général pas gravé : 1,8 puis 2,8.
    static func usualStops(from widest: Double, to smallest: Double) -> [Double] {
        [widest] + stops.filter { 2 * log2($0 / widest) >= 0.6 && $0 <= smallest }
    }
}

struct CameraBody: Identifiable, Hashable, Codable {
    var id: String
    var name: String
    /// Pour les petites places : bouton, écran verrouillé.
    var shortName: String
    var format: FilmFormat
    /// De la plus lente à la plus rapide. La pose B est toujours supposée.
    var speeds: [ShutterSpeed]
    var mount: String?
    var fixedLens: Lens?
    /// Vitesses non trouvées dans une source : l'app le dit.
    var toCheck: Bool?

    var brand: String { String(name.split(separator: " ").first ?? "") }

    var speedSummary: String {
        guard let slow = speeds.first, let fast = speeds.last else { return "" }
        return String(localized: "\(slow.label) à \(fast.label) + B")
    }
}

extension Setup {
    /// Les seuls réglages gravés sur cet appareil et cet objectif.
    init(body: CameraBody, lens: Lens) {
        // La vitesse gravée la plus proche de 1/focale, ramenée au 24×36.
        let equivalent = lens.focal * FilmFormat.full.diagonal / body.format.diagonal
        let limit = body.speeds.min {
            abs(log2($0.seconds * equivalent)) < abs(log2($1.seconds * equivalent))
        }?.seconds ?? 1.0 / 60
        self.init(apertures: lens.apertures, speeds: body.speeds, focal: lens.focal, handheldLimit: limit)
    }
}
