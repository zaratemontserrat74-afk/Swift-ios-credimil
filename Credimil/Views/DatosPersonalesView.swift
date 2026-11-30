import SwiftUI

/// 02 / 06 · Tus datos personales
struct DatosPersonalesView: View {
    @Bindable var viewModel: RegistroViewModel
    let alContinuar: () -> Void
    let alIniciarSesion: () -> Void

    var body: some View {
        PantallaCredimil(titulo: "Tus datos personales", subtitulo: "Para crear tu cuenta,\ncuéntanos quién eres.") {
            VStack(alignment: .leading, spacing: 4) {
                BarraRegreso(titulo: "Inicio de sesión")
                IndicadorPaso(paso: 1, total: 2)
            }
        } contenido: {
            VStack(spacing: 16) {
                Seccion("Información personal",
                        nota: viewModel.mensajesDatos.isEmpty ? "La CURP debe coincidir con tu identificación.\nLos campos con * son obligatorios." : nil) {
                    CardView {
                        InputTextField(etiqueta: "Nombre *",
                                        placeholder: viewModel.tieneError(.nombre) ? "Ingresa tu nombre" : "Ej. María",
                                        texto: $viewModel.nombre, conError: viewModel.tieneError(.nombre),
                                        mayusculas: .words, tipoContenido: .givenName)
                        SeparadorFila()
                        InputTextField(etiqueta: "Primer apellido *",
                                        placeholder: viewModel.tieneError(.primerApellido) ? "Ingresa tu primer apellido" : "Ej. Hernández",
                                        texto: $viewModel.primerApellido, conError: viewModel.tieneError(.primerApellido),
                                        mayusculas: .words, tipoContenido: .familyName)
                        SeparadorFila()
                        InputTextField(etiqueta: "Segundo apellido · opcional", placeholder: "Ej. López",
                                        texto: $viewModel.segundoApellido, mayusculas: .words)
                        SeparadorFila()
                        InputTextField(etiqueta: "CURP *", placeholder: "18 caracteres alfanuméricos",
                                        texto: $viewModel.curp, conError: viewModel.tieneError(.curp),
                                        mayusculas: .characters, longitudMaxima: 18, soloMayusculas: true)
                    }
                }
                if !viewModel.mensajesDatos.isEmpty {
                    AvisoError(titulo: "Revisa tus datos", mensajes: viewModel.mensajesDatos)
                }
            }
        } inferior: {
            VStack(spacing: 10) {
                PrimaryButton(titulo: "Continuar") {
                    if viewModel.continuarDatos() { alContinuar() }
                }
                BotonEnlace(titulo: "Inicia sesión", prefijo: "¿Ya tienes cuenta?", accion: alIniciarSesion)
            }
        }
    }
}
