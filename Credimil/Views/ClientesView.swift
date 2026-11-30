import SwiftUI

/// 08 · Lista de clientes (pestaña Clientes).
struct ClientesView: View {
    enum Orden: String, CaseIterable, Identifiable {
        case recientes = "Recientes"
        case alfabetico = "A–Z"
        var id: String { rawValue }
    }

    @Environment(DatosViewModel.self) private var datos
    @Environment(Navegador.self) private var nav

    @State private var orden: Orden = .recientes
    @State private var mostrarRegistro = false

    private var clientesOrdenados: [Cliente] {
        switch orden {
        case .recientes:
            return datos.clientes.sorted { $0.idCliente > $1.idCliente }
        case .alfabetico:
            return datos.clientes.sorted {
                $0.nombreCompleto.localizedCaseInsensitiveCompare($1.nombreCompleto) == .orderedAscending
            }
        }
    }

    var body: some View {
        PantallaCredimil(titulo: "Clientes", subtitulo: subtitulo) {
            BarraMarca {
                AccionesRaiz(etiquetaAgregar: "Registrar cliente") { mostrarRegistro = true }
            }
        } contenido: {
            ContenidoCargable(estado: datos.estadoClientes, reintentar: recargar) {
                if datos.clientes.isEmpty {
                    VistaVacia(icono: "person.2", titulo: "Aún no hay clientes",
                               mensaje: "Registra a tu primer cliente para otorgarle un crédito.")
                } else {
                    VStack(spacing: 20) {
                        AvisoSinConexion(visible: datos.sinConexion)

                        Picker("Ordenar", selection: $orden) {
                            ForEach(Orden.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)

                        Seccion("Clientes registrados", nota: "Consulta sus datos y el historial de créditos.") {
                            CardView {
                                ForEach(Array(clientesOrdenados.enumerated()), id: \.element.id) { i, cliente in
                                    if i > 0 { SeparadorFila() }
                                    FilaNavegable(accion: { nav.ir(.cliente(cliente.idCliente)) }) {
                                        TextoPrincipal(texto: cliente.nombreCompleto)
                                        TextoSecundario(texto: cliente.curp ?? "Sin CURP")
                                        TextoSecundario(texto: Formatos.idCliente(cliente.idCliente))
                                    }
                                }
                            }
                        }
                    }
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Registrar cliente") { mostrarRegistro = true }
        }
        .task { await datos.cargarClientes() }
        .refreshable { await datos.cargarClientes(forzar: true) }
        // Flujo modal: hoja para agregar un nuevo cliente.
        .sheet(isPresented: $mostrarRegistro) {
            RegistrarClienteView { cliente in
                mostrarRegistro = false
                nav.ir(.clienteRegistrado(cliente))
            }
            .environment(datos)
            .presentationDragIndicator(.visible)
        }
    }

    private var subtitulo: String {
        let n = datos.clientes.count
        return n == 1 ? "1 cliente registrado" : "\(n) clientes registrados"
    }

    private func recargar() { Task { await datos.cargarClientes(forzar: true) } }
}

#if DEBUG
#Preview("Clientes con datos de prueba") {
    NavigationStack { ClientesView() }
        .environment(DatosViewModel.deMuestra())
        .environment(Navegador())
        .environment(SesionViewModel())
        .preferredColorScheme(.dark)
}
#endif
