import SwiftUI

/// Correction d'exposition, au sens des photographes : + éclaircit la photo.
struct CorrectionSheet: View {
    @Binding var correction: Int
    @Environment(\.dismiss) private var dismiss
    @State private var showGuide = false

    static let height: CGFloat = 320

    var body: some View {
        VStack(spacing: 18) {
            Text("Correction d'exposition")
                .font(.headline)
            HStack(spacing: 10) {
                ForEach(-2...2, id: \.self) { value in
                    let selected = value == correction
                    Button {
                        correction = value
                        dismiss()
                    } label: {
                        Text(HeldReading.formatCorrection(value))
                            .font(.system(size: 22, weight: selected ? .bold : .medium, design: .rounded))
                            .monospacedDigit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(selected ? Color.white : Color.white.opacity(0.12),
                                        in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(selected ? .black : .white)
                    }
                    .buttonStyle(.soft)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            HStack(alignment: .top, spacing: 16) {
                hint("Photo plus sombre", "Fond noir, sujet sombre, ambiance de nuit.", .leading)
                hint("Photo plus claire", "Neige, contre-jour, néons dans le cadre.", .trailing)
            }
            Button {
                showGuide = true
            } label: {
                Label("Mesurer une ruelle la nuit", systemImage: "moon.stars")
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.soft)
        }
        .sheet(isPresented: $showGuide) {
            ScrollView {
                Text("Ruelle la nuit")
                    .font(.title2.bold())
                    .padding(.top, 28)
                NightGuide { value in
                    correction = value
                    showGuide = false
                    dismiss()
                }
            }
            .presentationDragIndicator(.visible)
            .preferredColorScheme(.dark)
        }
        .padding(.horizontal, 16)
        .padding(.top, 26)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func hint(_ title: LocalizedStringResource, _ text: LocalizedStringResource, _ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 3) {
            Text(title).font(.subheadline.weight(.semibold))
            Text(text).font(.caption).foregroundStyle(.white.opacity(0.65))
        }
        .multilineTextAlignment(side == .leading ? .leading : .trailing)
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: side, vertical: .top))
    }
}
