import SwiftUI

// MARK: - Textos de apoyo

/// Encabezado de sección en mayúsculas, sobre fondo oscuro.
struct EncabezadoSeccion: View {
    let titulo: String

    var body: some View {
        Text(titulo.uppercased())
            .font(.credimil(12, .semibold))
            .tracking(0.6)
            .foregroundStyle(Tema.blancoTenue)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 4)
    }
}

/// Nota pequeña debajo de una tarjeta, sobre fondo oscuro.
struct NotaAyuda: View {
    let texto: String

    var body: some View {
        Text(texto)
            .font(.credimil(13))
            .foregroundStyle(Tema.blancoTenue)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 4)
    }
}

/// Sección: encabezado + contenido + nota opcional.
struct Seccion<Contenido: View>: View {
    let titulo: String?
    var nota: String?
    let contenido: Contenido

    init(_ titulo: String? = nil, nota: String? = nil, @ViewBuilder contenido: () -> Contenido) {
        self.titulo = titulo
        self.nota = nota
        self.contenido = contenido()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let titulo { EncabezadoSeccion(titulo: titulo) }
            contenido
            if let nota { NotaAyuda(texto: nota) }
        }
    }
}
