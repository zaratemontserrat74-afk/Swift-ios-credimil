import Foundation

/// Pago
struct Pago: Codable, Hashable, Identifiable {
    let idPago: Int
    let idCredito: Int
    let monto: Double
    let fechaPago: String?

    var id: Int { idPago }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        idPago = try c.decodeIfPresent(Int.self, forKey: .idPago) ?? 0
        idCredito = try c.decodeIfPresent(Int.self, forKey: .idCredito) ?? 0
        monto = try c.decodeIfPresent(Double.self, forKey: .monto) ?? 0
        fechaPago = try c.decodeIfPresent(String.self, forKey: .fechaPago)
    }
}

struct NuevoPago: Encodable {
    let idCredito: Int
    let monto: Double
}
