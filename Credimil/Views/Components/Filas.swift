import SwiftUI

/// Fila tocable con flecha › al final.
struct FilaNavegable<Contenido: View>: View {
    let accion: () -> Void
    let contenido: Contenido

    init(accion: @escaping () -> Void, @ViewBuilder contenido: () -> Contenido) {
        self.accion = accion
        self.contenido = contenido()
    }

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) { contenido }
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Tema.placeholder)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Fila seleccionable con círculo de opción.
struct FilaOpcion<Contenido: View>: View {
    let seleccionada: Bool
    let accion: () -> Void
    let contenido: Contenido

    init(seleccionada: Bool, accion: @escaping () -> Void, @ViewBuilder contenido: () -> Contenido) {
        self.seleccionada = seleccionada
        self.accion = accion
        self.contenido = contenido()
    }

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) { contenido }
                    .frame(maxWidth: .infinity, alignment: .leading)
                ZStack {
                    Circle()
                        .strokeBorder(seleccionada ? Tema.verde : Tema.bordeOpcion, lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if seleccionada {
                        Circle().fill(Tema.verde).frame(width: 11, height: 11)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(seleccionada ? .isSelected : [])
    }
}

/// Textos estándar dentro de tarjetas.
struct TextoPrincipal: View {
    let texto: String
    var tamano: CGFloat = 16
    var body: some View {
        Text(texto).font(.credimil(tamano, .semibold)).foregroundStyle(Tema.texto)
    }
}

struct TextoSecundario: View {
    let texto: String
    var body: some View {
        Text(texto).font(.credimil(13)).foregroundStyle(Tema.textoSecundario)
    }
}
