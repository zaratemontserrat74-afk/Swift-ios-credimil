import Foundation
import Observation

// MARK: - Login

@MainActor
@Observable
final class LoginViewModel {
    var usuario = ""
    var password = ""

    private(set) var cargando = false
    private(set) var errorTitulo: String?
    private(set) var errorDetalle: String?

    private let api: CredimilService
    init(api: CredimilService = .shared) { self.api = api }

    var hayError: Bool { errorTitulo != nil }

    func limpiarError() {
        errorTitulo = nil
        errorDetalle = nil
    }

    func iniciarSesion() async -> Usuario? {
        limpiarError()
        let usuarioLimpio = usuario.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !usuarioLimpio.isEmpty, !password.isEmpty else {
            errorTitulo = "Completa los campos obligatorios."
            errorDetalle = "Ingresa tu nombre de usuario y contraseña."
            return nil
        }
        cargando = true
        defer { cargando = false }
        do {
            return try await api.login(usuario: usuarioLimpio, password: password)
        } catch APIError.noAutorizado {
            errorTitulo = "Usuario o contraseña incorrectos."
            errorDetalle = "Revisa tus datos e inténtalo de nuevo."
        } catch APIError.sinConexion {
            errorTitulo = "No pudimos conectar con el servidor."
            errorDetalle = "Verifica tu conexión e inténtalo de nuevo."
        } catch {
            errorTitulo = "No pudimos iniciar sesión."
            errorDetalle = error.localizedDescription
        }
        return nil
    }
}
