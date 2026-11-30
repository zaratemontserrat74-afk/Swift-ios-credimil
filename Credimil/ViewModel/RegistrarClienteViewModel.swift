import SwiftUI
import Observation

// MARK: - 10 / 11 · Registrar cliente

@MainActor
@Observable
final class RegistrarClienteViewModel {
    enum Campo { case nombre, primerApellido, curp }

    var nombre = ""
    var primerApellido = ""
    var segundoApellido = ""
    var curp = ""
    private(set) var mostrarErrores = false
    private(set) var cargando = false
    private(set) var errorServidor: String?

    var errores: [(Campo, String)] {
        var e: [(Campo, String)] = []
        if Validadores.estaVacio(nombre) { e.append((.nombre, "El nombre es obligatorio.")) }
        if Validadores.estaVacio(primerApellido) { e.append((.primerApellido, "El primer apellido es obligatorio.")) }
        if Validadores.estaVacio(curp) {
            e.append((.curp, "La CURP es obligatoria."))
        } else if !Validadores.esCURPValida(curp.uppercased()) {
            e.append((.curp, "La CURP debe tener 18 caracteres válidos."))
        }
        return e
    }

    var mensajes: [String] { mostrarErrores ? errores.map(\.1) : [] }
    func tieneError(_ c: Campo) -> Bool { mostrarErrores && errores.contains { $0.0 == c } }

    func registrar() async -> Cliente? {
        errorServidor = nil
        mostrarErrores = true
        guard errores.isEmpty else { return nil }
        cargando = true
        defer { cargando = false }
        let segundo = segundoApellido.trimmingCharacters(in: .whitespaces)
        let datos = NuevoCliente(nombre: nombre.trimmingCharacters(in: .whitespaces),
                                 primerApellido: primerApellido.trimmingCharacters(in: .whitespaces),
                                 segundoApellido: segundo.isEmpty ? nil : segundo,
                                 curp: curp.uppercased())
        do {
            let id = try await CredimilService.shared.registrarCliente(datos)
            return Cliente(idCliente: id, nombre: datos.nombre, primerApellido: datos.primerApellido,
                           segundoApellido: datos.segundoApellido, curp: datos.curp, fechaRegistro: nil)
        } catch {
            errorServidor = error.localizedDescription
            return nil
        }
    }
}
