import SwiftUI

/// Le style des commandes : formes rondes, gris doux, gestes courts.
enum Soft {
    static let radius: CGFloat = 18
    /// Fond d'un bouton au repos.
    static let fill = Color.white.opacity(0.11)
    /// La pastille glisse d'une valeur à l'autre et se pose sans rebond.
    static let glide = Animation.smooth(duration: 0.4)
    /// Ce qui part s'efface vite, ce qui arrive prend le relais aussitôt : ni
    /// chiffres superposés, ni barre vide.
    static let leave = Animation.easeOut(duration: 0.16)
    static let enter = Animation.smooth(duration: 0.4).delay(0.02)

    static var shape: RoundedRectangle { RoundedRectangle(cornerRadius: radius, style: .continuous) }
}

/// La pastille posée sur la valeur choisie.
struct SoftThumb: View {
    var radius: CGFloat = Soft.radius
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        shape
            .fill(.white.opacity(contrast == .increased ? 0.4 : 0.22))
            .overlay(shape.strokeBorder(.white.opacity(contrast == .increased ? 0.8 : 0.14), lineWidth: 1))
            .shadow(color: .black.opacity(0.25), radius: 5, y: 2)
    }
}

/// Le bouton s'enfonce à peine sous le doigt, puis revient en douceur.
/// Avec « Réduire les animations », il s'assombrit sans bouger.
struct SoftPress: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .scaleEffect(pressed && !reduceMotion ? 0.97 : 1)
            .opacity(pressed ? 0.75 : 1)
            .animation(pressed ? .easeOut(duration: 0.1) : .spring(response: 0.3, dampingFraction: 0.8), value: pressed)
    }
}

extension ButtonStyle where Self == SoftPress {
    static var soft: SoftPress { SoftPress() }
}
