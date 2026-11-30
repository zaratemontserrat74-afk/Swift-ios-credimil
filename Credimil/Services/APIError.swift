import Foundation

enum APIError: LocalizedError, Equatable {
    case noAutorizado(String?)          // 401
    case conflicto(String?)             // 409 o CURP repetida
    case solicitudInvalida(String?)     // 400
    case noEncontrado(String?)          // 404
    case servidor(codigo: Int, mensaje: String?)
    case sinConexion
    case respuestaInvalida

    var errorDescription: String? {
        switch self {
        case .noAutorizado(let m):      return m ?? "Usuario o contraseña incorrectos."
        case .conflicto(let m):         return m ?? "El registro ya existe."
        case .solicitudInvalida(let m): return m ?? "Revisa los datos e inténtalo de nuevo."
        case .noEncontrado(let m):      return m ?? "No encontramos la información solicitada."
        case .servidor(_, let m):       return m ?? "Ocurrió un error en el servidor. Inténtalo más tarde."
        case .sinConexion:              return "No pudimos conectar con el servidor. Verifica tu conexión."
        case .respuestaInvalida:        return "Recibimos una respuesta inesperada del servidor."
        }
    }
}
