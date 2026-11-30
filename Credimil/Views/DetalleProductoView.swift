import SwiftUI

/// 13 · Detalle de producto
struct DetalleProductoView: View {
    let idProducto: Int
    @Environment(Navegador.self) private var nav
    @Environment(DatosViewModel.self) private var datos

    @State private var producto: Producto?
    @State private var estado: EstadoCarga = .inactivo

    var body: some View {
        PantallaCredimil(titulo: "Detalle de producto", subtitulo: Formatos.idProducto(idProducto)) {
            BarraRegreso(titulo: "Productos")
        } contenido: {
            ContenidoCargable(estado: estado, reintentar: { Task { await cargar() } }) {
                if let p = producto {
                    VStack(spacing: 16) {
                        // CardView destacada con el monto
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Monto del crédito")
                                .font(.credimil(13, .medium))
                                .foregroundStyle(Tema.blancoSecundario)
                            Text(Formatos.moneda(p.monto))
                                .font(.credimil(36, .extrabold))
                                .tracking(-0.8)
                                .foregroundStyle(Tema.blanco)
                            Text("\(p.plazo) pagos semanales de \(Formatos.moneda(p.pagoSemanal))")
                                .font(.credimil(14, .medium))
                                .foregroundStyle(Tema.menta)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                        .estiloVidrio()

                        Seccion("Condiciones del producto", nota: "Moneda: pesos mexicanos (MXN).") {
                            CardView {
                                FilaDato(etiqueta: "ID de producto", valor: Formatos.idProducto(p.idProducto))
                                SeparadorFila()
                                FilaDato(etiqueta: "Monto", valor: Formatos.monedaMXN(p.monto))
                                SeparadorFila()
                                FilaDato(etiqueta: "Plazo", valor: Formatos.semanas(p.plazo))
                                SeparadorFila()
                                FilaDato(etiqueta: "Pago semanal", valor: Formatos.monedaMXN(p.pagoSemanal))
                                SeparadorFila()
                                FilaDato(etiqueta: "Total a pagar", valor: Formatos.monedaMXN(p.totalAPagar), destacado: true)
                            }
                        }
                    }
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Otorgar crédito", deshabilitado: producto == nil) {
                nav.ir(.otorgarCliente(productoPreseleccionado: idProducto))
            }
        }
        .task { await cargar() }
    }

    private func cargar() async {
        if producto == nil { estado = .cargando }
        do {
            producto = try await CredimilService.shared.producto(idProducto)
            estado = .listo
        } catch {
            if let local = datos.producto(idProducto) {
                producto = local
                estado = .listo
            } else {
                estado = .error(error.localizedDescription)
            }
        }
    }
}
