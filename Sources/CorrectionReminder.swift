import SwiftUI

/// Une correction prévue pour une scène ne doit pas servir à la suivante.
enum CorrectionReminder {
    static let delay: TimeInterval = 5 * 60

    static func isDue(correction: Int, leftAt: Date?, now: Date = .now) -> Bool {
        guard correction != 0, let leftAt else { return false }
        return now.timeIntervalSince(leftAt) >= delay
    }
}

struct CorrectionReminderView: View {
    let correction: Int
    let onReset: () -> Void
    let onKeep: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text("Correction \(HeldReading.formatCorrection(correction)) encore active")
                .foregroundStyle(.orange)
            Spacer(minLength: 0)
            button("Garder", .white.opacity(0.2), .white, onKeep)
            button("Remettre à 0", .orange, .black, onReset)
        }
        .font(.footnote.weight(.semibold))
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.leading, 12)
        .padding(.trailing, 4)
        .background(.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 14))
    }

    private func button(_ title: LocalizedStringResource, _ fill: Color, _ text: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, 10)
                .frame(height: 34)
                .background(fill, in: Capsule())
                .foregroundStyle(text)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.soft)
    }
}
