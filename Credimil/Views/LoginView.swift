import SwiftUI

/// 01 / 05 · Inicia sesión (y su estado de error de acceso).
struct LoginView: View {
    @Bindable var viewModel: LoginViewModel
    let alCrearCuenta: () -> Void
    @Environment(SesionViewModel.self) private var sesion

    /// Toggle "Recordar mi usuario": se guarda en el iPhone con @AppStorage.
    @AppStorage("recordarUsuario") private var recordarUsuario = true
    @AppStorage("usuarioGuardado") private var usuarioGuardado = ""

    var body: some View {
        PantallaCredimil(titulo: "Inicia sesión", subtitulo: "Tu gestión de créditos,\ndesde donde estés.") {
            BarraMarca()
                .padding(.top, 24)
        } contenido: {
            VStack(spacing: 20) {
                if let titulo = viewModel.errorTitulo {
                    AvisoError(titulo: titulo, mensajes: [viewModel.errorDetalle].compactMap { $0 })
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }

                Seccion("Acceso", nota: "Todos los campos son obligatorios.") {
                    CardView {
                        InputTextField(etiqueta: "Nombre de usuario", placeholder: "Escribe tu usuario",
                                       texto: $viewModel.usuario, tipoContenido: .username)
                        SeparadorFila()
                        InputTextField(etiqueta: "Contraseña", placeholder: "Ingresa tu contraseña",
                                       texto: $viewModel.password, seguro: true, tipoContenido: .password)
                        SeparadorFila()
                        Toggle(isOn: $recordarUsuario) {
                            Text("Recordar mi usuario")
                                .font(.credimil(15, .medium))
                                .foregroundStyle(Tema.texto)
                        }
                        .tint(Tema.esmeralda)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                    }
                }

                PrimaryButton(titulo: "Iniciar sesión", cargando: viewModel.cargando) {
                    Task { await iniciarSesion() }
                }
                .padding(.top, 4)

                BotonEnlace(titulo: "Crear una cuenta", accion: alCrearCuenta)
            }
            .animation(.easeInOut(duration: 0.2), value: viewModel.hayError)
            .onAppear {
                if recordarUsuario, viewModel.usuario.isEmpty { viewModel.usuario = usuarioGuardado }
            }
        } inferior: {
            VStack(spacing: 10) {
                Label("Tu información se mantiene privada.", systemImage: "lock.fill")
                    .font(.credimil(12, .medium))
                    .foregroundStyle(Tema.blancoTenue)
                PieLegal()
            }
        }
    }

    private func iniciarSesion() async {
        if let usuario = await viewModel.iniciarSesion() {
            usuarioGuardado = recordarUsuario ? usuario.usuario : ""
            viewModel.password = ""
            sesion.iniciar(con: usuario)
        }
    }
}

#Preview("Login") {
    NavigationStack { LoginView(viewModel: LoginViewModel(), alCrearCuenta: {}) }
        .environment(SesionViewModel())
        .preferredColorScheme(.dark)
}
