import SwiftUI

/// 17 · Detalle de crédito
struct DetalleCreditoView: View {
    let idCredito: Int
    @Environment(Navegador.self) private var nav
    @Environment(DatosViewModel.self) private var datos

    @State private var credito: Credito?
    @State private var cliente: Cliente?
    @State private var producto: Producto?
    @State private var pagos: [Pago] = []
    @State private var estado: EstadoCarga = .inactivo

    private var totalAPagar: Double {
        if let producto { return producto.pagoSemanal * Double(credito?.plazo ?? producto.plazo) }
        return credito?.monto ?? 0
    }
    private var pagado: Double { pagos.reduce(0) { $0 + $1.monto } }
    private var saldo: Double { max(totalAPagar - pagado, 0) }
    private var progreso: Double { totalAPagar > 0 ? min(pagado / totalAPagar, 1) : 0 }
    private var nombreCliente: String {
        cliente?.nombreCompleto ?? credito.map { Formatos.idCliente($0.idCliente) } ?? ""
    }

    var body: some View {
        PantallaCredimil(titulo: "Detalle de crédito", subtitulo: Formatos.idCredito(idCredito)) {
            BarraRegreso(titulo: "Créditos")
        } contenido: {
            ContenidoCargable(estado: estado, reintentar: { Task { await cargar() } }) {
                if let credito {
                    VStack(spacing: 24) {
                        tarjetaSaldo

                        Seccion("Datos del crédito") {
                            CardView {
                                VStack(alignment: .leading, spacing: 4) {
                                    TextoPrincipal(texto: nombreCliente, tamano: 17)
                                    if let producto {
                                        TextoSecundario(texto: "Producto \(Formatos.idProducto(producto.idProducto)) · \(Formatos.moneda(producto.pagoSemanal)) por semana")
                                    }
                                }
                                .padding(16)
                                SeparadorFila()
                                FilaDato(etiqueta: "Monto", valor: Formatos.monedaMXN(credito.monto))
                                SeparadorFila()
                                FilaDato(etiqueta: "Plazo", valor: Formatos.semanas(credito.plazo))
                                SeparadorFila()
                                FilaDato(etiqueta: "Total a pagar", valor: Formatos.monedaMXN(totalAPagar))
                                SeparadorFila()
                                FilaDato(etiqueta: "Fecha de otorgamiento", valor: Formatos.fecha(desdeAPI: credito.fechaRegistro))
                            }
                        }

                        Seccion("Pagos registrados · \(pagos.count)") {
                            CardView {
                                if pagos.isEmpty {
                                    Text("Sin pagos registrados.")
                                        .font(.credimil(14))
                                        .foregroundStyle(Tema.textoSecundario)
                                        .padding(16)
                                } else {
                                    ForEach(Array(pagos.enumerated()), id: \.offset) { i, pago in
                                        if i > 0 { SeparadorFila() }
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                TextoPrincipal(texto: Formatos.fecha(desdeAPI: pago.fechaPago), tamano: 15)
                                                TextoSecundario(texto: Formatos.idPago(pago.idPago))
                                            }
                                            Spacer()
                                            Text(Formatos.moneda(pago.monto))
                                                .font(.credimil(16, .bold))
                                                .foregroundStyle(Tema.verde)
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        } inferior: {
            PrimaryButton(titulo: saldo <= 0 && credito != nil ? "Crédito liquidado" : "Registrar pago",
                           deshabilitado: credito == nil || saldo <= 0) {
                nav.ir(.registrarPago(ResumenCredito(idCredito: idCredito, cliente: nombreCliente,
                                                     saldoPendiente: saldo,
                                                     pagoSemanal: producto?.pagoSemanal ?? 0)))
            }
        }
        .task { await cargar() }
        .refreshable { await cargar() }
    }

    /// Saldo pendiente con barra de progreso.
    private var tarjetaSaldo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Saldo pendiente")
                .font(.credimil(13, .medium))
                .foregroundStyle(Tema.blancoSecundario)
            Text(Formatos.monedaMXN(saldo))
                .font(.credimil(32, .extrabold))
                .tracking(-0.8)
                .foregroundStyle(Tema.blanco)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Tema.blanco.opacity(0.16))
                    Capsule().fill(Tema.degradadoBoton)
                        .frame(width: max(geo.size.width * progreso, progreso > 0 ? 8 : 0))
                }
            }
            .frame(height: 8)
            HStack {
                Text("Pagado \(Formatos.moneda(pagado))")
                Spacer()
                Text("\(pagos.count) de \(credito?.plazo ?? 0) pagos")
            }
            .font(.credimil(12, .semibold))
            .foregroundStyle(Tema.menta)
        }
        .padding(20)
        .estiloVidrio()
    }

    private func cargar() async {
        if credito == nil { estado = .cargando }
        do {
            let c = try await CredimilService.shared.credito(idCredito)
            credito = c
            async let cli = CredimilService.shared.cliente(c.idCliente)
            async let pro = CredimilService.shared.producto(c.idProducto)
            async let pag = CredimilService.shared.pagos(deCredito: idCredito)
            cliente = (try? await cli) ?? datos.cliente(c.idCliente)
            producto = (try? await pro) ?? datos.producto(c.idProducto)
            pagos = ((try? await pag) ?? []).sorted { ($0.fechaPago ?? "") < ($1.fechaPago ?? "") }
            estado = .listo
        } catch {
            estado = .error(error.localizedDescription)
        }
    }
}
