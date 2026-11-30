import SwiftUI

/// Aviso cuando la API no responde y se muestran los datos guardados con SwiftData.
struct AvisoSinConexion: View {
    let visible: Bool

    var body: some View {
        if visible {
            HStack(spacing: 10) {
                Image(systemName: "icloud.slash")
                    .font(.system(size: 15, weight: .semibold))
                Text("Sin conexión. Mostrando los datos guardados en este iPhone.")
                    .font(.credimil(13, .medium))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(Tema.blanco)
            .padding(12)
            .estiloVidrio()
        }
    }
}
