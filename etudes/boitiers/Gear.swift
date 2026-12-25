import Foundation
enum SpeedScale { case engraved([ShutterSpeed]); case continuous(slowest: Double, fastest: Double) }
struct FilmFormat { let w: Double, h: Double
  var diagonal: Double { (w*w + h*h).squareRoot() }
  static let f6x6 = FilmFormat(w: 56, h: 56), f135 = FilmFormat(w: 36, h: 24) }
struct Lens { let focal: Double; let apertures: [Double]; var preferred = 8.0 }
struct Setup { let speeds: [ShutterSpeed]; let format: FilmFormat; let lens: Lens
  var handheld: Double { let eq = lens.focal * FilmFormat.f135.diagonal / format.diagonal
    return speeds.min { abs(log2($0.seconds*eq)) < abs(log2($1.seconds*eq)) }!.seconds }
  func row(_ n: Double, _ ev: Double) -> ExposurePair {
    let ideal = (n*n)/pow(2, ev), slow = speeds.first!, fast = speeds.last!
    if ideal > slow.seconds { return ExposurePair(aperture: n, shutter: nil, deltaStops: 0, idealSeconds: ideal, quality: .bulb, recommended: false) }
    let s = speeds.min { abs(log2($0.seconds/ideal)) < abs(log2($1.seconds/ideal)) }!
    let d = log2(s.seconds/ideal)
    let q: PairQuality = ideal < fast.seconds && d > 1.0/3 ? .tooBright : abs(d) <= 1.0/3 ? .exact : abs(d) <= 2.0/3 ? .close : .loose
    return ExposurePair(aperture: n, shutter: s, deltaStops: d, idealSeconds: ideal, quality: q, recommended: false) }
  func score(_ r: ExposurePair) -> Double? {
    guard let s = r.shutter, r.quality != .tooBright else { return nil }
    var x = max(0, abs(r.deltaStops) - 1.0/3)*3
    if s.seconds > handheld { x += 2 + log2(s.seconds/handheld) }
    return x + abs(log2(r.aperture/lens.preferred))*0.6 }
  func pairs(_ ev: Double) -> [ExposurePair] {
    let rows = lens.apertures.map { row($0, ev) }
    let best = rows.compactMap { r in score(r).map { (r.aperture, $0) } }.reduce(nil as (Double, Double)?) { $0 == nil || $1.1 < $0!.1 ? $1 : $0 }?.0
    return rows.map { ExposurePair(aperture: $0.aperture, shutter: $0.shutter, deltaStops: $0.deltaStops, idealSeconds: $0.idealSeconds, quality: $0.quality, recommended: $0.aperture == best) } }
  func bestPairs(_ ev: Double, _ count: Int = 3) -> [ExposurePair] {
    let all = pairs(ev), u = all.compactMap { r in score(r).map { (r, $0) } }
    if u.isEmpty { return Array(all.filter { $0.quality == .bulb }.sorted { $0.idealSeconds < $1.idealSeconds }.prefix(count)).sorted { $0.aperture < $1.aperture } }
    return u.sorted { $0.1 < $1.1 }.prefix(count).map(\.0).sorted { $0.aperture < $1.aperture } }
  func bestPairs(_ ev: Double, keeping c: Double?) -> [ExposurePair] {
    let b = bestPairs(ev)
    guard let r = pairs(ev).first(where: { $0.aperture == c }), r.quality != .tooBright, !b.contains(where: { $0.aperture == r.aperture }) else { return b }
    return (bestPairs(ev, 2) + [r]).sorted { $0.aperture < $1.aperture } }
  func motion(_ s: Double?) -> MotionEffect {
    guard let s else { return .tripod }
    if s >= handheld*60/11 { return .tripod }; if s >= handheld*60/45 { return .steady }
    return s < 1.0/200 ? .frozen : .handheld }
  func depth(_ n: Double) -> String { DepthEffect.label(aperture: n*80/lens.focal) }
}
