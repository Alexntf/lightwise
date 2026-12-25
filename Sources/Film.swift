import Foundation

/// Sensibilités et exposition.
enum Film {
    static let speeds: [Int] = [25, 50, 64, 80, 100, 125, 160, 200, 250, 320, 400, 500, 640, 800, 1600, 3200]

    /// EV à la sensibilité du film, à partir de l'EV mesuré à 100 ISO.
    /// Une correction de +1 expose le film deux fois plus : l'EV baisse de 1.
    static func ev(iso: Int, ev100: Double, correction: Int = 0) -> Double {
        ev100 + log2(Double(iso) / 100.0) - Double(correction)
    }
}

/// Un film perd de la sensibilité dans les longues poses (effet
/// Schwarzschild) : il faut poser plus longtemps que la mesure ne le dit.
struct Reciprocity: Hashable {
    /// Temps mesuré, temps à poser, en secondes. Entre deux points, on suit
    /// une droite en échelle logarithmique ; au-delà, la dernière pente.
    let points: [[Double]]
    /// Aucun chiffre du fabricant : l'app affiche « estimé ».
    let estimated: Bool

    static func table(_ points: [[Double]], estimated: Bool = false) -> Reciprocity {
        .init(points: points, estimated: estimated)
    }

    /// Formule d'Ilford : temps à poser = temps mesuré puissance p.
    static func power(_ p: Double, estimated: Bool = false) -> Reciprocity {
        .init(points: [[1, 1], [10, pow(10, p)]], estimated: estimated)
    }

    func corrected(_ seconds: Double) -> Double {
        guard seconds >= 1 else { return seconds }
        let upper = points.firstIndex { $0[0] > seconds } ?? points.count - 1
        let a = points[max(upper, 1) - 1], b = points[max(upper, 1)]
        let slope = log(b[1] / a[1]) / log(b[0] / a[0])
        return a[1] * pow(seconds / a[0], slope)
    }
}

extension [ExposurePair] {
    /// Ajoute ce que demande le film : temps des poses longues, tolérance aux écarts.
    func corrected(for film: FilmStock?) -> [ExposurePair] {
        guard let film else { return self }
        return map { pair in
            var copy = pair
            copy.onSlide = film.isSlide
            guard pair.seconds >= 1, !pair.isMisexposed else { return copy }
            copy.filmSeconds = film.reciprocity.corrected(pair.seconds)
            return copy
        }
    }
}

struct FilmStock: Identifiable, Hashable {
    /// Enregistré : ne jamais le changer.
    let id: String
    let brand: String
    let name: String
    /// Pour le bouton, 92 points de large.
    let shortName: String
    let iso: Int
    let reciprocity: Reciprocity
    var isSlide: Bool { id == "kodak-e100" }

    /// Sources, lues le 2026-12-25 :
    /// - Kodak noir et blanc : fiches F-4017, F-4016, F-4043, et E-31 pour le P3200 ;
    /// - Kodak couleur : aucune correction jusqu'à 1 s, « faites des essais » au-delà ;
    /// - Ilford et Kentmere : formule et exposants de HARMAN (« Film reciprocity failure
    ///   compensation », août 2017), et fiches de l'Ortho Plus et du Kentmere 200 (mars 2025) ;
    /// - CineStill : rien de publié. La Vision3 500T, dont vient la 800T, demande
    ///   +1 diaph vers 10 s, soit un exposant de 1,3.
    static let all: [FilmStock] = [
        kodak("portra-160", "Portra 160 / Ektacolor Pro 160", "Portra 160", 160),
        kodak("portra-400", "Portra 400 / Ektacolor Pro 400", "Portra 400", 400),
        kodak("portra-800", "Portra 800 / Ektacolor Pro 800", "Portra 800", 800),
        kodak("ektar-100", "Ektar 100", "Ektar", 100),
        kodak("gold-200", "Gold 200", "Gold", 200),
        kodak("ultramax-400", "UltraMax 400", "UltraMax", 400),
        kodak("colorplus-200", "ColorPlus 200", "ColorPlus", 200),
        kodak("proimage-100", "ProImage 100", "ProImage", 100),
        kodak("kodacolor-100", "Kodacolor 100", "Kodacolor", 100),
        kodak("kodacolor-200", "Kodacolor 200", "Kodacolor", 200),
        kodak("e100", "Ektachrome E100", "E100", 100,
              .table([[1, 1], [10, 10], [100, 150]], estimated: true)),
        kodak("tri-x-400", "Tri-X 400", "Tri-X", 400, .table([[1, 2], [10, 50], [100, 1200]])),
        kodak("t-max-100", "T-Max 100 / Ektapan 100", "T-Max 100", 100,
              .table([[1, 1.26], [10, 15], [100, 200]])),
        kodak("t-max-400", "T-Max 400 / Ektapan 400", "T-Max 400", 400,
              .table([[1, 1], [10, 12.6], [100, 300]])),
        kodak("t-max-p3200", "T-Max P3200 / Ektapan P3200", "P3200", 3200,
              .table([[1, 1], [10, 15], [100, 400]])),

        cinestill("50d", "50D", 50), cinestill("400d", "400D", 400),
        cinestill("800t", "800T", 800), cinestill("bwxx", "BwXX", 250),

        ilford("pan-f", "Pan F Plus 50", "Pan F", 50, 1.33),
        ilford("fp4", "FP4 Plus 125", "FP4", 125, 1.26),
        ilford("hp5", "HP5 Plus 400", "HP5", 400, 1.31),
        ilford("delta-100", "Delta 100", "Delta 100", 100, 1.26),
        ilford("delta-400", "Delta 400", "Delta 400", 400, 1.41),
        ilford("delta-3200", "Delta 3200", "Delta 3200", 3200, 1.33),
        ilford("xp2", "XP2 Super 400", "XP2", 400, 1.31),
        ilford("sfx", "SFX 200", "SFX", 200, 1.43),
        ilford("ortho", "Ortho Plus 80", "Ortho", 80, 1.25),
        ilford("kentmere-100", "Kentmere Pan 100", "Kentmere", 100, 1.26),
        ilford("kentmere-200", "Kentmere Pan 200", "Kentmere", 200, 1.26),
        ilford("kentmere-400", "Kentmere Pan 400", "Kentmere", 400, 1.3),
    ]

    static let brands = ["Kodak", "CineStill", "Ilford"]

    private static func kodak(_ id: String, _ name: String, _ short: String, _ iso: Int,
                              _ reciprocity: Reciprocity = .power(1.3, estimated: true)) -> FilmStock {
        .init(id: "kodak-" + id, brand: "Kodak", name: name, shortName: short, iso: iso, reciprocity: reciprocity)
    }

    private static func cinestill(_ id: String, _ name: String, _ iso: Int) -> FilmStock {
        .init(id: "cinestill-" + id, brand: "CineStill", name: name, shortName: name, iso: iso,
              reciprocity: .power(1.3, estimated: true))
    }

    private static func ilford(_ id: String, _ name: String, _ short: String, _ iso: Int, _ p: Double) -> FilmStock {
        .init(id: "ilford-" + id, brand: "Ilford", name: name, shortName: short, iso: iso,
              reciprocity: .power(p))
    }
}

/// Le film chargé, sa sensibilité et le cadre, gardés d'un lancement à l'autre.
@MainActor
final class FilmStore: ObservableObject {
    @Published private(set) var stock: FilmStock? { didSet { defaults.set(stock?.id, forKey: "film") } }
    /// Peut différer de celle du film : on peut pousser un 400 à 800.
    @Published var iso: Int { didSet { defaults.set(iso, forKey: "iso") } }
    @Published var format: PhotoFormat { didSet { defaults.set(format.rawValue, forKey: "photoFormat") } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let id = defaults.string(forKey: "film")
        stock = FilmStock.all.first { $0.id == id }
        iso = defaults.object(forKey: "iso") as? Int ?? Self.formerISO(defaults)
            ?? defaults.object(forKey: "filmSpeed") as? Int ?? 400
        format = defaults.string(forKey: "photoFormat").flatMap(PhotoFormat.init) ?? .none
    }

    func load(_ stock: FilmStock?) {
        self.stock = stock
        if let stock { iso = stock.iso }
    }

    /// ISO de l'appareil en service, du temps où chacun avait le sien.
    private static func formerISO(_ defaults: UserDefaults) -> Int? {
        struct Former: Decodable { let bodyID: String; let isoByBody: [String: Int] }
        guard let data = defaults.data(forKey: "gear"),
              let former = try? JSONDecoder().decode(Former.self, from: data) else { return nil }
        return former.isoByBody[former.bodyID]
    }
}
