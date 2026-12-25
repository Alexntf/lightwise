import Foundation
// Un autre passage : la langue rendue, puis ce que l'app enregistre.
if let langue = UserDefaults.standard.string(forKey: "langue") {
    precondition(Bundle.main.preferredLocalizations.first == langue, "\(Bundle.main.preferredLocalizations) au lieu de \(langue)")
    let sep = ["en", "ja"].contains(langue) ? "." : ","
    precondition(Format.aperture(3.5) == "f/3\(sep)5" && Format.aperture(8) == "f/8" && Format.decimal(12.34) == "12\(sep)3")
    precondition(HeldReading.formatISO(3200).contains("3200"))
    let y = Setup(body: Catalog.yashica, lens: Catalog.yashica.fixedLens!)
    let sun = y.pairs(ev: Film.ev(iso: 400, ev100: 15))
    precondition((y.problem(with: sun[0]) == "Trop de lumière à f/3,5 : 1/500 ne suffit pas") == (langue == "fr"))
    print(langue, "|", y.problem(with: sun[0])!, "|", Format.seconds(80), "|", Catalog.yashica.fixedLens!.apertureSummary, "|", Catalog.yashica.speedSummary)
    exit(0)
}
if UserDefaults.standard.bool(forKey: "enregistre") {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
    print(String(decoding: try! encoder.encode(Catalog.bodies), as: UTF8.self))
    print(String(decoding: try! encoder.encode(Catalog.lenses), as: UTF8.self))
    print(Catalog.mounts)
    exit(0)
}
extension ExposurePair { var apertureLabelForTest: String { Format.aperture(aperture) } }
// Le Yashica doit rendre exactement ce que rendait la version validée.
let y = Setup(body: Catalog.yashica, lens: Catalog.yashica.fixedLens!)
typealias Old = Reference.Yashica
precondition(y.speeds.map(\.label) == Old.shutterSpeeds.map(\.label) && y.speeds.map(\.seconds) == Old.shutterSpeeds.map(\.seconds))
precondition(y.apertures == Old.apertures && y.handheldLimit == 1.0 / 60)
func same(_ a: [ExposurePair], _ b: [Reference.ExposurePair]) {
    precondition(a.count == b.count)
    for (p, q) in zip(a, b) {
        precondition(p.aperture == q.aperture && p.shutter?.label == q.shutter?.label && p.deltaStops == q.deltaStops
            && p.idealSeconds == q.idealSeconds && "\(p.quality)" == "\(q.quality)" && p.recommended == q.recommended && p.depthAperture == p.aperture)
        let s = p.shutter?.seconds ?? 9
        precondition(p.motion == (s < 1.0/200 ? .frozen : s < 1.0/45 ? .handheld : s < 1.0/11 ? .steady : .tripod))
    }
}
var n = 0
for i in -1000...2500 {
    let ev = Double(i) / 100
    same(y.pairs(ev: ev), Old.pairs(evAtFilmSpeed: ev))
    for c in [nil] + Old.apertures.map(Optional.some) {
        same(y.bestPairs(ev: ev, keeping: c), Old.bestPairs(evAtFilmSpeed: ev, keeping: c)); n += 1
        if let c { precondition(Setup.fallback(for: c, in: y.pairs(ev: ev))?.aperture == Old.fallback(for: c, in: Old.pairs(evAtFilmSpeed: ev))?.aperture) }
    }
}
print("Yashica identique :", n, "comparaisons")
// Chaque proposition de changement donne sa raison.
for i in -100...250 {
    let rows = y.pairs(ev: Double(i) / 10)
    for row in rows where Setup.fallback(for: row.aperture, in: rows) != nil { precondition(y.problem(with: row) != nil) }
}
let sun = y.pairs(ev: Film.ev(iso: 400, ev100: 15)), night = y.pairs(ev: Film.ev(iso: 400, ev100: 3))
precondition(y.problem(with: sun[0]) == "Trop de lumière à f/3,5 : 1/500 ne suffit pas" && Setup.fallback(for: 3.5, in: sun)?.aperture == 16)
precondition(y.problem(with: night[5]) == "Trop sombre à f/16 : il faudrait 8 s en pose B" && Setup.fallback(for: 16, in: night)?.aperture == 5.6)
precondition(y.problem(with: sun[5]) == nil)
print("Raisons : ok")
// Mode Vitesse : le diaphragme rendu est le plus proche, et l'écart est exact.
for s in [y, Setup(body: Catalog.om2, lens: Catalog.lenses[4]), Setup(body: Catalog.leica.last!, lens: Catalog.lenses[3]), .universal(.none), .universal(.square120)] {
    for i in -100...250 {
        let ev = Double(i) / 10, rows = s.shutterPairs(ev: ev)
        precondition(rows.compactMap(\.shutter) == s.speeds)
        for row in rows {
            let t = row.shutter!.seconds
            func gap(_ n: Double) -> Double { log2(t * pow(2, ev) / (n * n)) }
            precondition(abs(gap(row.aperture) - row.deltaStops) < 1e-9)
            precondition(s.apertures.allSatisfy { abs(gap($0)) >= abs(row.deltaStops) - 1e-9 })
            precondition((row.quality == .tooDark) == (gap(s.apertures[0]) < -1.0 / 3.0))
            precondition((row.quality == .tooBright) == (gap(s.apertures.last!) > 1.0 / 3.0))
            precondition((s.shutterProblem(with: row) != nil) == (row.quality == .tooDark || row.quality == .tooBright))
            // Un couple juste du mode Vitesse est aussi celui du mode Ouverture.
            if row.quality == .exact {
                let other = s.pairs(ev: ev).first { $0.aperture == row.aperture }!
                // Seule exception : à la vitesse la plus lente, moins d'un tiers
                // trop sombre, le mode Ouverture préfère déjà la pose B.
                precondition(other.shutter == row.shutter
                    || (other.quality == .bulb && row.shutter == s.speeds.first && row.deltaStops < 0),
                    "ev \(ev) \(row.apertureLabelForTest) \(row.shutter!.label) / \(other.shutter?.label ?? "B")")
            }
            let held = s.heldPairs(ev: ev, fixed: .shutter(row.shutter!))
            precondition(held.count == 3 && held.filter { FixedSetting.shutter(row.shutter!).matches($0) }.count == 1)
        }
        precondition(rows.filter(\.recommended).count <= 1)
    }
}
let dark = y.shutterPairs(ev: Film.ev(iso: 400, ev100: 5))
precondition(y.shutterProblem(with: dark.last!) == "Trop sombre à 1/500 : f/3,5 ne suffit pas")
print("Mode Vitesse : ok —", Setup.fallback(for: ShutterSpeed.fraction(500), in: dark).map { "\($0.shutter!.label) f/\($0.aperture)" } ?? "-")
// Le catalogue : séries propres, et aucun couple hors de l'échelle.
precondition(Set(Catalog.bodies.map(\.id)).count == Catalog.bodies.count)
let tele = Lens(id: "t", focal: 200, apertures: Lens.usualStops(from: 4, to: 32))
for b in Catalog.bodies {
    precondition(zip(b.speeds, b.speeds.dropFirst()).allSatisfy { $0.seconds > $1.seconds }, b.name)
    for lens in [b.fixedLens ?? Catalog.lenses[4], tele] {
        let s = Setup(body: b, lens: lens)
        for ev in stride(from: -8.0, through: 24, by: 0.25) {
            for p in s.pairs(ev: ev) { precondition(lens.apertures.contains(p.aperture) && (p.shutter == nil || b.speeds.contains(p.shutter!))) }
            precondition(s.pairs(ev: ev).filter(\.recommended).count <= 1 && s.bestPairs(ev: ev).count <= 3)
        }
    }
    precondition(b.mount == nil || b.mount == "" || Catalog.mounts.contains(b.mount!), b.name)
    print(b.toCheck == true ? "?" : " ", b.name, b.speeds.map(\.label).joined(separator: " "))
}
precondition(Set(Catalog.lenses.map(\.id)).count == Catalog.lenses.count)
for l in Catalog.lenses {
    precondition(Catalog.mounts.contains(l.mount!) && l.apertures == l.apertures.sorted() && l.apertures.count <= 10, l.name)
    print(l.toCheck == true ? "?" : " ", l.brand!, l.name, "|", l.stopList)
}
print(Catalog.bodies.count, "boîtiers,", Catalog.lenses.count, "objectifs")
// Pour tout le monde : f/1,4 à f/32, 30 s à 1/8000, et un conseil courant.
let u = Setup.universal(.none)
precondition(u.apertures.first == 1.4 && u.apertures.last == 32 && u.speeds.first!.seconds == 30 && u.speeds.last!.label == "1/8000")
let table = [8.0, 11, 14, 16].map { ev in u.bestPairs(ev: ev).map { ($0.recommended ? "*" : "") + "f/\($0.aperture) \($0.shutter?.label ?? "B")" }.joined(separator: "  ") }
print("Universel ev 8, 11, 14, 16 :", table.joined(separator: " | "))
for ev in stride(from: 3.0, through: 19, by: 0.1) {
    let best = u.pairs(ev: ev).first { $0.recommended }!
    // Dès que des réglages courants conviennent, le conseil en fait partie.
    if u.pairs(ev: ev).contains(where: { $0.shutter != nil && $0.quality != .tooBright && u.isCommon($0) }) { precondition(u.isCommon(best)) }
}
// Films : les points des fiches sont exacts, et poser plus demande toujours plus.
precondition(Set(FilmStock.all.map(\.id)).count == FilmStock.all.count && FilmStock.all.allSatisfy { FilmStock.brands.contains($0.brand) && Film.speeds.contains($0.iso) })
func film(_ id: String) -> FilmStock { FilmStock.all.first { $0.id == id }! }
func near(_ a: Double, _ b: Double) -> Bool { abs(a / b - 1) < 0.01 }
for (id, t, want) in [("kodak-tri-x-400", 1.0, 2.0), ("kodak-tri-x-400", 10, 50), ("kodak-tri-x-400", 100, 1200), ("kodak-t-max-100", 10, 15),
                      ("kodak-t-max-400", 10, 12.6), ("kodak-t-max-400", 100, 300), ("kodak-t-max-p3200", 100, 400),
                      ("ilford-hp5", 10, 20.4), ("ilford-hp5", 30, 86.1), ("ilford-fp4", 20, 43.6), ("ilford-delta-400", 5, 9.67), ("cinestill-800t", 10, 19.95), ("ilford-kentmere-200", 10, 18.2), ("ilford-sfx", 10, 26.9), ("ilford-ortho", 10, 17.8)] {
    precondition(near(film(id).reciprocity.corrected(t), want), "\(id) \(t) : \(film(id).reciprocity.corrected(t))")
}
for f in FilmStock.all {
    precondition(f.brand != "Ilford" || !f.reciprocity.estimated, f.name)
    precondition(f.reciprocity.corrected(0.5) == 0.5)
    var last = 0.0
    for t in stride(from: 1.0, through: 600, by: 0.5) {
        let c = f.reciprocity.corrected(t)
        precondition(c >= t * 0.999 && c > last, "\(f.name) \(t)"); last = c
    }
}
let nightRow = u.pairs(ev: -2)[4], onHP5 = [nightRow].corrected(for: film("ilford-hp5"))[0]
precondition(nightRow.aperture == 5.6 && onHP5.needsBulb && onHP5.bulbSeconds > nightRow.seconds * 2 && onHP5.idealSeconds == nightRow.idealSeconds)
precondition(![u.pairs(ev: 8)[4]].corrected(for: film("ilford-hp5"))[0].needsBulb)
print("Films : ok,", FilmStock.all.count)
// Écart : caché à 1/3 sur négatif, dit à partir de 1/2 ; toujours dit sur diapo.
func gap(_ d: Double, _ f: FilmStock?) -> String? {
    let ideal = 1.0 / 125 / pow(2, d), row = Setup(apertures: [8], speeds: [.fraction(15), .fraction(125), .fraction(1000)], focal: 50).pairs(ev: log2(64 / ideal))[0]
    precondition(row.shutter?.label == "1/125" && abs(row.deltaStops - d) < 1e-6)
    return [row].corrected(for: f)[0].gapLabel
}
precondition(gap(-0.33, nil) == nil && gap(0.33, film("ilford-hp5")) == nil && gap(0.4, nil) == nil && gap(0.05, film("kodak-e100")) == nil)
precondition(gap(-0.66, nil) == "photo un peu plus sombre (−2/3)" && gap(-0.33, film("kodak-e100")) == "photo un peu plus sombre (−1/3)")
precondition(gap(0.33, film("kodak-e100")) == "photo un peu plus claire (+1/3)")
print("Écarts : ok")
// Cadres : 3:2 couché, 2:3 debout, carré, puis rien.
precondition(PhotoFormat.none.next == .landscape35 && PhotoFormat.square120.next == .none && PhotoFormat.landscape35.ratio == 1.5)
// Mémoire : l'ISO et les appareils d'avant restent, le mode Pro part éteint.
MainActor.assumeIsolated {
    let name = "posemetre-test", d = UserDefaults(suiteName: name)!; d.removePersistentDomain(forName: name); d.set(200, forKey: "filmSpeed")
    precondition(FilmStore(defaults: d).iso == 200)
    let olds = ["bodies": try! JSONSerialization.jsonObject(with: JSONEncoder().encode([Catalog.yashica, Catalog.om2])),
                "lenses": try! JSONSerialization.jsonObject(with: JSONEncoder().encode([Catalog.lenses[4]])),
                "bodyID": Catalog.om2.id, "lensByBody": [Catalog.om2.id: Catalog.lenses[4].id],
                "isoByBody": [Catalog.om2.id: 800, Catalog.yashica.id: 100]] as [String: Any]
    d.set(try! JSONSerialization.data(withJSONObject: olds), forKey: "gear")
    let f = FilmStore(defaults: d), g = GearStore(defaults: d)
    precondition(f.iso == 800 && f.stock == nil && f.format == .none)
    precondition(!g.isOn && g.setup == nil && g.bodies.count == 2 && g.name == "OM-2 · 50")
    g.isOn = true
    precondition(g.setup == Setup(body: Catalog.om2, lens: Catalog.lenses[4]))
    f.load(film("cinestill-800t")); f.load(film("ilford-hp5")); f.iso = 1600; f.format = .square120
    let f2 = FilmStore(defaults: d), g2 = GearStore(defaults: d)
    precondition(f2.iso == 1600 && f2.stock?.id == "ilford-hp5" && f2.format == .square120 && g2.isOn)
    f2.load(nil); precondition(f2.iso == 1600 && FilmStore(defaults: d).stock == nil)
    var ring = Catalog.lenses[4]; ring.id = "x"; ring.apertures = [1.8, 4, 16]
    g2.correct(Catalog.om2, Catalog.lenses[4], with: ring)
    precondition(GearStore(defaults: d).setup!.apertures == [1.8, 4, 16])
    g2.select(Catalog.rollei[0]); precondition(g2.setup!.apertures == Catalog.rollei[0].fixedLens!.apertures)
    for b in g2.bodies { g2.remove(b) }
    precondition(g2.bodies.isEmpty && g2.setup == nil && GearStore(defaults: d).setup == nil)
    d.removePersistentDomain(forName: name)
}
print("Mémoire : ok")
let t0 = Date(timeIntervalSince1970: 0)
precondition(CorrectionReminder.isDue(correction: 1, leftAt: t0, now: t0 + 300))
precondition(!CorrectionReminder.isDue(correction: 1, leftAt: t0, now: t0 + 299))
precondition(!CorrectionReminder.isDue(correction: 0, leftAt: t0, now: t0 + 900) && !CorrectionReminder.isDue(correction: 1, leftAt: nil))
print("Rappel : ok")
