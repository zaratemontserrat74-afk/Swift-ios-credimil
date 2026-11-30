import SwiftUI

/// Resuelve cada `Ruta` a su pantalla.
struct DestinoView: View {
    let ruta: Ruta
    @Environment(Navegador.self) private var nav

    var body: some View {
        switch ruta {
        case .cliente(let id):
            DetalleClienteView(idCliente: id)
        case .clienteRegistrado(let c):
            ConfirmacionView(titulo: "Cliente registrado",
                             mensaje: "El cliente se registró correctamente.",
                             filas: [("ID de cliente", Formatos.idCliente(c.idCliente)),
                                     ("Nombre", c.nombreCompleto),
                                     ("CURP", c.curp ?? "—")],
                             nota: "Fecha de registro: \(Formatos.fechaNumerica(Date())).",
                             boton: "Ver cliente") {
                nav.reemplazar(con: .cliente(c.idCliente))
            }

        case .producto(let id):
            DetalleProductoView(idProducto: id)
        case .productoRegistrado(let p):
            ConfirmacionView(titulo: "Producto registrado",
                             mensaje: "El producto ya está disponible\npara otorgar créditos.",
                             filas: [("ID de producto", Formatos.idProducto(p.idProducto)),
                                     ("Monto", Formatos.monedaMXN(p.monto)),
                                     ("Plazo", Formatos.semanas(p.plazo)),
                                     ("Pago semanal", Formatos.moneda(p.pagoSemanal)),
                                     ("Total a pagar", Formatos.monedaMXN(p.totalAPagar))],
                             boton: "Ver producto") {
                nav.reemplazar(con: .producto(p.idProducto))
            }

        case .credito(let id):
            DetalleCreditoView(idCredito: id)
        case .otorgarCliente(let producto):
            OtorgarClienteView(productoPreseleccionado: producto)
        case .otorgarProducto(let cliente, let producto):
            OtorgarProductoView(idCliente: cliente, productoPreseleccionado: producto)
        case .creditoOtorgado(let c):
            ConfirmacionView(titulo: "Crédito otorgado",
                             mensaje: "El crédito \(Formatos.idCredito(c.idCredito)) se otorgó\nel \(Formatos.fechaNumerica(c.fecha)).",
                             filas: [("Cliente", c.cliente),
                                     ("Producto", Formatos.idProducto(c.producto.idProducto)),
                                     ("Monto", Formatos.monedaMXN(c.producto.monto)),
                                     ("Total a pagar", Formatos.monedaMXN(c.producto.totalAPagar))],
                             nota: "\(c.producto.plazo) pagos semanales de \(Formatos.moneda(c.producto.pagoSemanal)).",
                             boton: "Ver crédito") {
                nav.reemplazar(con: .credito(c.idCredito))
            }

        case .registrarPago(let resumen):
            RegistrarPagoView(resumen: resumen)
        case .pagoRegistrado(let p):
            ConfirmacionView(titulo: "Pago registrado",
                             mensaje: "El pago se registró correctamente\nen el crédito \(Formatos.idCredito(p.idCredito)).",
                             filas: [("ID de pago", Formatos.idPago(p.idPago)),
                                     ("Fecha de pago", Formatos.fechaNumerica(p.fecha)),
                                     ("Monto registrado", Formatos.monedaMXN(p.monto)),
                                     ("Saldo pendiente", Formatos.monedaMXN(p.saldoRestante))],
                             nota: p.cliente,
                             boton: "Volver al crédito") {
                nav.regresar()
            }
        }
    }
}
