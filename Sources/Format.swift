import Foundation

enum Format {
    /// Celui de la langue affichée, pas celui de la région du téléphone : les
    /// nombres restent accordés au texte.
    static let decimalSeparator = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "fr").decimalSeparator ?? ","

    static func decimal(_ value: Double, digits: Int = 1) -> String {
        localized(String(format: "%.\(digits)f", value))
    }

    /// Le chiffre gravé seul : « 3,5 ». « %g » garde 0,95 et 1,25 sans allonger
    /// 1,4 ni 8.
    static func stop(_ value: Double) -> String { localized(String(format: "%g", value)) }

    static func aperture(_ value: Double) -> String { "f/" + stop(value) }

    private static func localized(_ number: String) -> String {
        number.replacingOccurrences(of: ".", with: decimalSeparator)
    }

    /// Taille d'un écart, arrondie au tiers de diaphragme : « 1 1/3 ». `nil` si
    /// l'exposition est juste.
    static func thirds(_ stops: Double) -> String? {
        let thirds = Int(abs((stops * 3).rounded()))
        if thirds == 0 { return nil }
        let whole = thirds / 3, rest = thirds % 3
        if rest == 0 { return "\(whole)" }
        return whole > 0 ? "\(whole) \(rest)/3" : "\(rest)/3"
    }

    /// Durée de pose B, en texte lisible.
    static func seconds(_ s: Double) -> String {
        if s < 59.95 { return seconds(text: decimal(s)) }
        let total = Int(s.rounded())
        return String(localized: "\(String(total / 60)) min \(String(total % 60)) s")
    }

    static func seconds(text: String) -> String { String(localized: "\(text) s") }

    /// À la seconde près : « 8 s », « 2 min 5 s ».
    static func wholeSeconds(_ s: Double) -> String {
        s < 59.5 ? seconds(text: "\(Int(s.rounded()))") : seconds(s)
    }
}
