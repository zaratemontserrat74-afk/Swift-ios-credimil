import Foundation
import Observation

/// Destinos posibles dentro de cualquier pestaña.
enum Ruta: Hashable {
    // Clientes
    case cliente(Int)
    case clienteRegistrado(Cliente)
    // Productos
    case producto(Int)
    case productoRegistrado(Producto)
    // Créditos
    case credito(Int)
    case otorgarCliente(productoPreseleccionado: Int?)
    case otorgarProducto(idCliente: Int, productoPreseleccionado: Int?)
    case creditoOtorgado(CreditoOtorgado)
    // Pagos
    case registrarPago(ResumenCredito)
    case pagoRegistrado(PagoRegistrado)

    var esOtorgamiento: Bool {
        switch self {
        case .otorgarCliente, .otorgarProducto: return true
        default: return false
        }
    }
}

/// Pila de navegación de una pestaña.
@MainActor
@Observable
final class Navegador {
    var ruta: [Ruta] = []

    func ir(_ destino: Ruta) { ruta.append(destino) }

    func regresar() { if !ruta.isEmpty { ruta.removeLast() } }

    func alInicio() { ruta.removeAll() }

    /// Cambia la pantalla actual por otra (p. ej. formulario → confirmación).
    func reemplazar(con destino: Ruta) {
        if !ruta.isEmpty { ruta.removeLast() }
        ruta.append(destino)
    }

    /// Quita los pasos de "otorgar crédito" y muestra la confirmación.
    func terminarOtorgamiento(con destino: Ruta) {
        while let ultima = ruta.last, ultima.esOtorgamiento { ruta.removeLast() }
        ruta.append(destino)
    }
}
