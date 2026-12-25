import SwiftUI

/// Une raison, puis ce qu'un appui change.
struct ActionNotice: View {
    let reason: String
    let action: String
    let icon: String

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(reason)
                    .foregroundStyle(.white)
                Text(action)
                    .fontWeight(.semibold)
                    .foregroundStyle(.orange)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.orange)
        }
        .font(.footnote)
        .padding(.horizontal, 14)
        .frame(minHeight: 50)
        .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 14))
        .contentShape(Rectangle())
    }
}
