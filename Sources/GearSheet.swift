import SwiftUI

/// Mode Pro : choix de l'appareil et de l'objectif.
struct GearSheet: View {
    @ObservedObject var gear: GearStore
    @Environment(\.dismiss) private var dismiss
    @State private var path: [Step] = []

    enum Step: Hashable {
        case catalog, newBody
        case lenses(CameraBody), newLens(CameraBody), correct(CameraBody, Lens)
    }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    ForEach(gear.bodies) { body in
                        bodyRow(body)
                            .swipeActions {
                                Button("Retirer", role: .destructive) { gear.remove(body) }
                            }
                    }
                    if let current = gear.current {
                        if current.body.fixedLens == nil {
                            NavigationLink(value: Step.lenses(current.body)) {
                                LabeledContent("Objectif", value: current.lens.name)
                            }
                        }
                        NavigationLink(value: Step.correct(current.body, current.lens)) {
                            LabeledContent {
                                Text("Corriger")
                            } label: {
                                Text("Ouvertures gravées")
                                Text(current.lens.stopList)
                                if current.lens.toCheck == true { ToCheckLabel(text: "À comparer avec la bague") }
                            }
                        }
                    }
                    NavigationLink(value: Step.catalog) {
                        Label("Ajouter un appareil", systemImage: "plus")
                    }
                } header: {
                    Text("Mes appareils")
                }
            }
            .navigationTitle("Appareil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Terminé") { dismiss() } }
            }
            .navigationDestination(for: Step.self) { step in
                switch step {
                case .catalog:
                    BodyCatalog(owned: Set(gear.bodies.map(\.id)), onPick: choose)
                case .newBody:
                    BodyForm(onSave: choose)
                case .lenses(let body):
                    LensPicker(gear: gear, camera: body) { use(body, $0) }
                case .newLens(let body):
                    LensForm(mount: body.mount) { use(body, $0) }
                case .correct(let body, let lens):
                    LensForm(correcting: lens) {
                        gear.correct(body, lens, with: $0)
                        path = []
                    }
                }
            }
        }
    }

    private func bodyRow(_ body: CameraBody) -> some View {
        let active = body.id == gear.current?.body.id
        return Button {
            choose(body)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(body.name).font(.body.weight(active ? .semibold : .regular))
                    Text(gear.lens(for: body).map { "\($0.apertureSummary) · \(body.speedSummary)" }
                         ?? String(localized: "Choisir un objectif"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if active { Image(systemName: "checkmark").fontWeight(.semibold) }
            }
            .contentShape(Rectangle())
        }
        .foregroundStyle(.white)
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    /// Un boîtier sans objectif connu demande d'abord lequel est monté.
    private func choose(_ body: CameraBody) {
        if gear.lens(for: body) == nil {
            path.append(.lenses(body))
        } else {
            gear.select(body)
            path = []
        }
    }

    private func use(_ body: CameraBody, _ lens: Lens) {
        gear.select(body, lens: lens)
        path = []
    }
}

/// Le catalogue, avec recherche.
private struct BodyCatalog: View {
    let owned: Set<String>
    let onPick: (CameraBody) -> Void
    @State private var search = ""

    private var brands: [(name: String, items: [CameraBody])] {
        let found = Catalog.bodies.filter { $0.name.matches(search) }
        // « Rollei », « Rolleiflex » et « Rolleicord » vont ensemble.
        return Dictionary(grouping: found) { $0.brand.hasPrefix("Rollei") ? "Rollei" : $0.brand }
            .map { (name: $0.key, items: $0.value) }
            .sorted { $0.name < $1.name }
    }

    var body: some View {
        List {
            Section {
                NavigationLink(value: GearSheet.Step.newBody) {
                    Label("Mon appareil n'est pas dans la liste", systemImage: "square.and.pencil")
                }
            }
            ForEach(brands, id: \.name) { brand in
                Section(brand.name) {
                    ForEach(brand.items) { item in
                        Button {
                            onPick(item)
                        } label: {
                            LabeledContent {
                                if owned.contains(item.id) { Image(systemName: "checkmark") }
                            } label: {
                                Text(item.name)
                                Text(verbatim: "\(item.format.rawValue) · \(item.speedSummary)")
                                if item.toCheck == true { ToCheckLabel() }
                            }
                        }
                        .foregroundStyle(.white)
                    }
                }
            }
        }
        .searchable(text: $search, prompt: "Marque ou modèle")
        .navigationTitle("Ajouter un appareil")
    }
}

private struct LensPicker: View {
    @ObservedObject var gear: GearStore
    let camera: CameraBody
    let onPick: (Lens) -> Void
    @State private var search = ""

    private var brands: [(name: String, items: [Lens])] {
        let found = gear.catalogLenses(for: camera).filter { "\($0.brand ?? "") \($0.name)".matches(search) }
        return Dictionary(grouping: found) { $0.brand ?? "" }
            .map { (name: $0.key, items: $0.value) }
            .sorted { $0.name < $1.name }
    }

    var body: some View {
        List {
            let owned = gear.ownedLenses(for: camera)
            if !owned.isEmpty {
                Section("Mes objectifs") {
                    ForEach(owned) { lens in
                        row(lens).swipeActions {
                            // Celui en service reste, sinon l'appareil n'a plus d'échelle.
                            if lens.id != gear.current?.lens.id {
                                Button("Retirer", role: .destructive) { gear.remove(lens) }
                            }
                        }
                    }
                }
            }
            ForEach(brands, id: \.name) { brand in
                Section(brand.name) { ForEach(brand.items) { row($0) } }
            }
            Section {
                NavigationLink(value: GearSheet.Step.newLens(camera)) {
                    Label("Ajouter un autre objectif", systemImage: "plus")
                }
            }
        }
        .searchable(text: $search, prompt: "Focale ou nom : 35, Summicron…")
        .navigationTitle("Objectif · \(camera.shortName)")
    }

    private func row(_ lens: Lens) -> some View {
        Button {
            onPick(lens)
        } label: {
            LabeledContent {
                if gear.lens(for: camera)?.id == lens.id { Image(systemName: "checkmark") }
            } label: {
                Text(lens.name)
                Text(lens.stopList)
                if lens.toCheck == true { ToCheckLabel() }
            }
        }
        .foregroundStyle(.white)
    }
}

/// Focale, bornes, puis les crans vraiment gravés.
private struct LensFields: View {
    @Binding var focal: Int
    @Binding var apertures: [Double]
    @State private var widest: Double
    @State private var smallest: Double

    init(focal: Binding<Int>, apertures: Binding<[Double]>) {
        _focal = focal
        _apertures = apertures
        _widest = State(initialValue: apertures.wrappedValue.first ?? 1.8)
        _smallest = State(initialValue: apertures.wrappedValue.last ?? 16)
    }

    static let focals = [10, 12, 15, 16, 18, 19, 20, 21, 24, 25, 28, 30, 35, 38, 40, 45, 50, 55, 58, 60, 65, 75, 80, 85, 90, 100, 105, 110, 120, 127, 135, 150, 180, 200, 250, 300]
    private static let widestOptions = [0.95, 1, 1.2, 1.25, 1.4, 1.5, 1.7, 1.8, 1.9, 2, 2.2, 2.4, 2.5, 2.8, 3.2, 3.4, 3.5, 3.8, 4, 4.5, 5.6, 8]

    var body: some View {
        Section {
            Picker("Focale", selection: $focal) {
                ForEach(Self.focals, id: \.self) { Text(verbatim: "\($0) mm").tag($0) }
            }
            Picker("Plus grande ouverture", selection: $widest) {
                ForEach(Self.widestOptions, id: \.self) { Text(Format.aperture($0)).tag($0) }
            }
            Picker("Plus petite ouverture", selection: $smallest) {
                ForEach([11.0, 16, 22, 32, 45, 64], id: \.self) { Text(Format.aperture($0)).tag($0) }
            }
        } header: {
            Text("Objectif")
        }
        .onChange(of: widest) { apertures = Lens.usualStops(from: widest, to: smallest) }
        .onChange(of: smallest) { apertures = Lens.usualStops(from: widest, to: smallest) }

        Section {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                ForEach(candidates, id: \.self) { stop in
                    let on = apertures.contains(stop)
                    Button {
                        toggle(stop)
                    } label: {
                        Text(Format.aperture(stop).dropFirst(2))
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(on ? Color.white : Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(on ? .black : .white.opacity(0.6))
                    }
                    .buttonStyle(.soft)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        } header: {
            Text("Chiffres gravés sur la bague")
        } footer: {
            Text("Touchez un chiffre pour l'ajouter ou le retirer.")
        }
    }

    private var candidates: [Double] {
        Array(Set([widest] + Lens.stops.filter { $0 > widest && $0 <= smallest })).sorted()
    }

    private func toggle(_ stop: Double) {
        if apertures.contains(stop) {
            // Les deux bornes viennent des menus : on ne retire que l'intérieur.
            guard stop != widest, stop != smallest else { return }
            apertures.removeAll { $0 == stop }
        } else {
            apertures = (apertures + [stop]).sorted()
        }
    }
}

private struct LensForm: View {
    /// Nouvel objectif, ou fiche existante dont on corrige les crans.
    private let base: Lens
    private let isCorrection: Bool
    private let onSave: (Lens) -> Void
    @State private var focal: Int
    @State private var apertures: [Double]

    init(mount: String?, onSave: @escaping (Lens) -> Void) {
        self.init(base: Lens(id: "", focal: 50, apertures: Lens.usualStops(from: 1.8, to: 16), mount: mount),
                  isCorrection: false, onSave: onSave)
    }

    init(correcting lens: Lens, onSave: @escaping (Lens) -> Void) {
        self.init(base: lens, isCorrection: true, onSave: onSave)
    }

    private init(base: Lens, isCorrection: Bool, onSave: @escaping (Lens) -> Void) {
        self.base = base
        self.isCorrection = isCorrection
        self.onSave = onSave
        _focal = State(initialValue: Int(base.focal))
        _apertures = State(initialValue: base.apertures)
    }

    var body: some View {
        Form { LensFields(focal: $focal, apertures: $apertures) }
            .navigationTitle(isCorrection ? "Ouvertures gravées" : "Nouvel objectif")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(isCorrection ? "Enregistrer" : "Ajouter") {
                        var lens = base
                        lens.id = UUID().uuidString
                        lens.focal = Double(focal)
                        lens.apertures = apertures
                        lens.toCheck = nil
                        onSave(lens)
                    }
                }
            }
    }
}

/// Orange : la couleur d'attention de l'app.
private struct ToCheckLabel: View {
    var text: LocalizedStringKey = "À vérifier sur l'appareil"
    var body: some View { Text(text).font(.caption).foregroundStyle(.orange) }
}

private extension String {
    /// Chaque mot cherché doit être présent : « 35 summicron » trouve le Summicron 35 mm.
    func matches(_ search: String) -> Bool {
        search.split(separator: " ").allSatisfy { localizedStandardContains($0) }
    }
}

private struct BodyForm: View {
    let onSave: (CameraBody) -> Void
    @State private var name = ""
    @State private var format = FilmFormat.full
    @State private var vintage = false
    @State private var slowest = ShutterSpeed.whole(1)
    @State private var fastest = ShutterSpeed.fraction(1000)
    @State private var hasFixedLens = false
    @State private var mount = "Autre"
    @State private var focal = 50
    @State private var apertures = Lens.usualStops(from: 1.8, to: 16)

    private static let fastestOptions = [250, 300, 400, 500, 1000, 2000, 4000, 8000].map(ShutterSpeed.fraction)

    private var slowestOptions: [ShutterSpeed] {
        (vintage ? ShutterSpeed.vintage : ShutterSpeed.modern).filter { $0.seconds >= 1.0 / 30 }
    }

    private var speeds: [ShutterSpeed] { ShutterSpeed.range(slowest, fastest, vintage: vintage) }
    private var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        Form {
            Section {
                TextField("Nom de l'appareil", text: $name)
                Picker("Format", selection: $format) {
                    ForEach(FilmFormat.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
            }
            Section {
                Picker("Série", selection: $vintage) {
                    Text(verbatim: "1/30 · 1/60 · 1/125").tag(false)
                    Text(verbatim: "1/25 · 1/50 · 1/100").tag(true)
                }
                Picker("La plus lente", selection: $slowest) {
                    ForEach(slowestOptions) { Text($0.label).tag($0) }
                }
                Picker("La plus rapide", selection: $fastest) {
                    ForEach(Self.fastestOptions) { Text($0.label).tag($0) }
                }
            } header: {
                Text("Vitesses")
            } footer: {
                Text(speeds.map(\.label).joined(separator: " · ") + " · B")
            }
            Section {
                Toggle("Objectif fixe", isOn: $hasFixedLens)
                if !hasFixedLens {
                    Picker("Monture", selection: $mount) { ForEach(Catalog.mounts, id: \.self) { ($0 == "Autre" ? Text("Autre") : Text(verbatim: $0)).tag($0) } }
                }
            }
            if hasFixedLens { LensFields(focal: $focal, apertures: $apertures) }
        }
        .onChange(of: vintage) { slowest = .whole(1) }
        .navigationTitle("Nouvel appareil")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Ajouter", action: save).disabled(trimmedName.isEmpty)
            }
        }
    }

    private func save() {
        let id = UUID().uuidString
        onSave(CameraBody(
            id: id, name: trimmedName, shortName: String(trimmedName.split(separator: " ").last ?? "").prefix(8).description,
            format: format, speeds: speeds, mount: hasFixedLens ? nil : mount,
            fixedLens: hasFixedLens ? Lens(id: id + "-lens", focal: Double(focal), apertures: apertures) : nil))
    }
}
