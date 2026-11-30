import Foundation

/// Crédito
struct Credito: Codable, Hashable, Identifiable {
    let idCredito: Int
    let idCliente: Int
    let idProducto: Int
    let monto: Double
    let plazo: Int
    let fechaRegistro: String?

    var id: Int { idCredito }

    init(idCredito: Int, idCliente: Int, idProducto: Int, monto: Double, plazo: Int, fechaRegistro: String?) {
        self.idCredito = idCredito
        self.idCliente = idCliente
        self.idProducto = idProducto
        self.monto = monto
        self.plazo = plazo
        self.fechaRegistro = fechaRegistro
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        idCredito = try c.decode(Int.self, forKey: .idCredito)
        idCliente = try c.decodeIfPresent(Int.self, forKey: .idCliente) ?? 0
        idProducto = try c.decodeIfPresent(Int.self, forKey: .idProducto) ?? 0
        monto = try c.decodeIfPresent(Double.self, forKey: .monto) ?? 0
        plazo = try c.decodeIfPresent(Int.self, forKey: .plazo) ?? 0
        fechaRegistro = try c.decodeIfPresent(String.self, forKey: .fechaRegistro)
    }
}

struct NuevoCredito: Encodable {
    let idCliente: Int
    let idProducto: Int
}
