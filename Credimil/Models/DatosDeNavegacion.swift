import Foundation

// MARK: - Datos que viajan entre pantallas

/// Lo que necesita la pantalla "Registrar pago".
struct ResumenCredito: Hashable {
    let idCredito: Int
    let cliente: String
    let saldoPendiente: Double
    let pagoSemanal: Double
}

struct PagoRegistrado: Hashable {
    let idPago: Int
    let idCredito: Int
    let cliente: String
    let monto: Double
    let fecha: Date
    let saldoRestante: Double
}

struct CreditoOtorgado: Hashable {
    let idCredito: Int
    let cliente: String
    let producto: Producto
    let fecha: Date
}
