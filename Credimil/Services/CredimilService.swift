import Foundation

/// Todos los endpoints de `RestCreditos` (`/api/Acreditadora/...`).
struct CredimilService {
    static let shared = CredimilService()
    var client: APIClient = .shared

    // MARK: Usuarios

    /// POST /login
    func login(usuario: String, password: String) async throws -> Usuario {
        try await client.post("login", cuerpo: LoginRequest(usuario: usuario, pass: password))
    }

    /// POST /usuarios/registrarUsuario → idUsuario
    func registrarUsuario(_ datos: NuevoUsuario) async throws -> Int {
        let r: RespuestaRegistro = try await client.post("usuarios/registrarUsuario", cuerpo: datos)
        guard let id = r.idUsuario, id > 0 else { throw APIError.respuestaInvalida }
        return id
    }

    // MARK: Clientes

    /// GET /clientes
    func clientes() async throws -> [Cliente] {
        try await client.getLista("clientes")
    }

    /// GET /clientes/{idCliente}
    func cliente(_ id: Int) async throws -> Cliente {
        try await client.get("clientes/\(id)")
    }

    /// POST /clientes/registrarCliente → idCliente
    func registrarCliente(_ datos: NuevoCliente) async throws -> Int {
        let r: RespuestaRegistro = try await client.post("clientes/registrarCliente", cuerpo: datos)
        // La API responde 201 con idCliente = -1 cuando la CURP ya existe.
        guard let id = r.idCliente else { throw APIError.respuestaInvalida }
        guard id > 0 else { throw APIError.conflicto("La CURP ya está registrada.") }
        return id
    }

    // MARK: Productos

    /// GET /productos
    func productos() async throws -> [Producto] {
        try await client.getLista("productos")
    }

    /// GET /productos/{idProducto}
    func producto(_ id: Int) async throws -> Producto {
        try await client.get("productos/\(id)")
    }

    /// POST /productos/registrarProducto → idProducto
    func registrarProducto(_ datos: NuevoProducto) async throws -> Int {
        let r: RespuestaRegistro = try await client.post("productos/registrarProducto", cuerpo: datos)
        guard let id = r.idProducto, id > 0 else { throw APIError.respuestaInvalida }
        return id
    }

    // MARK: Créditos

    /// GET /creditos
    func creditos() async throws -> [Credito] {
        try await client.getLista("creditos")
    }

    /// GET /creditos/{idCliente}
    func creditos(deCliente id: Int) async throws -> [Credito] {
        try await client.getLista("creditos/\(id)")
    }

    /// GET /credito/{idCredito}
    func credito(_ id: Int) async throws -> Credito {
        try await client.get("credito/\(id)")
    }

    /// POST /credito/registrarCredito → idCredito
    /// El monto y el plazo los copia el servidor desde el producto.
    func otorgarCredito(cliente: Int, producto: Int) async throws -> Int {
        let r: RespuestaRegistro = try await client.post("credito/registrarCredito",
                                                         cuerpo: NuevoCredito(idCliente: cliente, idProducto: producto))
        guard let id = r.idCredito, id > 0 else { throw APIError.respuestaInvalida }
        return id
    }

    // MARK: Pagos

    /// GET /pagos/{idCredito}
    func pagos(deCredito id: Int) async throws -> [Pago] {
        try await client.getLista("pagos/\(id)")
    }

    /// POST /pagos/registrarPago → idPago. La fecha la asigna el servidor.
    func registrarPago(credito: Int, monto: Double) async throws -> Int {
        let r: RespuestaRegistro = try await client.post("pagos/registrarPago",
                                                         cuerpo: NuevoPago(idCredito: credito, monto: monto))
        guard let id = r.idPago, id > 0 else { throw APIError.respuestaInvalida }
        return id
    }
}
