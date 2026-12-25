import SwiftUI

/// La forme de la photo sur l'aperçu. Elle ne dit pas ce que l'objectif verra.
struct PhotoFormatFrame: View {
    let format: PhotoFormat

    var body: some View {
        GeometryReader { geo in
            if let ratio = format.ratio {
                let room = CGSize(width: geo.size.width - 16, height: geo.size.height - 16)
                let width = min(room.width, room.height * ratio)
                let frame = CGRect(x: (geo.size.width - width) / 2, y: (geo.size.height - width / ratio) / 2,
                                   width: width, height: width / ratio)
                Path { path in
                    path.addRect(CGRect(origin: .zero, size: geo.size))
                    path.addRect(frame)
                }
                .fill(.black.opacity(0.45), style: FillStyle(eoFill: true))
                Path { $0.addRect(frame) }.stroke(.white.opacity(0.8), lineWidth: 1)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Un appui passe au cadre suivant.
struct PhotoFormatButton: View {
    @Binding var format: PhotoFormat

    var body: some View {
        Button {
            format = format.next
        } label: {
            HStack(spacing: 5) {
                switch format {
                case .none:        Text("Normal")
                case .landscape35: Image(systemName: "rectangle"); Text(verbatim: "35 mm")
                case .portrait35:  Image(systemName: "rectangle.portrait"); Text(verbatim: "35 mm")
                case .square120:   Image(systemName: "square"); Text(verbatim: "120")
                }
            }
            .font(.caption2.weight(.medium))
            .padding(.horizontal, 10)
            .frame(height: 30)
            .background(.black.opacity(0.5), in: Capsule())
            .foregroundStyle(.white)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.soft)
        .accessibilityHint("Change le cadre")
    }
}
