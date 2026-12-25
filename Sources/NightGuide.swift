import SwiftUI

/// Mesurer une ruelle éclairée par un seul lampadaire.
struct NightGuide: View {
    /// Applique la correction conseillée et ferme les feuilles.
    let onApply: (Int) -> Void

    private let steps: [(LocalizedStringResource, LocalizedStringResource)] = [
        ("Visez le sol éclairé, pas la lampe", "À quelques pas du lampadaire : ni juste dessous, ni dans l'ombre."),
        ("Approchez-vous", "Le sol doit remplir l'image, sans la lampe ni votre ombre."),
        ("Touchez cette zone, puis « Figer »", "La mesure ne bouge plus, même si vous reculez."),
        ("Choisissez la correction", "La neige est blanche : sans +1, elle sortirait grise."),
        ("Revenez à votre place et cadrez", "Souvent plus lent que 1/30 : trépied, ou appareil posé."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 14) {
                    Text(verbatim: "\(index + 1)")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.14), in: Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text(step.0).font(.headline)
                        Text(step.1).font(.subheadline).foregroundStyle(.white.opacity(0.65))
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
            HStack(spacing: 10) {
                choice("Neige", 1)
                choice("Sol ou mur", 0)
            }
            .padding(.top, 4)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
    }

    private func choice(_ title: LocalizedStringResource, _ value: Int) -> some View {
        Button {
            onApply(value)
        } label: {
            VStack(spacing: 2) {
                Text(HeldReading.formatCorrection(value))
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                Text(title).font(.subheadline.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.soft)
        .accessibilityLabel("\(String(localized: title)), correction \(String(value))")
    }
}
