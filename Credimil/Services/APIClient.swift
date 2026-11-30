import Foundation

/// Cliente HTTP mínimo para la API.
struct APIClient {
    static let shared = APIClient()

    private let baseURL: URL
    private let session: URLSession
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    init(baseURL: URL = APIConfig.baseURL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    /// GET que devuelve un objeto.
    func get<T: Decodable>(_ path: String, como tipo: T.Type = T.self) async throws -> T {
        let data = try await enviar(peticion(path, metodo: "GET"))
        do { return try decoder.decode(T.self, from: data) } catch { throw APIError.respuestaInvalida }
    }

    /// GET que devuelve una lista. La API responde `{"result":"Empty table"}` cuando no hay datos.
    func getLista<T: Decodable>(_ path: String, de tipo: T.Type = T.self) async throws -> [T] {
        let data = try await enviar(peticion(path, metodo: "GET"))
        if let lista = try? decoder.decode([T].self, from: data) { return lista }
        if let mensaje = try? decoder.decode(APIMensaje.self, from: data), mensaje.result == "Empty table" { return [] }
        throw APIError.respuestaInvalida
    }

    /// POST con cuerpo JSON.
    func post<Body: Encodable, T: Decodable>(_ path: String, cuerpo: Body, como tipo: T.Type = T.self) async throws -> T {
        var request = peticion(path, metodo: "POST")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(cuerpo)
        let data = try await enviar(request)
        do { return try decoder.decode(T.self, from: data) } catch { throw APIError.respuestaInvalida }
    }

    // MARK: - Privado

    private func peticion(_ path: String, metodo: String) -> URLRequest {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = metodo
        request.timeoutInterval = APIConfig.timeout
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }

    private func enviar(_ request: URLRequest) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.sinConexion
        }
        guard let http = response as? HTTPURLResponse else { throw APIError.respuestaInvalida }
        guard (200...299).contains(http.statusCode) else {
            let mensaje = (try? decoder.decode(APIMensaje.self, from: data))?.texto
            switch http.statusCode {
            case 400: throw APIError.solicitudInvalida(mensaje)
            case 401: throw APIError.noAutorizado(mensaje)
            case 404: throw APIError.noEncontrado(mensaje)
            case 409: throw APIError.conflicto(mensaje)
            default:  throw APIError.servidor(codigo: http.statusCode, mensaje: mensaje)
            }
        }
        return data
    }
}
