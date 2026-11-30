import SwiftUI

struct AvisoError: View {
    let titulo: String
    var mensajes: [String] = []

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 16, weight: .semibold))
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 4) {
                Text(titulo).font(.credimil(14, .bold))
                ForEach(mensajes, id: \.self) { Text($0).font(.credimil(13)) }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Tema.error)
        .padding(14)
        .background(
            // Blanco con un velo rojo: se lee bien sobre el fondo oscuro.
            RoundedRectangle(cornerRadius: Tema.radioAviso, style: .continuous)
                .fill(Tema.blanco)
                .overlay(RoundedRectangle(cornerRadius: Tema.radioAviso, style: .continuous).fill(Tema.fondoError))
        )
        .accessibilityElement(children: .combine)
    }
}
