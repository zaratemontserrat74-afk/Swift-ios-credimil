import Foundation

// MARK: - Usuario (login / registro)

/// Respuesta de `POST /login` (modelo `Usuarios`). Gson omite los campos nulos.
struct Usuario: Codable, Hashable, Identifiable {
    let idUsuario: Int
    let nombre: String?
    let primerApellido: String?
    let segundoApellido: String?
    let usuario: String
    let curp: String?
    let email: String?
    let fechaRegistro: String?

    var id: Int { idUsuario }
}

struct LoginRequest: Encodable {
    let usuario: String
    let pass: String
}

struct NuevoUsuario: Encodable {
    let nombre: String
    let primerApellido: String
    let segundoApellido: String?
    let usuario: String
    let pass: String
    let curp: String
    let email: String
}

struct CuentaCreada: Hashable {
    let usuario: String
    let idUsuario: Int
    let fechaRegistro: Date
}
