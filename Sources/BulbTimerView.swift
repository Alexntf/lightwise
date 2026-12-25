import SwiftUI

/// Une pose à chronométrer : le temps mesuré et le film qui le corrige.
struct LongExposure: Identifiable, Equatable {
    let measured: Double
    let film: FilmStock?

    var id: Double { measured }
    var target: Double { max(1, (film?.reciprocity.corrected(measured) ?? measured).rounded()) }

    /// « 15 s », ou « ≈ 15 s » sans chiffre du fabricant.
    var targetLabel: String {
        (film?.reciprocity.estimated == true ? "≈ " : "") + Format.wholeSeconds(target)
    }
}

/// Chrono de la pose B. Fond noir et chiffres seuls : on est dans la nuit.
struct BulbTimerView: View {
    let exposure: LongExposure
    @StateObject private var timer = BulbTimer()
    @State private var seconds: Double
    @Environment(\.dismiss) private var dismiss

    init(exposure: LongExposure) {
        self.exposure = exposure
        _seconds = State(initialValue: exposure.target)
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.1)) { context in
            let phase = timer.run?.phase(at: context.date)
            VStack(spacing: 0) {
                header(running: phase != nil && phase != .done)
                Spacer()
                display(phase)
                Spacer()
                if phase == nil { stepper }
                mainButton(phase)
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .foregroundStyle(.white)
        .task { await BulbTimer.askPermission() }
        .onDisappear { timer.stop() }
    }

    private func header(running: Bool) -> some View {
        HStack {
            Text("Pose B").font(.headline)
            Spacer()
            if !running {
                Button("Terminé") { dismiss() }
                    .frame(minHeight: 44)
            }
        }
        .frame(height: 44)
    }

    private func display(_ phase: BulbRun.Phase?) -> some View {
        VStack(spacing: 14) {
            Group {
                switch phase {
                case nil:                       Text(Self.clock(seconds))
                case .getReady(let count):      Text(verbatim: "\(count)").foregroundStyle(.orange)
                case .exposing(let remaining):  Text(Self.clock(remaining.rounded(.up)))
                case .done:                     Image(systemName: "checkmark")
                }
            }
            .font(.system(size: 110, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(height: 130)

            Group {
                switch phase {
                case nil:       explanation
                case .getReady: Text("Préparez-vous").foregroundStyle(.orange)
                case .exposing: Text("Obturateur ouvert")
                case .done:     Text("Fermez l'obturateur")
                }
            }
            .font(.title3)
            .multilineTextAlignment(.center)
            .frame(minHeight: 90, alignment: .top)
        }
    }

    /// D'où vient ce temps.
    @ViewBuilder
    private var explanation: some View {
        VStack(spacing: 6) {
            Text("Mesuré : \(Format.wholeSeconds(exposure.measured))")
            if let film = exposure.film {
                if film.reciprocity.estimated {
                    Text("\(film.shortName) : \(Format.wholeSeconds(exposure.target)), estimé").foregroundStyle(.orange)
                    Text("Pour assurer, refaites la photo avec le double.").font(.footnote).foregroundStyle(.white.opacity(0.65))
                } else {
                    Text("\(film.shortName) : \(Format.wholeSeconds(exposure.target))")
                }
            } else {
                Text("Choisissez votre pellicule : au-delà de 1 s, elle demande plus de temps.")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        }
    }

    private var stepper: some View {
        HStack(spacing: 12) {
            stepButton("minus", "Moins de temps") { seconds = Self.step(seconds, up: false) }
            stepButton("plus", "Plus de temps") { seconds = Self.step(seconds, up: true) }
        }
        .padding(.bottom, 12)
    }

    private func stepButton(_ icon: String, _ label: LocalizedStringKey, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title2.weight(.semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Soft.fill, in: Soft.shape)
        }
        .buttonStyle(.soft)
        .accessibilityLabel(label)
    }

    private func mainButton(_ phase: BulbRun.Phase?) -> some View {
        let running = phase != nil && phase != .done
        return Button {
            if phase == nil { timer.start(seconds) } else { timer.stop() }
        } label: {
            Text(phase == nil ? "Démarrer" : running ? "Arrêter" : "Recommencer")
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 64)
                .background(running ? Soft.fill : .white, in: Soft.shape)
                .foregroundStyle(running ? .white : .black)
        }
        .buttonStyle(.soft)
    }

    /// Pas de 1 s, puis 5, puis 30 : assez fin pour un film, assez rapide au doigt.
    static func step(_ seconds: Double, up: Bool) -> Double {
        let size: Double = seconds < (up ? 20 : 21) ? 1 : seconds < (up ? 120 : 121) ? 5 : 30
        let next = up ? (seconds / size).rounded(.down) * size + size : (seconds / size).rounded(.up) * size - size
        return min(max(next, 1), 3600)
    }

    /// « 8 » ou « 2:05 ».
    static func clock(_ seconds: Double) -> String {
        let total = Int(seconds)
        return total < 60 ? "\(total)" : String(format: "%d:%02d", total / 60, total % 60)
    }
}
