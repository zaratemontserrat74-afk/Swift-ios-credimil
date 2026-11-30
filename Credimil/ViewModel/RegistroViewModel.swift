import Foundation
import Observation

// MARK: - Registro de usuario (2 pasos)

@MainActor
@Observable
final class RegistroViewModel {
    enum Campo { case nombre, primerApellido, curp, usuario, password, email }

    var nombre = ""
    var primerApellido = ""
    var segundoApellido = ""
    var curp = ""
    var usuario = ""
    var password = ""
    var email = ""

    private(set) var fechaRegistro = Date()
    private(set) var mostrarErroresDatos = false
    private(set) var mostrarErroresAcceso = false
    private(set) var cargando = false
    private(set) var errorServidor: String?

    private let api: CredimilService
    init(api: CredimilService = .shared) { self.api = api }

    var erroresDatos: [(Campo, String)] {
        var e: [(Campo, String)] = []
        if Validadores.estaVacio(nombre) { e.append((.nombre, "El nombre es obligatorio.")) }
        if Validadores.estaVacio(primerApellido) { e.append((.primerApellido, "El primer apellido es obligatorio.")) }
        if Validadores.estaVacio(curp) {
            e.append((.curp, "La CURP es obligatoria."))
        } else if !Validadores.esCURPValida(curpLimpia) {
            e.append((.curp, "La CURP debe tener 18 caracteres válidos."))
        }
        return e
    }

    var erroresAcceso: [(Campo, String)] {
        var e: [(Campo, String)] = []
        if Validadores.estaVacio(usuario) {
            e.append((.usuario, "El usuario es obligatorio."))
        } else if !Validadores.esUsuarioValido(usuario) {
            e.append((.usuario, "El usuario debe tener de 4 a 20 caracteres, sin espacios."))
        }
        if !Validadores.esPasswordValida(password) {
            e.append((.password, "Usa una contraseña de 8 caracteres o más, con una mayúscula y un número."))
        }
        if !Validadores.esEmailValido(emailLimpio) {
            e.append((.email, "Ingresa un correo electrónico válido."))
        }
        return e
    }

    var mensajesDatos: [String] { mostrarErroresDatos ? erroresDatos.map(\.1) : [] }
    var mensajesAcceso: [String] { mostrarErroresAcceso ? erroresAcceso.map(\.1) : [] }

    func tieneError(_ campo: Campo) -> Bool {
        switch campo {
        case .nombre, .primerApellido, .curp:
            return mostrarErroresDatos && erroresDatos.contains { $0.0 == campo }
        case .usuario, .password, .email:
            return mostrarErroresAcceso && erroresAcceso.contains { $0.0 == campo }
        }
    }

    func continuarDatos() -> Bool {
        mostrarErroresDatos = true
        return erroresDatos.isEmpty
    }

    func registrar() async -> CuentaCreada? {
        errorServidor = nil
        mostrarErroresAcceso = true
        guard erroresAcceso.isEmpty, erroresDatos.isEmpty else { return nil }
        cargando = true
        defer { cargando = false }

        let segundo = segundoApellido.trimmingCharacters(in: .whitespacesAndNewlines)
        let usuarioLimpio = usuario.trimmingCharacters(in: .whitespacesAndNewlines)
        let datos = NuevoUsuario(
            nombre: nombre.trimmingCharacters(in: .whitespacesAndNewlines),
            primerApellido: primerApellido.trimmingCharacters(in: .whitespacesAndNewlines),
            segundoApellido: segundo.isEmpty ? nil : segundo,
            usuario: usuarioLimpio,
            pass: password,
            curp: curpLimpia,
            email: emailLimpio
        )
        do {
            let id = try await api.registrarUsuario(datos)
            fechaRegistro = Date()
            return CuentaCreada(usuario: usuarioLimpio, idUsuario: id, fechaRegistro: fechaRegistro)
        } catch {
            errorServidor = error.localizedDescription
            return nil
        }
    }

    func reiniciar() {
        nombre = ""; primerApellido = ""; segundoApellido = ""; curp = ""
        usuario = ""; password = ""; email = ""
        fechaRegistro = Date()
        mostrarErroresDatos = false; mostrarErroresAcceso = false
        errorServidor = nil; cargando = false
    }

    private var curpLimpia: String { curp.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }
    private var emailLimpio: String { email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
}
