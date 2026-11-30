import SwiftUI

/// 18 · Otorgar crédito — cliente
struct OtorgarClienteView: View {
    let productoPreseleccionado: Int?
    @Environment(Navegador.self) private var nav
    @Environment(DatosViewModel.self) private var datos
    @State private var seleccion: Int?

    var body: some View {
        PantallaCredimil(titulo: "Elige un cliente", subtitulo: "Selecciona a quién otorgar el crédito.") {
            VStack(alignment: .leading, spacing: 4) {
                BarraRegreso(titulo: productoPreseleccionado == nil ? "Créditos" : "Producto")
                IndicadorPaso(paso: 1, total: 2)
            }
        } contenido: {
            ContenidoCargable(estado: datos.estadoClientes, reintentar: { Task { await datos.cargarClientes(forzar: true) } }) {
                if datos.clientes.isEmpty {
                    VistaVacia(icono: "person.2", titulo: "Aún no hay clientes",
                                mensaje: "Registra un cliente en la pestaña Clientes.")
                } else {
                    Seccion("Cliente",
                            nota: seleccion.flatMap { datos.cliente($0) }.map { "Cliente seleccionado: \($0.nombreCompleto)." }) {
                        CardView {
                            ForEach(Array(datos.clientes.enumerated()), id: \.element.id) { i, c in
                                if i > 0 { SeparadorFila() }
                                FilaOpcion(seleccionada: seleccion == c.idCliente, accion: { seleccion = c.idCliente }) {
                                    TextoPrincipal(texto: c.nombreCompleto)
                                    TextoSecundario(texto: c.curp ?? "Sin CURP")
                                    TextoSecundario(texto: Formatos.idCliente(c.idCliente))
                                }
                            }
                        }
                    }
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Continuar", deshabilitado: seleccion == nil) {
                if let seleccion {
                    nav.ir(.otorgarProducto(idCliente: seleccion, productoPreseleccionado: productoPreseleccionado))
                }
            }
        }
        .task { await datos.cargarClientes() }
    }
}
