import Foundation

/// Producto
struct Producto: Codable, Hashable, Identifiable {
    let idProducto: Int
    let monto: Double
    let plazo: Int
    let pagoSemanal: Double

    var id: Int { idProducto }
    var totalAPagar: Double { pagoSemanal * Double(plazo) }

    init(idProducto: Int, monto: Double, plazo: Int, pagoSemanal: Double) {
        self.idProducto = idProducto
        self.monto = monto
        self.plazo = plazo
        self.pagoSemanal = pagoSemanal
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        idProducto = try c.decode(Int.self, forKey: .idProducto)
        monto = try c.decodeIfPresent(Double.self, forKey: .monto) ?? 0
        plazo = try c.decodeIfPresent(Int.self, forKey: .plazo) ?? 0
        pagoSemanal = try c.decodeIfPresent(Double.self, forKey: .pagoSemanal) ?? 0
    }
}

struct NuevoProducto: Encodable {
    let monto: Double
    let plazo: Int
    let pagoSemanal: Double
}
