import SwiftUI

// MARK: - Barras superiores

/// "Credimil" a la izquierda y acciones a la derecha (pantallas raíz de cada pestaña).
struct BarraMarca<Acciones: View>: View {
    let acciones: Acciones

    init(@ViewBuilder acciones: () -> Acciones) {
        self.acciones = acciones()
    }

    var body: some View {
        HStack {
            Marca()
            Spacer()
            HStack(spacing: 4) { acciones }
        }
        .frame(minHeight: 44)
    }
}

extension BarraMarca where Acciones == EmptyView {
    init() { self.init(acciones: { EmptyView() }) }
}

/// "‹ Clientes"
struct BarraRegreso: View {
    let titulo: String
    var accion: (() -> Void)?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            if let accion { accion() } else { dismiss() }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                Text(titulo)
                    .font(.credimil(16, .medium))
            }
            .foregroundStyle(Tema.blanco)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Regresar a \(titulo)")
    }
}

/// Botón de ícono blanco de 44×44 para las barras superiores.
struct BotonIcono: View {
    let sistema: String
    let etiqueta: String
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Image(systemName: sistema)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Tema.blanco)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(etiqueta)
    }
}

/// Logotipo: ícono + nombre.
struct Marca: View {
    var body: some View {
        HStack(spacing: 8) {
            Image("LogoIcono")
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)
            Text("Credimil")
                .font(.credimil(18, .extrabold))
                .tracking(-0.3)
                .foregroundStyle(Tema.blanco)
        }
    }
}

/// "Cancelar" para cerrar una hoja modal.
struct BarraCerrar: View {
    var titulo = "Cancelar"
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Spacer()
            Button(titulo) { dismiss() }
                .font(.credimil(16, .semibold))
                .foregroundStyle(Tema.esmeralda)
                .frame(minHeight: 44)
        }
    }
}
