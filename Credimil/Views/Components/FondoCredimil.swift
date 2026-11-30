import SwiftUI

// MARK: - Fondo

/// Degradado oscuro con brillo verde arriba a la derecha.
struct FondoCredimil: View {
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Tema.degradadoFondo
            Circle()
                .fill(Tema.esmeralda.opacity(0.35))
                .frame(width: 280, height: 280)
                .blur(radius: 90)
                .offset(x: 110, y: -130)
        }
        .ignoresSafeArea()
    }
}
