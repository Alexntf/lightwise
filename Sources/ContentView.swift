import AVFoundation
import SwiftUI

struct ContentView: View {
    @StateObject private var meter = LightMeter()
    @StateObject private var film = FilmStore()
    /// Mode Pro, réglé dans les Réglages.
    @StateObject private var gear = GearStore()
    @State private var mode = MeterMode.advice
    /// Mode Conseil : une des 3 propositions, touchée. `nil` : la conseillée.
    @State private var pick: Double?
    /// Diaphragme fixé en mode Ouverture.
    @State private var aperture: Double?
    /// Vitesse fixée en mode Vitesse.
    @State private var shutter: ShutterSpeed?
    @State private var held: Held?
    /// Attend que la mesure se stabilise avant de figer.
    @State private var pendingHold: Task<Void, Never>?
    @State private var heldReading = HeldReadingController()
    @State private var spot: CGPoint?
    /// L'aide « Touchez pour mesurer » disparaît une fois le geste connu.
    @AppStorage("knowsSpot") private var knowsSpot = false
    @State private var showCalibration = false
    @State private var showFilm = false
    @State private var longExposure: LongExposure?
    /// Non mémorisée entre les lancements : oubliée, elle fausserait la suite.
    @State private var correction = 0
    @State private var showCorrection = false
    @State private var showReminder = false
    @State private var leftAt: Date?
    /// Ouverte depuis le widget : l'app mesure, elle ne remontre pas l'ancienne lecture.
    @State private var opensLive = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Held: Equatable {
        let ev100: Double
        let at: Date
    }

    private var setup: Setup { gear.setup ?? .universal(film.format) }
    private var filmSpeed: Int { film.iso }

    /// Le réglage imposé par le mode en cours.
    private var fixed: FixedSetting? {
        switch mode {
        case .advice:   pick.map { .aperture($0) }
        case .aperture: aperture.map { .aperture($0) }
        case .shutter:  shutter.map { .shutter($0) }
        }
    }

    private var activeEV100: Double? { held?.ev100 ?? meter.ev100 }

    private var evFilm: Double? {
        activeEV100.map { Film.ev(iso: filmSpeed, ev100: $0, correction: correction) }
    }

    private var pairs: [ExposurePair] {
        guard let evFilm else { return [] }
        return setup.pairs(ev: evFilm).corrected(for: film.stock)
    }

    private var shutterPairs: [ExposurePair] {
        guard let evFilm else { return [] }
        return setup.shutterPairs(ev: evFilm).corrected(for: film.stock)
    }

    var body: some View {
        // Ce qu'on lit est en haut, ce qu'on touche est en bas, sous le pouce.
        // Les trois modes ont le même écran : seul le contenu de la bague change.
        VStack(spacing: 0) {
            hero.frame(height: ModeLayout.hero)
            preview                // il absorbe toute la hauteur qui reste
            rulers
                .frame(height: ModeLayout.ruler)
                .padding(.top, 4)
            ModeSelector(mode: mode, onSelect: select)
            holdBar
        }
        .background(Color.black.ignoresSafeArea())
        .foregroundStyle(.white)
        .onChange(of: held) { syncHeldReading() }
        .onChange(of: filmSpeed) { syncHeldReading() }
        .onChange(of: film.stock) { syncHeldReading() }
        .onChange(of: setup) {
            // Un réglage que l'appareil n'a pas ne peut pas rester fixé.
            if let pick, !setup.apertures.contains(pick) { self.pick = nil }
            if let aperture, !setup.apertures.contains(aperture) {
                self.aperture = nil
                if mode == .aperture { mode = .advice }
            }
            if let shutter, !setup.speeds.contains(shutter) {
                self.shutter = nil
                if mode == .shutter { mode = .advice }
            }
            syncHeldReading()
        }
        .sensoryFeedback(.selection, trigger: film.stock)
        .sensoryFeedback(.selection, trigger: film.format)
        .onChange(of: correction) {
            showReminder = false
            syncHeldReading()
        }
        .onChange(of: scenePhase) {
            if scenePhase == .background {
                leftAt = .now
            } else if scenePhase == .active {
                if CorrectionReminder.isDue(correction: correction, leftAt: leftAt) { showReminder = true }
                leftAt = nil
            }
        }
        .sensoryFeedback(.selection, trigger: correction)
        .onChange(of: fixed) { syncHeldReading() }
        .sensoryFeedback(.selection, trigger: fixed)
        // Au premier lancement, l'adresse peut arriver avant ou après onAppear.
        .onOpenURL { url in
            guard url == HeldReading.measureURL else { return }
            opensLive = true
            measureAgain()
        }
        .onAppear {
            if let reading = heldReading.restore() {
                if !opensLive { held = Held(ev100: reading.ev100, at: reading.measuredAt) }
                if let chosen = reading.chosenAperture, setup.apertures.contains(chosen) {
                    aperture = chosen
                    mode = .aperture
                }
                if let speed = setup.speeds.first(where: { $0.label == reading.chosenShutter }) {
                    shutter = speed
                    mode = .shutter
                }
                correction = reading.correction
                if CorrectionReminder.isDue(correction: reading.correction, leftAt: reading.measuredAt) {
                    // Au tour suivant : changer la correction efface le rappel.
                    Task { @MainActor in showReminder = true }
                }
            }
            BulbTimer.clearLeftovers()
            meter.start()
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            meter.stop()
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .sensoryFeedback(.selection, trigger: filmSpeed)
        .fullScreenCover(item: $longExposure) { BulbTimerView(exposure: $0).preferredColorScheme(.dark) }
        .sheet(isPresented: $showFilm) {
            FilmSheet(film: film)
                .presentationDetents([.fraction(0.75), .large])
                .presentationDragIndicator(.visible)
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(correction: $correction)
                .presentationDetents([.height(CorrectionSheet.height)])
                .presentationDragIndicator(.visible)
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showCalibration) {
            CalibrationView(meter: meter, gear: gear, correction: $correction)
        }
    }

    // MARK: - Aperçu

    private var preview: some View {
        ZStack {
            switch meter.status {
            case .denied:
                VStack(spacing: 4) {
                    message(Text("L'app a besoin de la caméra pour mesurer la lumière."))
                    Button("Ouvrir les réglages") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            case .failed(let text):
                message(Text(text))
            case .starting:
                message(Text("Démarrage…"))
            case .running:
                EmptyView()
            }

            CameraPreview(
                session: meter.session,
                onTap: { meter.meter(at: $0) },
                onTapLocation: {
                    spot = $0
                    knowsSpot = true
                }
            )
            // Figée, la mesure ne suit plus l'image : on l'estompe, et un appui
            // involontaire ne change rien.
            .opacity(meter.status == .running ? (held == nil ? 1 : 0.35) : 0)
            .allowsHitTesting(held == nil)
            .accessibilityLabel("Aperçu. Touchez pour mesurer un point.")
            .overlay { if meter.status == .running { PhotoFormatFrame(format: film.format) } }
            .overlay(alignment: .topLeading) {
                if let spot, held == nil {
                    Rectangle()
                        .stroke(Color.yellow, lineWidth: 1.5)
                        .frame(width: 56, height: 56)
                        .position(spot)
                        .allowsHitTesting(false)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.opacity(0.05))
        .overlay(alignment: .bottom) { readout }
        .overlay(alignment: .bottomTrailing) {
            PhotoFormatButton(format: $film.format).padding(.trailing, 10).padding(.bottom, 6)
        }
        .overlay(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    if let held {
                        heldLabel(since: held.at)
                    } else if meter.status == .running {
                        spotLabel
                    }
                    Spacer()
                    calibrationButton
                }
                if showReminder {
                    CorrectionReminderView(correction: correction, onReset: { correction = 0 },
                                           onKeep: { showReminder = false })
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        notice
                        longExposureNotice
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 3)
        }
        .overlay {
            if held != nil {
                ModeLayout.previewShape.strokeBorder(.yellow, lineWidth: 2).allowsHitTesting(false)
            }
        }
        .clipShape(ModeLayout.previewShape)
        .padding(.horizontal, 10)
    }

    /// L'heure de la mesure figée. Orange quand la lumière a pu changer.
    private func heldLabel(since date: Date) -> some View {
        TimelineView(.periodic(from: date, by: 60)) { context in
            let old = context.date.timeIntervalSince(date) >= HeldReading.staleAfter
            Label {
                old ? Text("Figé à \(date, style: .time) · ancien") : Text("Figé à \(date, style: .time)")
            } icon: {
                Image(systemName: "lock.fill")
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 12)
            .frame(height: 32)
            .background(old ? .orange : .yellow, in: Capsule())
            .foregroundStyle(.black)
        }
        .frame(height: 44)
    }

    /// Une seule alerte à la fois, la plus importante, posée sur l'aperçu :
    /// elle ne change pas la taille de l'image.
    @ViewBuilder
    private var notice: some View {
        if let fallback {
            Button {
                switch mode {
                case .advice:   pick = nil
                case .aperture: aperture = fallback.pair.aperture
                case .shutter:  shutter = fallback.pair.shutter
                }
            } label: {
                ActionNotice(reason: fallback.reason, action: String(localized: "Passer à \(fallback.text)"), icon: "arrow.right.circle.fill")
            }
            .buttonStyle(.soft)
        } else if mode == .shutter, !shutterPairs.isEmpty, shutterPairs.allSatisfy({ $0.quality == .tooDark }) {
            noticeLabel("Trop sombre : pose B, en mode Ouverture", icon: "moon.stars.fill")
        } else if tooBright {
            noticeLabel("Trop de lumière : film plus lent ou filtre gris", icon: "sun.max.fill")
        } else if meter.outOfSensorRange, held == nil {
            noticeLabel("Hors de la plage fiable du capteur", icon: "exclamationmark.triangle.fill")
        }
    }

    /// Au-delà de 1 s : le temps corrigé pour le film, et le chrono.
    @ViewBuilder
    private var longExposureNotice: some View {
        if let pair = mainPair, !pair.isMisexposed, pair.needsBulb || (film.stock == nil && pair.seconds >= 2) {
            let exposure = LongExposure(measured: pair.seconds, film: film.stock)
            let measured = Format.wholeSeconds(exposure.measured)
            Button {
                longExposure = exposure
            } label: {
                ActionNotice(reason: film.stock.map { String(localized: "\($0.shortName) : \(measured) mesurées, posez \(exposure.targetLabel)") }
                                ?? String(localized: "Pose longue : le film demande plus de \(measured)"),
                             action: String(localized: "Ouvrir le chrono"), icon: "timer")
            }
            .buttonStyle(.soft)
        }
    }

    /// Le réglage voisin qui convient, quand celui choisi ne convient pas.
    private var fallback: (pair: ExposurePair, reason: String, text: String)? {
        guard let row = mainPair else { return nil }
        switch fixed {
        case .aperture(let value):
            guard let other = Setup.fallback(for: value, in: pairs), let reason = setup.problem(with: row) else { return nil }
            return (other, reason, "\(other.apertureLabel) · \(other.shutterLabel)")
        case .shutter(let speed):
            guard let other = Setup.fallback(for: speed, in: shutterPairs), let reason = setup.shutterProblem(with: row) else { return nil }
            return (other, reason, "\(other.shutterLabel) · \(other.apertureLabel)")
        case nil:
            return nil
        }
    }

    private func noticeLabel(_ text: LocalizedStringKey, icon: String) -> some View {
        Label(text, systemImage: icon)
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, 12)
            .frame(minHeight: 36)
            .background(.black.opacity(0.7), in: Capsule())
            .foregroundStyle(.orange)
    }

    private func message(_ text: Text) -> some View {
        text
            .font(.callout)
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
            .padding()
    }

    // MARK: - Lecture

    private var readout: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(activeEV100.map { Format.decimal($0) } ?? "—")
                        .font(.system(size: 30, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                    Text("IL")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.75))
                }
                if let ev = activeEV100 {
                    Text(Self.landmark(for: ev))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                }
                if gear.setup != nil, let name = gear.name {
                    Text(verbatim: name).font(.caption.weight(.medium)).foregroundStyle(.white.opacity(0.75))
                }
            }
            Spacer()
        }
        .shadow(color: .black.opacity(0.6), radius: 4, y: 1)
        .padding(.horizontal, 18)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity)
        .background(
            // Sans ce dégradé, les chiffres disparaissent sur une scène claire.
            LinearGradient(colors: [.black.opacity(0), .black.opacity(0.72)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 110)
                .allowsHitTesting(false),
            alignment: .bottom
        )
        .allowsHitTesting(false)
    }

    /// Se règle une fois : il peut rester loin du pouce.
    private var calibrationButton: some View {
        Button {
            showCalibration = true
        } label: {
            HStack(spacing: 5) {
                Image(systemName: "gearshape.fill")
                if meter.calibration != 0 { Text(signedDecimal(meter.calibration)) }
            }
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 10)
            .frame(height: 32)
            .background(.black.opacity(0.5), in: Capsule())
            .foregroundStyle(.white)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Réglages")
    }

    /// Dit où l'on mesure. Avec un point choisi, un appui l'annule.
    @ViewBuilder
    private var spotLabel: some View {
        if spot == nil, knowsSpot {
            Color.clear.frame(width: 1, height: 44)
        } else if spot == nil {
            Text("Touchez pour mesurer un point")
                .font(.caption2)
                .padding(.horizontal, 10)
                .frame(height: 30)
                .background(.black.opacity(0.5), in: Capsule())
                .frame(height: 44)
                .allowsHitTesting(false)
        } else {
            Button(action: resetSpot) {
                Label("Annuler le point", systemImage: "xmark")
                    .font(.caption2.weight(.medium))
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .background(.black.opacity(0.5), in: Capsule())
                    .foregroundStyle(.yellow)
                    .frame(height: 44)
                    .contentShape(Rectangle())
            }
        }
    }

    /// Revient à la mesure de départ, centrée.
    private func resetSpot() {
        guard spot != nil else { return }
        spot = nil
        meter.meter(at: CGPoint(x: 0.5, y: 0.5))
    }

    /// Les commandes, posées là où le pouce tombe sans effort.
    private var holdBar: some View {
        HStack(spacing: 10) {
            filmSpeedButton
            correctionButton
            holdButton
        }
        .buttonStyle(.soft)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    /// Toujours lisible : une sensibilité oubliée fausse toute la pellicule.
    private var filmSpeedButton: some View {
        Button {
            showFilm = true
        } label: {
            VStack(spacing: 1) {
                Text(HeldReading.formatISO(filmSpeed))
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                (film.stock.map { Text(verbatim: $0.shortName) } ?? Text("Pellicule"))
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 6)
            .frame(width: 92, height: 54)
            .background(Soft.fill, in: Soft.shape)
        }
        .accessibilityLabel("\(film.stock.map { $0.name + ", " } ?? "")\(HeldReading.formatISO(filmSpeed)). Changer la sensibilité ou la pellicule.")
    }

    private var correctionButton: some View {
        Button {
            showCorrection = true
        } label: {
            VStack(spacing: 0) {
                Text(HeldReading.formatCorrection(correction))
                    .font(.system(size: 21, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                Text("Corr.")
                    .font(.caption2.weight(.medium))
                    .opacity(0.65)
            }
            .frame(width: 60, height: 54)
            .background(correction == 0 ? Soft.fill : Color.orange,
                        in: Soft.shape)
            .foregroundStyle(correction == 0 ? .white : .black)
        }
        .accessibilityLabel("Correction d'exposition, \(String(correction))")
    }

    private var holdButton: some View {
        Button {
            toggleHold()
        } label: {
            HStack(spacing: 9) {
                Image(systemName: held == nil ? "lock.open" : "lock.fill")
                Text(held != nil ? "Reprendre" : pendingHold != nil ? "Mesure…" : "Figer")
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(held == nil ? Soft.fill : Color.yellow,
                        in: Soft.shape)
            .foregroundStyle(held == nil ? .white : .black)
        }
    }

    private func toggleHold() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if let pendingHold {
            pendingHold.cancel()
            self.pendingHold = nil
        } else if held != nil {
            held = nil
            heldReading.release()
        } else if meter.isStable {
            freeze()
        } else {
            // Juste après un changement de lumière, la lecture est encore en
            // route. On attend un peu, sans jamais bloquer.
            pendingHold = Task { @MainActor in
                for _ in 0..<15 where !meter.isStable {
                    try? await Task.sleep(for: .milliseconds(100))
                    if Task.isCancelled { return }
                }
                freeze()
                pendingHold = nil
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        }
    }

    /// Un appui sur le widget : tout de suite une mesure neuve de toute la scène.
    private func measureAgain() {
        pendingHold?.cancel()
        pendingHold = nil
        held = nil
        heldReading.release()
        resetSpot()
        meter.restart()
        // Une feuille restée ouverte cacherait la mesure.
        showFilm = false
        showCorrection = false
        showCalibration = false
    }

    private func freeze() {
        held = meter.ev100.map { Held(ev100: $0, at: .now) }
    }

    /// Hors de l'app, on ne montre que la mesure figée : iOS coupe la caméra.
    private func syncHeldReading() {
        if let held {
            heldReading.show(ev100: held.ev100, measuredAt: held.at, setup: setup, film: film.stock, filmSpeed: filmSpeed, correction: correction, fixed: fixed)
        }
    }

    // MARK: - Les modes

    /// Celui à régler : le réglage fixé, sinon le conseillé, sinon la pose
    /// la plus courte.
    private var mainPair: ExposurePair? {
        if let fixed { return (mode == .shutter ? shutterPairs : pairs).first(where: fixed.matches) }
        return pairs.first { $0.recommended } ?? pairs.first { $0.quality == .bulb }
    }

    private var tooBright: Bool {
        !pairs.isEmpty && pairs.allSatisfy { $0.quality == .tooBright }
    }

    /// Change de mode sans changer de réglage : le couple affiché reste le même.
    private func select(_ newMode: MeterMode) {
        guard newMode != mode else { return }
        let current = mainPair
        switch newMode {
        case .advice:
            pick = nil
        case .aperture:
            aperture = current?.aperture ?? aperture ?? setup.apertures.min { abs($0 - 8) < abs($1 - 8) }
        case .shutter:
            shutter = current?.shutter ?? shutter
                ?? setup.speeds.first { $0.seconds <= setup.handheldLimit } ?? setup.speeds.last
        }
        mode = newMode
    }

    @ViewBuilder
    private var hero: some View {
        if let mainPair {
            PairHero(pair: mainPair)
        } else {
            placeholder(tooBright ? "Trop de lumière pour ce film,\nmême à \(Format.aperture(setup.apertures.last ?? 0))." : "En attente d'une mesure…")
        }
    }

    /// Les trois bagues restent en place, déjà calées sur le couple affiché :
    /// changer de mode ne fait que passer de l'une à l'autre.
    private var rulers: some View {
        let main = mainPair
        return ZStack {
            layer(.advice) {
                AdviceRuler(pairs: advice, selected: main?.aperture) { pick = $0.recommended ? nil : $0.aperture }
            }
            layer(.aperture) {
                ApertureRuler(pairs: pairs, selected: main?.aperture ?? aperture ?? 0) { aperture = $0 }
            }
            layer(.shutter) {
                ShutterRuler(pairs: shutterPairs, selected: mode == .shutter ? shutter : main?.shutter ?? shutter) { shutter = $0 }
            }
        }
    }

    private func layer(_ item: MeterMode, @ViewBuilder content: () -> some View) -> some View {
        let all = MeterMode.allCases, active = item == mode
        // La bague arrive du côté de son onglet.
        let side = CGFloat((all.firstIndex(of: item)! - all.firstIndex(of: mode)!).signum())
        return content()
            .opacity(active ? 1 : 0)
            .offset(x: reduceMotion ? 0 : side * 36)
            .animation(active ? Soft.enter : Soft.leave, value: mode)
            .allowsHitTesting(item == mode)
            .accessibilityHidden(item != mode)
    }

    private var advice: [ExposurePair] {
        guard let evFilm else { return [] }
        return setup.bestPairs(ev: evFilm, keeping: pick).corrected(for: film.stock)
    }

    private func placeholder(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.callout)
            .multilineTextAlignment(.center)
            .foregroundStyle(.white.opacity(0.7))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Nombres

    /// Repère parlant pour juger une mesure d'un coup d'œil.
    static func landmark(for ev100: Double) -> LocalizedStringResource {
        switch ev100 {
        case 16...:    return "plein soleil sur neige ou sable"
        case 14..<16:  return "plein soleil"
        case 12..<14:  return "ciel couvert"
        case 10..<12:  return "ombre, ou fin de journée"
        case 7..<10:   return "intérieur très clair"
        case 4..<7:    return "intérieur éclairé"
        case 1..<4:    return "rue de nuit"
        default:       return "nuit"
        }
    }

    private func signedDecimal(_ value: Double) -> String {
        (value > 0 ? "+" : "−") + Format.decimal(abs(value))
    }
}
