import SwiftUI

// MARK: - Estructura de pantalla

/// Estructura común: barra superior, título, contenido desplazable y zona inferior fija.
struct PantallaCredimil<Barra: View, Contenido: View, Inferior: View>: View {
    let titulo: String
    let subtitulo: String?
    let barra: Barra
    let contenido: Contenido
    let inferior: Inferior

    init(titulo: String,
         subtitulo: String? = nil,
         @ViewBuilder barra: () -> Barra,
         @ViewBuilder contenido: () -> Contenido,
         @ViewBuilder inferior: () -> Inferior) {
        self.titulo = titulo
        self.subtitulo = subtitulo
        self.barra = barra()
        self.contenido = contenido()
        self.inferior = inferior()
    }

    var body: some View {
        ZStack {
            FondoCredimil()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    barra
                        .padding(.top, 8)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(titulo)
                            .font(.credimil(30, .extrabold))
                            .tracking(-0.6)
                            .foregroundStyle(Tema.blanco)
                            .fixedSize(horizontal: false, vertical: true)
                        if let subtitulo {
                            Text(subtitulo)
                                .font(.credimil(16))
                                .foregroundStyle(Tema.blancoSecundario)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, 22)

                    contenido
                        .padding(.top, 28)
                }
                .padding(.horizontal, Tema.margen)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                inferior
                    .padding(.horizontal, Tema.margen)
                    .padding(.top, 8)
                    .padding(.bottom, 10)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

extension PantallaCredimil where Inferior == EmptyView {
    init(titulo: String,
         subtitulo: String? = nil,
         @ViewBuilder barra: () -> Barra,
         @ViewBuilder contenido: () -> Contenido) {
        self.init(titulo: titulo, subtitulo: subtitulo, barra: barra, contenido: contenido, inferior: { EmptyView() })
    }
}
