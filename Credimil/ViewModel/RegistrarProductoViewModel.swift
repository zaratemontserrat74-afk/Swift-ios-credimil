import Foundation
import Observation

/// Estado del formulario "Registrar producto" (14 / 15).
@MainActor
@Observable
final class RegistrarProductoViewModel {
    enum Campo { case monto, pagoSemanal }

    static let plazoMinimo = 1
    static let plazoMaximo = 104

    var monto = ""
    /// Se elige con un Stepper (1 a 104 semanas).
    var plazo = 12
    var pagoSemanal = ""
    private(set) var mostrarErrores = false
    private(set) var cargando = false
    private(set) var errorServidor: String?

    var montoValor: Double? { Formatos.numero(desde: monto) }
    var pagoValor: Double? { Formatos.numero(desde: pagoSemanal) }

    var total: Double? {
        guard let p = pagoValor, p > 0 else { return nil }
        return p * Double(plazo)
    }

    var errores: [(Campo, String)] {
        var e: [(Campo, String)] = []
        if Validadores.estaVacio(monto) { e.append((.monto, "El monto es obligatorio.")) }
        else if (montoValor ?? 0) <= 0 { e.append((.monto, "El monto debe ser mayor que $0.00.")) }
        if Validadores.estaVacio(pagoSemanal) { e.append((.pagoSemanal, "El pago semanal es obligatorio.")) }
        else if (pagoValor ?? 0) <= 0 { e.append((.pagoSemanal, "El pago semanal debe ser mayor que $0.00.")) }
        return e
    }

    var mensajes: [String] { mostrarErrores ? errores.map(\.1) : [] }
    func tieneError(_ c: Campo) -> Bool { mostrarErrores && errores.contains { $0.0 == c } }

    func registrar() async -> Producto? {
        errorServidor = nil
        mostrarErrores = true
        guard errores.isEmpty, let m = montoValor, let p = pagoValor else { return nil }
        cargando = true
        defer { cargando = false }
        do {
            let id = try await CredimilService.shared.registrarProducto(NuevoProducto(monto: m, plazo: plazo, pagoSemanal: p))
            return Producto(idProducto: id, monto: m, plazo: plazo, pagoSemanal: p)
        } catch {
            errorServidor = error.localizedDescription
            return nil
        }
    }
}
