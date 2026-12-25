import SwiftUI

/// Réglage de la correction, et détail de ce que lit la caméra.
struct CalibrationView: View {
    @ObservedObject var meter: LightMeter
    @ObservedObject var gear: GearStore
    @Binding var correction: Int
    @Environment(\.dismiss) private var dismiss
    @State private var showGear = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Guide") {
                    NavigationLink {
                        ScrollView {
                            NightGuide { value in
                                correction = value
                                dismiss()
                            }
                        }
                        .navigationTitle("Ruelle la nuit")
                    } label: {
                        Label("Mesurer une ruelle la nuit", systemImage: "moon.stars")
                    }
                }

                Section("Réglage du capteur") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(label)
                                .font(.system(size: 30, weight: .semibold, design: .rounded))
                                .monospacedDigit()
                            Spacer()
                            Button("Remettre à zéro") { meter.calibration = 0 }
                                .font(.subheadline)
                                .disabled(meter.calibration == 0)
                        }
                        Slider(value: $meter.calibration, in: -3...3, step: 1.0 / 3.0)
                        Text("À régler une fois. Positif = photos plus sombres, à l'inverse du bouton « Corr. ».")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                    NavigationLink("Comment calibrer") {
                        Form { explanations }
                            .navigationTitle("Comment calibrer")
                    }
                }

                // En dernier : utile à quelques-uns, inutile pour commencer.
                Section {
                    Toggle("Mode Pro", isOn: $gear.isOn)
                    if gear.isOn {
                        Button {
                            showGear = true
                        } label: {
                            LabeledContent("Appareil") {
                                HStack(spacing: 6) {
                                    gear.name.map { Text(verbatim: $0) } ?? Text("Choisir")
                                    Image(systemName: "chevron.right").font(.caption.weight(.semibold))
                                }
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                } footer: {
                    Text("Choisissez votre appareil et votre objectif : l'app ne propose que leurs réglages.")
                }
            }
            .sheet(isPresented: $showGear) { GearSheet(gear: gear).preferredColorScheme(.dark) }
            .navigationTitle("Réglages")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Terminé") { dismiss() }
                }
            }
        }
    }

    @ViewBuilder
    private var explanations: some View {
        Section {
            Text("En plein soleil, ombres nettes, visez une scène moyenne. La mesure doit donner IL 15 à 100 ISO, plutôt 14 en hiver. Réglez le curseur jusqu'à cette valeur.")
            Text("Sinon, comparez à un posemètre dont vous êtes sûr et reportez l'écart.")
            if let ev = meter.ev100 {
                LabeledContent("Mesure actuelle", value: String(localized: "\(Format.decimal(ev)) IL à 100 ISO"))
            }
        }

        Section("Ce que lit la caméra") {
            if let r = meter.reading {
                LabeledContent("Diaphragme", value: "f/" + Format.decimal(r.aperture, digits: 2))
                LabeledContent("Vitesse", value: shutterText(r.shutter))
                LabeledContent("Sensibilité", value: HeldReading.formatISO(Int(r.iso.rounded())))
                LabeledContent("Écart automatisme", value: String(localized: "\(signedDecimal(r.offset)) IL"))
            } else {
                Text("Pas encore de mesure.").foregroundStyle(.secondary)
            }
        }

        Section("À savoir") {
            Text("La mesure est en lumière réfléchie, comme la cellule d'un appareil photo. Une scène très claire ou très sombre trompe la mesure : visez un gris moyen, ou la paume de votre main en ajoutant 1 IL.")
        }
    }

    private var label: String {
        String(localized: "\(meter.calibration == 0 ? "0" : signedDecimal(meter.calibration)) IL")
    }

    private func shutterText(_ seconds: Double) -> String {
        seconds >= 1 ? Format.seconds(text: Format.decimal(seconds, digits: 2)) : "1/" + String(format: "%.0f", 1 / seconds)
    }

    private func signedDecimal(_ value: Double) -> String {
        let text = Format.decimal(abs(value))
        return value == 0 ? text : (value > 0 ? "+" : "−") + text
    }
}
