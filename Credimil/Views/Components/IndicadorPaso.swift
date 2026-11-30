import SwiftUI

// MARK: - Indicadores y avisos

/// "PASO 1 DE 2" con barras.
struct IndicadorPaso: View {
    let paso: Int
    let total: Int

    var body: some View {
        HStack {
            Text("PASO \(paso) DE \(total)")
                .font(.credimil(12, .semibold))
                .tracking(0.6)
                .foregroundStyle(Tema.blancoTenue)
            Spacer()
            HStack(spacing: 6) {
                ForEach(1...total, id: \.self) { i in
                    Capsule()
                        .fill(i <= paso ? Tema.menta : Tema.blanco.opacity(0.25))
                        .frame(width: 22, height: 4)
                }
            }
        }
        .padding(.top, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Paso \(paso) de \(total)")
    }
}
