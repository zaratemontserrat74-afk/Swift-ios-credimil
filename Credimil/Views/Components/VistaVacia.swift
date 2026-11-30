import SwiftUI

/// Mensaje centrado para listas vacías o errores de carga, sobre fondo oscuro.
struct VistaVacia: View {
    let icono: String
    let titulo: String
    var mensaje: String?
    var boton: String?
    var accion: (() -> Void)?

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icono)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(Tema.menta)
                .padding(.bottom, 4)
            Text(titulo)
                .font(.credimil(17, .bold))
                .foregroundStyle(Tema.blanco)
            if let mensaje {
                Text(mensaje)
                    .font(.credimil(14))
                    .foregroundStyle(Tema.blancoSecundario)
                    .multilineTextAlignment(.center)
            }
            if let boton, let accion {
                Button(boton, action: accion)
                    .font(.credimil(15, .bold))
                    .foregroundStyle(Tema.menta)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
    }
}

struct EstadoCargando: View {
    var body: some View {
        ProgressView()
            .tint(Tema.blanco)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 48)
    }
}

/// Muestra carga, error o contenido según el estado.
struct ContenidoCargable<Contenido: View>: View {
    let estado: EstadoCarga
    let reintentar: () -> Void
    let contenido: Contenido

    init(estado: EstadoCarga, reintentar: @escaping () -> Void, @ViewBuilder contenido: () -> Contenido) {
        self.estado = estado
        self.reintentar = reintentar
        self.contenido = contenido()
    }

    var body: some View {
        switch estado {
        case .inactivo, .cargando:
            EstadoCargando()
        case .error(let mensaje):
            VistaVacia(icono: "wifi.exclamationmark", titulo: "No pudimos cargar la información",
                        mensaje: mensaje, boton: "Reintentar", accion: reintentar)
        case .listo:
            contenido
        }
    }
}
