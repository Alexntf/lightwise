import SwiftUI

extension HeldReading {
    /// Vert = conseillé, blanc = choisi, rouge = mal exposé. Comme dans l'app.
    func color(for choice: Choice) -> Color {
        if choice.overexposed == true { return .red }
        return choice.highlighted && chosenAperture == nil && chosenShutter == nil ? .green : .white
    }
}

/// Les 3 couples côte à côte, dans l'ordre des diaphragmes.
struct ChoicesRow: View {
    let reading: HeldReading
    var shutterSize: CGFloat = 28

    var body: some View {
        HStack(spacing: 8) {
            ForEach(reading.choices, id: \.self) { choice in
                VStack(spacing: 1) {
                    Text(choice.aperture)
                        .font(.system(size: shutterSize * 0.62, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                    Text(choice.shutter)
                        .font(.system(size: shutterSize, weight: .semibold, design: .rounded))
                        .foregroundStyle(reading.color(for: choice))
                }
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .padding(.horizontal, 6)
                .background(choice.highlighted ? reading.color(for: choice).opacity(0.22) : Color.white.opacity(0.07),
                            in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

/// Carte de l'écran verrouillé.
struct LockScreenCard: View {
    let reading: HeldReading
    let isStale: Bool

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(reading.settingsLabel)
                Spacer()
                if isStale {
                    Text("Mesure ancienne").foregroundStyle(.orange)
                }
                Text("Figé à \(reading.measuredAt, style: .time)")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.white.opacity(0.7))
            ChoicesRow(reading: reading)
                .opacity(isStale ? 0.5 : 1)
        }
        .padding(14)
    }
}
