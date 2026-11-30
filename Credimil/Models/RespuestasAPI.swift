import Foundation

// MARK: - Respuestas genéricas

/// Respuesta de los POST de registro: `{"result":"ok","idCliente":12}` y similares.
struct RespuestaRegistro: Decodable {
    let result: String?
    let message: String?
    let idUsuario: Int?
    let idCliente: Int?
    let idProducto: Int?
    let idCredito: Int?
    let idPago: Int?
}

/// Cuerpo de error: `{"result":"error","message":"..."}`, `{"error":"..."}` o `{"result":"Empty table"}`.
struct APIMensaje: Decodable {
    let result: String?
    let message: String?
    let error: String?

    var texto: String? { message ?? error }
}
