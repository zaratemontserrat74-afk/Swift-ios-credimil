import Foundation

/// Cliente
struct Cliente: Codable, Hashable, Identifiable {
    let idCliente: Int
    let nombre: String?
    let primerApellido: String?
    let segundoApellido: String?
    let curp: String?
    let fechaRegistro: String?

    var id: Int { idCliente }

    var nombreCompleto: String {
        [nombre, primerApellido, segundoApellido]
            .compactMap { $0?.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// "María Hernández"
    var nombreCorto: String {
        [nombre, primerApellido]
            .compactMap { $0?.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

struct NuevoCliente: Encodable {
    let nombre: String
    let primerApellido: String
    let segundoApellido: String?
    let curp: String
}
