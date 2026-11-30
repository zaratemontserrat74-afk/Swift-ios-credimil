import SwiftUI

/// 03 / 07 · Tu acceso
struct AccesoView: View {
    @Bindable var viewModel: RegistroViewModel
    let alRegistrar: (CuentaCreada) -> Void
    let alIniciarSesion: () -> Void

    var body: some View {
        PantallaCredimil(titulo: "Tu acceso", subtitulo: "Define cómo ingresarás\na Credimil.") {
            VStack(alignment: .leading, spacing: 4) {
                BarraRegreso(titulo: "Datos personales")
                IndicadorPaso(paso: 2, total: 2)
            }
        } contenido: {
            VStack(spacing: 24) {
                Seccion("Datos de acceso") {
                    CardView {
                        InputTextField(etiqueta: "Nombre de usuario *",
                                        placeholder: viewModel.tieneError(.usuario) ? "Ingresa tu usuario" : "Elige tu usuario",
                                        texto: $viewModel.usuario, conError: viewModel.tieneError(.usuario),
                                        tipoContenido: .username, longitudMaxima: 20)
                        SeparadorFila()
                        InputTextField(etiqueta: "Contraseña *", placeholder: "Crea una contraseña",
                                        texto: $viewModel.password, seguro: true,
                                        conError: viewModel.tieneError(.password), tipoContenido: .newPassword)
                        SeparadorFila()
                        InputTextField(etiqueta: "Correo electrónico *", placeholder: "nombre@empresa.com",
                                        texto: $viewModel.email, conError: viewModel.tieneError(.email),
                                        teclado: .emailAddress, tipoContenido: .emailAddress)
                    }
                    if !viewModel.mensajesAcceso.isEmpty {
                        AvisoError(titulo: "Revisa los campos señalados", mensajes: viewModel.mensajesAcceso)
                    } else if let error = viewModel.errorServidor {
                        AvisoError(titulo: "No pudimos registrar tu cuenta", mensajes: [error])
                    } else {
                        NotaAyuda(texto: "Usuario: 4–20 caracteres, sin espacios.\nContraseña: mínimo 8 caracteres, una mayúscula y un número.")
                    }
                }

                Seccion("Registro", nota: "Fecha e ID asignados automáticamente.") {
                    CardView {
                        FilaDato(etiqueta: "Fecha de registro", valor: Formatos.fechaCorta(viewModel.fechaRegistro))
                    }
                }
            }
        } inferior: {
            VStack(spacing: 10) {
                PrimaryButton(titulo: "Registrar usuario", cargando: viewModel.cargando) {
                    Task {
                        if let cuenta = await viewModel.registrar() { alRegistrar(cuenta) }
                    }
                }
                BotonEnlace(titulo: "Inicia sesión", prefijo: "¿Ya tienes cuenta?", accion: alIniciarSesion)
            }
        }
    }
}
