import Foundation
func key(_ r: [ExposurePair]) -> String { r.map { "\($0.aperture)|\($0.shutter?.label ?? "B")|\($0.deltaStops.bitPattern)|\($0.idealSeconds.bitPattern)|\($0.quality)|\($0.recommended)" }.joined(separator: ";") }
let y = Setup(speeds: Yashica.shutterSpeeds, format: .f6x6, lens: Lens(focal: 80, apertures: Yashica.apertures))
var n = 0, bad = 0
func check(_ a: String, _ b: String) { n += 1; if a != b { bad += 1; if bad < 4 { print(a, "\n≠", b) } } }
for i in -1000...2500 { let ev = Double(i)/100
  check(key(Yashica.pairs(evAtFilmSpeed: ev)), key(y.pairs(ev)))
  for c in [nil] + Yashica.apertures.map(Optional.some) { check(key(Yashica.bestPairs(evAtFilmSpeed: ev, keeping: c)), key(y.bestPairs(ev, keeping: c))) } }
for s in Yashica.shutterSpeeds { check("\(MotionEffect(shutter: s.seconds))", "\(y.motion(s.seconds))") }
for a in Yashica.apertures { check(DepthEffect.label(aperture: a), y.depth(a)) }
print("comparaisons", n, "écarts", bad, "limite 1/", 1/y.handheld)
let om = Yashica.shutterSpeeds + [ShutterSpeed(label: "1/1000", seconds: 0.001)]
for (f, a) in [(28.0,[3.5,5.6,8,11,16]),(35,[2.8,4,5.6,8,11,16]),(50,[1.8,2.8,4,5.6,8,11,16]),(135,[3.5,5.6,8,11,16,22]),(200,[4,5.6,8,11,16,22,32])] {
  let s = Setup(speeds: om, format: .f135, lens: Lens(focal: f, apertures: a))
  print("\(Int(f)) mm: main levée 1/\(Int((1/s.handheld).rounded()));", a.map { "\($0) \(s.depth($0))" }.joined(separator: ", "))
  for ev in [17.0, 12, 8, 6] { print("  IL film \(ev):", s.pairs(ev).first { $0.recommended }.map { "f/\($0.aperture) \($0.shutter!.label)" } ?? "-") } }
