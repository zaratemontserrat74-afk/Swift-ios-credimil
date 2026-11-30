import SwiftUI

/// 19 · Otorgar crédito — producto
struct OtorgarProductoView: View {
    let idCliente: Int
    let productoPreseleccionado: Int?
    @Environment(Navegador.self) private var nav
    @Environment(DatosViewModel.self) private var datos

    @State private var seleccion: Int?
    @State private var cliente: Cliente?
    @State private var cargando = false
    @State private var error: String?

    private var productoElegido: Producto? { seleccion.flatMap { datos.producto($0) } }
    /// Si se entró desde el detalle del cliente, no hay paso 1.
    private var vieneDelPaso1: Bool {
        nav.ruta.contains { if case .otorgarCliente = $0 { return true } else { return false } }
    }

    var body: some View {
        PantallaCredimil(titulo: "Elige un producto", subtitulo: "Selecciona las condiciones del crédito.") {
            VStack(alignment: .leading, spacing: 4) {
                BarraRegreso(titulo: vieneDelPaso1 ? "Elige un cliente" : "Cliente")
                if vieneDelPaso1 { IndicadorPaso(paso: 2, total: 2) }
            }
        } contenido: {
            VStack(spacing: 16) {
                CardView {
                    HStack(spacing: 12) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(Tema.verde)
                        VStack(alignment: .leading, spacing: 2) {
                            TextoPrincipal(texto: cliente?.nombreCompleto ?? "Cliente")
                            TextoSecundario(texto: Formatos.idCliente(idCliente))
                        }
                    }
                    .padding(16)
                }

                ContenidoCargable(estado: datos.estadoProductos, reintentar: { Task { await datos.cargarProductos(forzar: true) } }) {
                    if datos.productos.isEmpty {
                        VistaVacia(icono: "shippingbox", titulo: "Aún no hay productos",
                                    mensaje: "Registra un producto en la pestaña Productos.")
                    } else {
                        Seccion("Producto", nota: productoElegido.map {
                            "Total a pagar: \(Formatos.monedaMXN($0.totalAPagar))\n\($0.plazo) pagos semanales de \(Formatos.moneda($0.pagoSemanal))."
                        }) {
                            CardView {
                                ForEach(Array(datos.productos.enumerated()), id: \.element.id) { i, p in
                                    if i > 0 { SeparadorFila() }
                                    FilaOpcion(seleccionada: seleccion == p.idProducto, accion: { seleccion = p.idProducto }) {
                                        Text(Formatos.monedaMXN(p.monto))
                                            .font(.credimil(18, .bold))
                                            .foregroundStyle(Tema.texto)
                                        TextoSecundario(texto: "\(Formatos.semanas(p.plazo)) · \(Formatos.moneda(p.pagoSemanal)) semanales")
                                    }
                                }
                            }
                        }
                    }
                }

                if let error {
                    AvisoError(titulo: "No pudimos otorgar el crédito", mensajes: [error])
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Otorgar crédito", cargando: cargando, deshabilitado: productoElegido == nil) {
                Task { await otorgar() }
            }
        }
        .task {
            if seleccion == nil { seleccion = productoPreseleccionado }
            async let p: Void = datos.cargarProductos()
            async let c: Void = datos.cargarClientes()
            _ = await (p, c)
            if cliente == nil {
                cliente = datos.cliente(idCliente)
                if cliente == nil { cliente = try? await CredimilService.shared.cliente(idCliente) }
            }
        }
    }

    private func otorgar() async {
        guard let producto = productoElegido else { return }
        error = nil
        cargando = true
        defer { cargando = false }
        do {
            let id = try await CredimilService.shared.otorgarCredito(cliente: idCliente, producto: producto.idProducto)
            await datos.cargarCreditos(forzar: true)
            nav.terminarOtorgamiento(con: .creditoOtorgado(
                CreditoOtorgado(idCredito: id,
                                cliente: cliente?.nombreCompleto ?? Formatos.idCliente(idCliente),
                                producto: producto,
                                fecha: Date())))
        } catch {
            self.error = error.localizedDescription
        }
    }
}
