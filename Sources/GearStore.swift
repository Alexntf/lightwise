import Foundation

/// Mode Pro : les appareils du propriétaire et celui en service.
@MainActor
final class GearStore: ObservableObject {
    private struct State: Codable {
        var bodies: [CameraBody]
        var lenses: [Lens]
        var bodyID: String?
        var lensByBody: [String: String] = [:]
    }

    /// Désactivé au départ : l'app sert à tout le monde sans rien choisir.
    @Published var isOn: Bool { didSet { defaults.set(isOn, forKey: "proMode") } }

    @Published private var state: State {
        didSet {
            if let data = try? JSONEncoder().encode(state) { defaults.set(data, forKey: Self.key) }
        }
    }

    private static let key = "gear"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isOn = defaults.bool(forKey: "proMode")
        if let data = defaults.data(forKey: Self.key), var saved = try? JSONDecoder().decode(State.self, from: data) {
            // Le catalogue fait foi : une fiche corrigée l'est aussi ici.
            saved.bodies = saved.bodies.map { old in Catalog.bodies.first { $0.id == old.id } ?? old }
            saved.lenses = saved.lenses.map { old in Catalog.lenses.first { $0.id == old.id } ?? old }
            state = saved
        } else {
            state = State(bodies: [], lenses: [])
        }
    }

    var bodies: [CameraBody] { state.bodies }

    /// L'appareil en service et son objectif. `nil` : aucun choisi.
    var current: (body: CameraBody, lens: Lens)? {
        guard let body = state.bodies.first(where: { $0.id == state.bodyID }), let lens = lens(for: body) else { return nil }
        return (body, lens)
    }

    /// Les réglages de l'appareil, si le mode Pro est actif.
    var setup: Setup? {
        guard isOn, let current else { return nil }
        return Setup(body: current.body, lens: current.lens)
    }

    /// « Rolleiflex », ou « OM-2 · 50 » quand l'objectif se change.
    var name: String? {
        current.map { $0.body.fixedLens == nil ? "\($0.body.shortName) · \(Int($0.lens.focal))" : $0.body.shortName }
    }

    func lens(for body: CameraBody) -> Lens? {
        body.fixedLens ?? state.lenses.first { $0.id == state.lensByBody[body.id] }
    }

    /// Les siens d'abord, puis ceux du catalogue pour cette monture.
    func ownedLenses(for body: CameraBody) -> [Lens] { state.lenses.filter { $0.mount == body.mount } }
    func catalogLenses(for body: CameraBody) -> [Lens] {
        Catalog.lenses.filter { lens in lens.mount == body.mount && !state.lenses.contains { $0.id == lens.id } }
    }

    func select(_ body: CameraBody, lens: Lens? = nil) {
        var new = state
        if !new.bodies.contains(where: { $0.id == body.id }) { new.bodies.append(body) }
        if let lens, body.fixedLens == nil {
            if !new.lenses.contains(where: { $0.id == lens.id }) { new.lenses.append(lens) }
            new.lensByBody[body.id] = lens.id
        }
        new.bodyID = body.id
        state = new
    }

    /// Les crans lus sur la bague remplacent ceux du catalogue. La fiche reçoit
    /// un nouvel identifiant : une mise à jour du catalogue ne l'écrasera pas.
    func correct(_ body: CameraBody, _ old: Lens, with new: Lens) {
        var state = self.state
        if body.fixedLens != nil {
            var copy = body
            copy.id = UUID().uuidString
            copy.fixedLens = new
            copy.toCheck = nil
            state.bodies = state.bodies.map { $0.id == body.id ? copy : $0 }
            if state.bodyID == body.id { state.bodyID = copy.id }
        } else {
            state.lenses = state.lenses.map { $0.id == old.id ? new : $0 }
            state.lensByBody = state.lensByBody.mapValues { $0 == old.id ? new.id : $0 }
        }
        self.state = state
    }

    func remove(_ body: CameraBody) {
        var new = state
        new.bodies.removeAll { $0.id == body.id }
        if new.bodyID == body.id {
            new.bodyID = new.bodies.first { lens(for: $0) != nil }?.id
        }
        state = new
    }

    func remove(_ lens: Lens) {
        var new = state
        new.lenses.removeAll { $0.id == lens.id }
        new.lensByBody = new.lensByBody.filter { $0.value != lens.id }
        state = new
    }
}
