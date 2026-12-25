import SwiftUI

/// Conseil : l'app propose 3 couples. Ouverture : on fixe le diaphragme, la
/// vitesse suit la lumière. Vitesse : l'inverse. L'écran est le même dans les
/// trois : seule la bague change.
enum MeterMode: CaseIterable {
    case advice, aperture, shutter

    var label: LocalizedStringResource {
        switch self {
        case .advice:   return "Conseil"
        case .aperture: return "Ouverture"
        case .shutter:  return "Vitesse"
        }
    }
}

enum ModeLayout {
    static let hero: CGFloat = 122
    static let ruler: CGFloat = 94
    static let previewShape = RoundedRectangle(cornerRadius: 26, style: .continuous)
}

/// Les trois modes. Le changement part dès que le doigt se pose, sans attendre
/// qu'il se lève, et on peut glisser d'un mode à l'autre.
struct ModeSelector: View {
    let mode: MeterMode
    let onSelect: (MeterMode) -> Void

    @State private var width: CGFloat = 0
    /// Le doigt, quand il glisse : la pastille le suit.
    @State private var finger: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var index: Int { MeterMode.allCases.firstIndex(of: mode) ?? 0 }

    var body: some View {
        let cell = width / CGFloat(MeterMode.allCases.count)
        let x = finger.map { min(max($0 - cell / 2, 0), width - cell) } ?? cell * CGFloat(index)
        HStack(spacing: 0) {
            ForEach(MeterMode.allCases, id: \.self) { item in
                Text(item.label)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(.white.opacity(item == mode ? 1 : 0.65))
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .accessibilityAddTraits(item == mode ? [.isButton, .isSelected] : .isButton)
                    .accessibilityAction { onSelect(item) }
            }
        }
        // Une seule pastille, qui se déplace : rien n'est recréé en route.
        .background(alignment: .leading) {
            SoftThumb(radius: 20).frame(width: cell).offset(x: x)
                .animation(reduceMotion ? nil : finger == nil ? Soft.glide : .interactiveSpring(response: 0.22), value: x)
        }
        .animation(reduceMotion ? nil : Soft.glide, value: mode)
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { width = geo.size.width }
                    .onChange(of: geo.size.width) { width = geo.size.width }
            }
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0).onChanged { value in
                guard cell > 0 else { return }
                // Un simple appui ne tire pas la pastille : elle glisse seule.
                if finger != nil || abs(value.translation.width) > 8 { finger = value.location.x }
                let all = MeterMode.allCases
                let item = all[min(max(Int(value.location.x / cell), 0), all.count - 1)]
                if item != mode { onSelect(item) }
            }
            .onEnded { _ in finger = nil }
        )
        .padding(4)
        .background(Soft.fill, in: Capsule())
        .padding(.horizontal, 16)
        .padding(.top, 6)
    }
}

/// Le couple à régler, en grand : diaphragme à gauche, vitesse à droite, et ce
/// que chacun fait à la photo. Même place et même taille dans tous les modes.
struct PairHero: View {
    let pair: ExposurePair
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                column(pair.apertureLabel, .white) {
                    EffectIcon.depth
                    Text(DepthEffect.label(aperture: pair.depthAperture)).foregroundStyle(.white.opacity(0.7))
                }
                Rectangle().fill(.white.opacity(0.14)).frame(width: 1, height: 52)
                column(pair.shutterLabel, pair.shutterColor) {
                    EffectIcon.motion(pair.motion)
                    Text(pair.motion.label).foregroundStyle(pair.motion.color)
                }
            }
            // Toujours réservée : rien ne bouge quand elle se remplit.
            status
                .font(.footnote.weight(.semibold))
                .frame(height: 18)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, 12)
        .accessibilityElement(children: .combine)
    }

    private func column(_ value: String, _ color: Color, @ViewBuilder effect: () -> some View) -> some View {
        VStack(spacing: 1) {
            Text(value)
                .font(.system(size: 46, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(color)
                .contentTransition(reduceMotion ? .identity : .numericText())
                .animation(reduceMotion ? nil : .smooth(duration: 0.3), value: value)
                .frame(height: 54)
            HStack(spacing: 5) { effect() }
                .font(.subheadline)
                .frame(height: 20)
        }
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var status: some View {
        if pair.isMisexposed {
            Text(pair.misexposureLabel).foregroundStyle(.red)
        } else {
            HStack(spacing: 8) {
                if pair.recommended { Text("conseillé").foregroundStyle(.green) }
                if let gap = pair.gapLabel { Text(gap).fontWeight(.medium).foregroundStyle(.white.opacity(0.7)) }
            }
        }
    }
}

/// Les 3 couples conseillés, dans l'ordre des diaphragmes.
struct AdviceRuler: View {
    let pairs: [ExposurePair]
    let selected: Double?
    let onSelect: (ExposurePair) -> Void

    var body: some View {
        Ruler(
            cells: pairs.map {
                RulerCell(title: $0.apertureLabel, value: $0.shutterLabel, color: $0.shutterColor, advised: $0.recommended,
                          spoken: "\($0.apertureLabel), \($0.shutterLabel)")
            },
            selected: pairs.firstIndex { $0.aperture == selected },
            ends: ("fond flou", "tout net"),
            name: "Conseil"
        ) { onSelect(pairs[$0]) }
    }
}

/// La bague des diaphragmes, avec la vitesse que chacun demande.
struct ApertureRuler: View {
    let pairs: [ExposurePair]
    let selected: Double
    let onSelect: (Double) -> Void

    var body: some View {
        Ruler(
            cells: pairs.map {
                RulerCell(title: Format.stop($0.aperture), value: $0.shortShutterLabel, color: $0.shutterColor,
                          advised: $0.recommended, spoken: "\($0.apertureLabel), \($0.shutterLabel)")
            },
            selected: pairs.firstIndex { $0.aperture == selected },
            ends: ("fond flou", "tout net"),
            name: "Ouverture"
        ) { onSelect(pairs[$0].aperture) }
    }
}

/// La bague des vitesses, avec le diaphragme que chacune demande.
/// « 500 » veut dire 1/500, comme sur l'appareil.
struct ShutterRuler: View {
    let pairs: [ExposurePair]
    let selected: ShutterSpeed?
    let onSelect: (ShutterSpeed) -> Void

    var body: some View {
        Ruler(
            cells: pairs.map {
                RulerCell(title: ($0.shutter?.label ?? "").replacingOccurrences(of: "1/", with: ""),
                          value: Format.stop($0.aperture), color: $0.shutterColor,
                          advised: $0.recommended, spoken: "\($0.shutterLabel), \($0.apertureLabel)")
            },
            selected: pairs.firstIndex { $0.shutter == selected },
            ends: ("bougé", "mouvement figé"),
            name: "Vitesse"
        ) { index in
            if let speed = pairs[index].shutter { onSelect(speed) }
        }
    }
}

struct RulerCell {
    let title: String
    let value: String
    let color: Color
    let advised: Bool
    let spoken: String
}

/// Une bague : on touche une valeur, ou on glisse le doigt. Avec trop de
/// valeurs pour la largeur, elle défile et on touche.
struct Ruler: View {
    let cells: [RulerCell]
    let selected: Int?
    let ends: (LocalizedStringResource, LocalizedStringResource)
    let name: LocalizedStringResource
    let onSelect: (Int) -> Void

    @Namespace private var thumb
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let maxVisible = 12

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 8) {
                Text(ends.0)
                Rectangle().fill(.white.opacity(0.25)).frame(height: 1)
                Text(ends.1)
            }
            .font(.caption2.weight(.medium))
            .foregroundStyle(.white.opacity(0.7))
            .frame(height: 20)
            .padding(.horizontal, 6)

            Group {
                if cells.count <= Self.maxVisible { fixedRow } else { scrollingRow }
            }
            .frame(height: 64)
            .animation(reduceMotion ? nil : Soft.glide, value: selected)
        }
        .padding(.horizontal, 10)
        .frame(height: ModeLayout.ruler)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(name))
        .accessibilityValue(selected.map { cells[$0].spoken } ?? "")
        .accessibilityAdjustableAction { direction in
            guard let selected else { return }
            let next = direction == .increment ? selected + 1 : selected - 1
            if cells.indices.contains(next) { onSelect(next) }
        }
    }

    private var fixedRow: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                ForEach(cells.indices, id: \.self) { cell($0) }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { value in
                    guard !cells.isEmpty else { return }
                    let index = Int(value.location.x / geo.size.width * CGFloat(cells.count))
                    onSelect(min(max(index, 0), cells.count - 1))
                }
            )
        }
    }

    private var scrollingRow: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(cells.indices, id: \.self) { index in
                        cell(index)
                            .frame(width: 48)
                            .contentShape(Rectangle())
                            .onTapGesture { onSelect(index) }
                            .id(index)
                    }
                }
            }
            .onAppear { proxy.scrollTo(selected, anchor: .center) }
            .onChange(of: selected) { withAnimation(reduceMotion ? nil : Soft.glide) { proxy.scrollTo(selected, anchor: .center) } }
        }
    }

    private func cell(_ index: Int) -> some View {
        let item = cells[index], isSelected = index == selected
        return VStack(spacing: 3) {
            Circle()
                .fill(item.advised ? Color.green : .clear)
                .frame(width: 5, height: 5)
            // Trois propositions ont plus de place que toute une bague.
            Text(item.title)
                .font(.system(size: cells.count <= 3 ? 20 : cells.count > 9 ? 16 : 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(isSelected ? 1 : 0.8))
            Text(item.value)
                .font(.system(size: cells.count <= 3 ? 15 : 13, weight: .medium, design: .rounded))
                .foregroundStyle(item.color)
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            if isSelected { SoftThumb(radius: 14).matchedGeometryEffect(id: "value", in: thumb) }
        }
    }
}
