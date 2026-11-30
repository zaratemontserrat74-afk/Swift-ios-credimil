import Foundation
import Observation

/// Sesión global. Si `usuario` es nil se muestra el flujo de inicio de sesión.
@MainActor
@Observable
final class SesionViewModel {
    var usuario: Usuario?

    func iniciar(con usuario: Usuario) { self.usuario = usuario }
    func cerrar() { usuario = nil }
}
