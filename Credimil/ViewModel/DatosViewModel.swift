import Foundation
import Observation

enum EstadoCarga: Equatable {
    case inactivo
    case cargando
    case listo
    case error(String)
}

/// Datos compartidos de clientes, productos y créditos.
/// - Remoto: los pide a la API REST (CredimilService).
/// - Local: guarda una copia con SwiftData (AlmacenLocal) y la usa si no hay conexión.
@MainActor
@Observable
final class DatosViewModel {
    private(set) var clientes: [Cliente] = []
    private(set) var productos: [Producto] = []
    private(set) var creditos: [Credito] = []

    private(set) var estadoClientes: EstadoCarga = .inactivo
    private(set) var estadoProductos: EstadoCarga = .inactivo
    private(set) var estadoCreditos: EstadoCarga = .inactivo

    /// true cuando lo que se muestra viene de SwiftData porque la API no respondió.
    private(set) var sinConexion = false

    private let api: CredimilService
    private let almacen: AlmacenLocal?

    init(api: CredimilService = .shared, almacen: AlmacenLocal? = nil) {
        self.api = api
        self.almacen = almacen
    }

    func cliente(_ id: Int) -> Cliente? { clientes.first { $0.idCliente == id } }
    func producto(_ id: Int) -> Producto? { productos.first { $0.idProducto == id } }

    func cargarClientes(forzar: Bool = false) async {
        if !forzar, estadoClientes == .listo { return }
        if clientes.isEmpty { estadoClientes = .cargando }
        do {
            clientes = try await api.clientes().sorted { $0.idCliente > $1.idCliente }
            almacen?.guardar(clientes: clientes)
            estadoClientes = .listo
            sinConexion = false
        } catch {
            if let locales = almacen?.clientes(), !locales.isEmpty {
                clientes = locales
                estadoClientes = .listo
                sinConexion = true
            } else if clientes.isEmpty {
                estadoClientes = .error(error.localizedDescription)
            }
        }
    }

    func cargarProductos(forzar: Bool = false) async {
        if !forzar, estadoProductos == .listo { return }
        if productos.isEmpty { estadoProductos = .cargando }
        do {
            productos = try await api.productos().sorted { $0.monto < $1.monto }
            almacen?.guardar(productos: productos)
            estadoProductos = .listo
            sinConexion = false
        } catch {
            if let locales = almacen?.productos(), !locales.isEmpty {
                productos = locales
                estadoProductos = .listo
                sinConexion = true
            } else if productos.isEmpty {
                estadoProductos = .error(error.localizedDescription)
            }
        }
    }

    /// Los créditos se muestran con el nombre del cliente, así que también se cargan los clientes.
    func cargarCreditos(forzar: Bool = false) async {
        if !forzar, estadoCreditos == .listo { return }
        if creditos.isEmpty { estadoCreditos = .cargando }
        await cargarClientes(forzar: forzar)
        do {
            creditos = try await api.creditos().sorted { $0.idCredito > $1.idCredito }
            almacen?.guardar(creditos: creditos)
            estadoCreditos = .listo
            sinConexion = false
        } catch {
            if let locales = almacen?.creditos(), !locales.isEmpty {
                creditos = locales
                estadoCreditos = .listo
                sinConexion = true
            } else if creditos.isEmpty {
                estadoCreditos = .error(error.localizedDescription)
            }
        }
    }

    /// Al cerrar sesión se vacía la memoria; la copia de SwiftData se conserva para uso sin conexión.
    func limpiar() {
        clientes = []; productos = []; creditos = []
        estadoClientes = .inactivo; estadoProductos = .inactivo; estadoCreditos = .inactivo
        sinConexion = false
    }
}

#if DEBUG
extension DatosViewModel {
    /// Datos de prueba (mock) para los Previews de Xcode.
    static func deMuestra() -> DatosViewModel {
        let vm = DatosViewModel()
        vm.clientes = DatosDePrueba.clientes
        vm.productos = DatosDePrueba.productos
        vm.creditos = DatosDePrueba.creditos
        vm.estadoClientes = .listo
        vm.estadoProductos = .listo
        vm.estadoCreditos = .listo
        return vm
    }
}
#endif
