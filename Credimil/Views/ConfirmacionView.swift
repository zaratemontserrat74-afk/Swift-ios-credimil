import SwiftUI

/// Pantalla de éxito reutilizable (04, 21, 22, 23 y producto registrado).
struct ConfirmacionView: View {
    let titulo: String
    let mensaje: String
    let filas: [(String, String)]
    var nota: String?
    let boton: String
    let accion: () -> Void

    @State private var aparecio = false

    var body: some View {
        ZStack {
            FondoCredimil()
            ScrollView {
                VStack(spacing: 0) {
                    Marca()
                        .padding(.top, 24)

                    ZStack {
                        Circle()
                            .fill(Tema.esmeralda.opacity(0.18))
                            .frame(width: 104, height: 104)
                        Circle()
                            .fill(Tema.degradadoBoton)
                            .frame(width: 76, height: 76)
                            .shadow(color: Tema.esmeralda.opacity(0.5), radius: 24, y: 10)
                        Image(systemName: "checkmark")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(Tema.blanco)
                    }
                    .scaleEffect(aparecio ? 1 : 0.6)
                    .opacity(aparecio ? 1 : 0)
                    .padding(.top, 36)
                    .accessibilityHidden(true)

                    Text(titulo)
                        .font(.credimil(28, .extrabold))
                        .tracking(-0.6)
                        .foregroundStyle(Tema.blanco)
                        .multilineTextAlignment(.center)
                        .padding(.top, 24)

                    Text(mensaje)
                        .font(.credimil(15))
                        .foregroundStyle(Tema.blancoSecundario)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)

                    CardView {
                        ForEach(Array(filas.enumerated()), id: \.offset) { indice, fila in
                            if indice > 0 { SeparadorFila() }
                            FilaDato(etiqueta: fila.0, valor: fila.1)
                        }
                    }
                    .padding(.top, 28)

                    if let nota {
                        Text(nota)
                            .font(.credimil(13))
                            .foregroundStyle(Tema.blancoTenue)
                            .padding(.top, 14)
                    }
                }
                .padding(.horizontal, Tema.margen)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(titulo: boton, accion: accion)
                    .padding(.horizontal, Tema.margen)
                    .padding(.vertical, 10)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { aparecio = true }
        }
    }
}

#Preview {
    ConfirmacionView(titulo: "Pago registrado",
                     mensaje: "El pago se registró correctamente\nen el crédito CR-00081.",
                     filas: [("ID de pago", "PAG-00041"), ("Monto", "$500.00 MXN")],
                     nota: "María Hernández López",
                     boton: "Volver al crédito") {}
        .preferredColorScheme(.dark)
}
