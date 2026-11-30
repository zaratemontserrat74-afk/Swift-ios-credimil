import SwiftUI

/// 09 · Detalle de cliente
struct DetalleClienteView: View {
    let idCliente: Int
    @Environment(Navegador.self) private var nav
    @Environment(DatosViewModel.self) private var datos

    @State private var cliente: Cliente?
    @State private var creditos: [Credito] = []
    @State private var estado: EstadoCarga = .inactivo

    var body: some View {
        PantallaCredimil(titulo: cliente?.nombreCorto ?? "Cliente", subtitulo: Formatos.idCliente(idCliente)) {
            BarraRegreso(titulo: "Clientes")
        } contenido: {
            ContenidoCargable(estado: estado, reintentar: { Task { await cargar() } }) {
                if let cliente {
                    VStack(spacing: 24) {
                        Seccion("Información del cliente") {
                            CardView {
                                FilaDato(etiqueta: "ID de cliente", valor: Formatos.idCliente(cliente.idCliente))
                                SeparadorFila()
                                FilaDato(etiqueta: "Nombre", valor: cliente.nombre ?? "—")
                                SeparadorFila()
                                FilaDato(etiqueta: "Primer apellido", valor: cliente.primerApellido ?? "—")
                                SeparadorFila()
                                FilaDato(etiqueta: "Segundo apellido", valor: cliente.segundoApellido ?? "—")
                                SeparadorFila()
                                FilaDato(etiqueta: "CURP", valor: cliente.curp ?? "—")
                                SeparadorFila()
                                FilaDato(etiqueta: "Fecha de registro", valor: Formatos.fecha(desdeAPI: cliente.fechaRegistro))
                            }
                        }

                        Seccion("Sus créditos · \(creditos.count)") {
                            if creditos.isEmpty {
                                CardView {
                                    Text("Este cliente aún no tiene créditos.")
                                        .font(.credimil(14))
                                        .foregroundStyle(Tema.textoSecundario)
                                        .padding(16)
                                }
                            } else {
                                CardView {
                                    ForEach(Array(creditos.enumerated()), id: \.element.id) { i, credito in
                                        if i > 0 { SeparadorFila() }
                                        FilaNavegable(accion: { nav.ir(.credito(credito.idCredito)) }) {
                                            TextoPrincipal(texto: Formatos.idCredito(credito.idCredito))
                                            HStack {
                                                Text(Formatos.monedaMXN(credito.monto))
                                                    .font(.credimil(15, .bold))
                                                    .foregroundStyle(Tema.texto)
                                                Spacer()
                                                TextoSecundario(texto: Formatos.fecha(desdeAPI: credito.fechaRegistro))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Otorgar crédito", deshabilitado: cliente == nil) {
                nav.ir(.otorgarProducto(idCliente: idCliente, productoPreseleccionado: nil))
            }
        }
        .task { await cargar() }
        .refreshable { await cargar() }
    }

    private func cargar() async {
        if cliente == nil { estado = .cargando }
        do {
            async let c = CredimilService.shared.cliente(idCliente)
            async let cr = CredimilService.shared.creditos(deCliente: idCliente)
            cliente = try await c
            creditos = try await cr.sorted { $0.idCredito > $1.idCredito }
            estado = .listo
        } catch {
            if let local = datos.cliente(idCliente) {
                cliente = local
                estado = .listo
            } else {
                estado = .error(error.localizedDescription)
            }
        }
    }
}
