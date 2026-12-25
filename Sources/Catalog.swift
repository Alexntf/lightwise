import Foundation

/// Appareils de film. Sources, lues le 2026-12-25 :
/// - Mat-124G : appareil du propriétaire, calcul validé sur pellicule ;
/// - OM-2 : manuel ; Canonet : musée Canon ;
/// - Leica M3, M4, M7, Zeiss Ikon : Camera-wiki ;
/// - les autres : article Wikipédia (en) du modèle.
/// `toCheck: true` : valeur connue mais non retrouvée dans une source.
/// Les vitesses sont celles du mode manuel, pas celles d'un automatisme.
enum Catalog {
    static let yashica = CameraBody(
        id: "yashica-mat-124g", name: "Yashica Mat-124G", shortName: "124G", format: .f66,
        speeds: ShutterSpeed.range(.whole(1), .fraction(500)),
        fixedLens: Lens(id: "yashinon-80", focal: 80, apertures: [3.5, 4, 5.6, 8, 11, 16, 22, 32]))
    static let om2 = slr("Olympus OM-2", "OM-2", "Olympus OM", .whole(1), 1000)

    static let bodies: [CameraBody] = [
        slr("Canon A-1", "A-1", "Canon FD", .whole(30), 1000),
        slr("Canon AE-1", "AE-1", "Canon FD", .whole(2), 1000),
        slr("Canon AE-1 Program", "AE-1 P", "Canon FD", .whole(2), 1000),
        slr("Canon F-1", "F-1", "Canon FD", .whole(1), 2000),
        slr("Canon FTb", "FTb", "Canon FD", .whole(1), 1000),
        CameraBody(id: "canonet-ql17-giii", name: "Canon Canonet QL17 G-III", shortName: "QL17", format: .full,
                   speeds: ShutterSpeed.range(.fraction(4), .fraction(500)),
                   fixedLens: Lens(id: "canonet-40", focal: 40, apertures: Lens.usualStops(from: 1.7, to: 16))),
        slr("Contax G2", "G2", "Contax G", .whole(4), 4000),
        slr("Mamiya C330", "C330", "Mamiya C", .whole(1), 500, .f66),
        slr("Mamiya RB67", "RB67", "Mamiya RB/RZ", .whole(1), 400, .f67),
        slr("Mamiya RZ67", "RZ67", "Mamiya RB/RZ", .whole(8), 400, .f67),
        slr("Minolta SR-T 101", "SR-T", "Minolta MD", .whole(1), 1000),
        slr("Minolta XD-7", "XD-7", "Minolta MD", .whole(1), 1000),
        slr("Nikkormat FT", "FT", "Nikon F", .whole(1), 1000),
        slr("Nikon F2", "F2", "Nikon F", .whole(1), 2000),
        slr("Nikon FE", "FE", "Nikon F", .whole(8), 1000),
        slr("Nikon FM", "FM", "Nikon F", .whole(1), 1000),
        slr("Nikon FM3A", "FM3A", "Nikon F", .whole(1), 4000),
        slr("Olympus OM-1", "OM-1", "Olympus OM", .whole(1), 1000),
        om2,
        slr("Olympus OM-3", "OM-3", "Olympus OM", .whole(1), 2000),
        slr("Olympus OM-4", "OM-4", "Olympus OM", .whole(1), 2000),
        slr("Pentax 645", "645", "Pentax 645", .whole(15), 1000, .f645),
        slr("Pentax K1000", "K1000", "Pentax K", .whole(1), 1000),
        slr("Pentax ME Super", "ME S.", "Pentax K", .whole(4), 2000),
        slr("Pentax MX", "MX", "Pentax K", .whole(1), 1000),
        yashica,
    ] + leica + voigtlander + rollei + otherM

    static let mounts = Array(Set(bodies.compactMap(\.mount))).sorted() + ["Autre"]

    /// Boîtier à objectif interchangeable.
    static func slr(_ name: String, _ short: String, _ mount: String, _ slowest: ShutterSpeed, _ fastest: Int,
                    _ format: FilmFormat = .full, vintage: Bool = false, toCheck: Bool? = nil) -> CameraBody {
        CameraBody(id: name.lowercased().replacingOccurrences(of: " ", with: "-"), name: name, shortName: short,
                   format: format, speeds: ShutterSpeed.range(slowest, .fraction(fastest), vintage: vintage),
                   mount: mount, toCheck: toCheck)
    }

    /// Boîtier dont l'objectif ne se change pas.
    static func fixed(_ name: String, _ short: String, _ focal: Double, _ widest: Double, _ smallest: Double,
                      _ slowest: ShutterSpeed, _ fastest: Int, _ format: FilmFormat, vintage: Bool = false,
                      toCheck: Bool? = nil) -> CameraBody {
        var body = slr(name, short, "", slowest, fastest, format, vintage: vintage, toCheck: toCheck)
        body.mount = nil
        body.fixedLens = Lens(id: body.id + "-lens", focal: focal,
                              apertures: Lens.usualStops(from: widest, to: smallest), toCheck: toCheck)
        return body
    }
}
