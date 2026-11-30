import SwiftUI

enum RutaAcceso: Hashable {
    case datosPersonales
    case acceso
    case cuentaLista(CuentaCreada)
}

/// Inicio de sesión → Datos personales → Tu acceso → Tu cuenta está lista.
struct FlujoAccesoView: View {
    @State private var ruta: [RutaAcceso] = []
    @State private var login = LoginViewModel()
    @State private var registro = RegistroViewModel()

    var body: some View {
        NavigationStack(path: $ruta) {
            LoginView(viewModel: login) {
                registro.reiniciar()
                ruta.append(.datosPersonales)
            }
            .navigationDestination(for: RutaAcceso.self) { destino in
                switch destino {
                case .datosPersonales:
                    DatosPersonalesView(viewModel: registro,
                                        alContinuar: { ruta.append(.acceso) },
                                        alIniciarSesion: { ruta.removeAll() })
                case .acceso:
                    AccesoView(viewModel: registro,
                               alRegistrar: { ruta.append(.cuentaLista($0)) },
                               alIniciarSesion: { ruta.removeAll() })
                case .cuentaLista(let cuenta):
                    ConfirmacionView(
                        titulo: "Tu cuenta está lista",
                        mensaje: "Tu registro se completó correctamente.\nYa puedes iniciar sesión en Credimil.",
                        filas: [("Usuario", cuenta.usuario),
                                ("ID de usuario", Formatos.idUsuario(cuenta.idUsuario)),
                                ("Fecha de registro", Formatos.fechaNumerica(cuenta.fechaRegistro))],
                        nota: "Tu contraseña se mantiene privada.",
                        boton: "Ir al inicio de sesión"
                    ) {
                        login.usuario = cuenta.usuario
                        login.password = ""
                        login.limpiarError()
                        registro.reiniciar()
                        ruta.removeAll()
                    }
                }
            }
        }
    }
}
