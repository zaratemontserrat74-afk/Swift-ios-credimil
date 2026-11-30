import SwiftUI

/// Botones
struct PrimaryButton: View {
    let titulo: String
    var cargando = false
    var deshabilitado = false
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            ZStack {
                Text(titulo)
                    .font(.credimil(17, .bold))
                    .opacity(cargando ? 0 : 1)
                if cargando { ProgressView().tint(Tema.blanco) }
            }
            .foregroundStyle(Tema.blanco)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Tema.degradadoBoton, in: RoundedRectangle(cornerRadius: Tema.radioBoton, style: .continuous))
            .shadow(color: Tema.esmeralda.opacity(0.35), radius: 18, x: 0, y: 8)
            .opacity(deshabilitado ? 0.45 : 1)
        }
        .buttonStyle(.plain)
        .disabled(cargando || deshabilitado)
    }
}

/// Enlace de texto en menta, para fondos oscuros.
struct BotonEnlace: View {
    let titulo: String
    var prefijo: String?
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 4) {
                if let prefijo {
                    Text(prefijo).foregroundStyle(Tema.blancoSecundario)
                }
                Text(titulo).fontWeight(.bold).foregroundStyle(Tema.menta)
            }
            .font(.credimil(15, .semibold))
            .frame(maxWidth: .infinity, minHeight: 36)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
