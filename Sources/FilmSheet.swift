import SwiftUI

/// ISO et pellicule au même endroit. L'ISO d'abord : un appui suffit.
struct FilmSheet: View {
    @ObservedObject var film: FilmStore
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        NavigationStack {
            List {
                Section("ISO de la pellicule") {
                    isoGrid
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                Section {
                    row(nil)
                } header: {
                    Text("Pellicule")
                } footer: {
                    Text("Elle règle l'ISO et corrige les poses de plus de 1 s.")
                }
                ForEach(FilmStock.brands, id: \.self) { brand in
                    Section {
                        ForEach(FilmStock.all.filter { $0.brand == brand }) { row($0) }
                    } header: {
                        Text(verbatim: brand)
                    }
                }
            }
            .navigationTitle("Pellicule et ISO")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Terminé") { dismiss() } }
            }
        }
    }

    private var isoGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Film.speeds, id: \.self) { speed in
                let selected = speed == film.iso
                Button {
                    film.iso = speed
                    dismiss()
                } label: {
                    Text(verbatim: "\(speed)")
                        .font(.system(size: 20, weight: selected ? .bold : .medium, design: .rounded))
                        .monospacedDigit()
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(selected ? Color.white : Color.white.opacity(0.12),
                                    in: RoundedRectangle(cornerRadius: 13))
                        .foregroundStyle(selected ? .black : .white)
                }
                .buttonStyle(.soft)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    private func row(_ stock: FilmStock?) -> some View {
        let selected = stock == film.stock
        return Button {
            film.load(stock)
            dismiss()
        } label: {
            HStack {
                if let stock { Text(verbatim: stock.name) } else { Text("Sans pellicule précise") }
                Spacer()
                if selected { Image(systemName: "checkmark").fontWeight(.semibold) }
            }
            .contentShape(Rectangle())
        }
        .foregroundStyle(.white)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
