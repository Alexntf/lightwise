import SwiftUI

/// Ce que le diaphragme change : la netteté du fond.
/// Repères pour un sujet à 2 ou 3 m. `aperture` est ramené à un 80 mm : le flou
/// dépend du diamètre de la pupille, donc de focale / diaphragme.
enum DepthEffect {
    static func label(aperture: Double) -> LocalizedStringResource {
        switch aperture {
        case ..<5:   return "fond flou"
        case ..<10:  return "fond adouci"
        case ..<20:  return "fond lisible"
        default:     return "tout net"
        }
    }
}

/// Ce que la vitesse change : le risque de bougé.
enum MotionEffect {
    case frozen, handheld, steady, tripod

    /// `nil` pour la pose B.
    init(shutter: Double?, handheldLimit limit: Double) {
        guard let shutter else { self = .tripod; return }
        // Bornes placées entre deux vitesses gravées.
        if shutter >= limit * 60 / 11 {
            self = .tripod
        } else if shutter >= limit * 60 / 45 {
            self = .steady
        } else {
            self = shutter < 1.0 / 200 ? .frozen : .handheld
        }
    }

    var label: LocalizedStringResource {
        switch self {
        case .frozen:   return "mouvement figé"
        case .handheld: return "main levée"
        case .steady:   return "ne bougez pas"
        case .tripod:   return "trépied"
        }
    }

    /// Il faut caler ou poser l'appareil.
    var needsCare: Bool { self == .steady || self == .tripod }

    var color: Color { needsCare ? .orange : .white.opacity(0.7) }
}

/// Petites icônes fines à côté des mots : elles aident, sans attirer l'œil.
enum EffectIcon {
    private static let size: CGFloat = 12

    static var depth: some View { symbol("person.and.background.dotted").foregroundStyle(.white.opacity(0.45)) }

    static func motion(_ effect: MotionEffect) -> some View {
        Group {
            switch effect {
            case .frozen:   symbol("figure.run")
            case .handheld: symbol("hand.raised")
            case .steady:   symbol("hand.raised.slash")
            case .tripod:
                TripodShape()
                    .stroke(style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
                    .frame(width: size * 0.85, height: size)
            }
        }
        .foregroundStyle(effect.needsCare ? .orange.opacity(0.8) : .white.opacity(0.45))
        .accessibilityHidden(true)
    }

    private static func symbol(_ name: String) -> some View {
        Image(systemName: name).font(.system(size: size, weight: .light)).accessibilityHidden(true)
    }
}

/// Un appareil sur trois pieds : SF Symbols n'a pas de trépied.
private struct TripodShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let top = r.minY + r.height * 0.42
        p.addRect(CGRect(x: r.midX - r.width * 0.28, y: r.minY, width: r.width * 0.56, height: r.height * 0.3))
        for x in [r.minX, r.midX, r.maxX] {
            p.move(to: CGPoint(x: r.midX, y: top))
            p.addLine(to: CGPoint(x: x, y: r.maxY))
        }
        return p
    }
}
