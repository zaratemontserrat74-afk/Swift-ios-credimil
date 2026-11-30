import SwiftUI

/// Tarjetas y filas
struct CardView<Contenido: View>: View {
    let contenido: Contenido

    init(@ViewBuilder contenido: () -> Contenido) {
        self.contenido = contenido()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { contenido }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.tarjeta, in: RoundedRectangle(cornerRadius: Tema.radioTarjeta, style: .continuous))
            .shadow(color: Tema.azulNoche.opacity(0.35), radius: 22, x: 0, y: 10)
    }
}

struct SeparadorFila: View {
    var body: some View {
        Rectangle()
            .fill(Tema.separador)
            .frame(height: 1)
            .padding(.leading, 16)
    }
}

/// Etiqueta a la izquierda, valor a la derecha.
struct FilaDato: View {
    let etiqueta: String
    let valor: String
    var destacado = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(etiqueta)
                .font(.credimil(14))
                .foregroundStyle(Tema.textoSecundario)
            Spacer(minLength: 8)
            Text(valor)
                .font(.credimil(destacado ? 17 : 14, destacado ? .bold : .semibold))
                .foregroundStyle(Tema.texto)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }
}

/// Tarjeta translúcida para resúmenes sobre el fondo oscuro (saldo, total, monto).
struct EstiloVidrio: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Tema.blanco.opacity(0.08), in: RoundedRectangle(cornerRadius: Tema.radioTarjeta, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Tema.radioTarjeta, style: .continuous)
                .strokeBorder(Tema.blanco.opacity(0.14), lineWidth: 1))
    }
}

extension View {
    func estiloVidrio() -> some View { modifier(EstiloVidrio()) }
}
