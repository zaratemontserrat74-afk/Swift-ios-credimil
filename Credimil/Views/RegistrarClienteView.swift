import SwiftUI

/// 10 / 11 · Registrar cliente. Se presenta como hoja modal desde la lista de clientes.
struct RegistrarClienteView: View {
    /// Se llama con el cliente creado; quien presenta la hoja decide qué mostrar después.
    let alRegistrar: (Cliente) -> Void

    @State private var vm = RegistrarClienteViewModel()
    @Environment(DatosViewModel.self) private var datos

    var body: some View {
        PantallaCredimil(titulo: "Registrar cliente", subtitulo: "Completa los datos de tu cliente.") {
            BarraCerrar()
        } contenido: {
            VStack(spacing: 16) {
                Seccion("Información personal",
                        nota: vm.mensajes.isEmpty && vm.errorServidor == nil
                            ? "La CURP debe tener 18 caracteres y coincidir con la identificación. Los campos con * son obligatorios." : nil) {
                    CardView {
                        InputTextField(etiqueta: "Nombre *",
                                       placeholder: vm.tieneError(.nombre) ? "Ingresa el nombre" : "Ej. María",
                                       texto: $vm.nombre, conError: vm.tieneError(.nombre), mayusculas: .words)
                        SeparadorFila()
                        InputTextField(etiqueta: "Primer apellido *",
                                       placeholder: vm.tieneError(.primerApellido) ? "Ingresa el primer apellido" : "Ej. Hernández",
                                       texto: $vm.primerApellido, conError: vm.tieneError(.primerApellido), mayusculas: .words)
                        SeparadorFila()
                        InputTextField(etiqueta: "Segundo apellido · opcional", placeholder: "Ej. López",
                                       texto: $vm.segundoApellido, mayusculas: .words)
                        SeparadorFila()
                        InputTextField(etiqueta: "CURP *", placeholder: "18 caracteres alfanuméricos",
                                       texto: $vm.curp, conError: vm.tieneError(.curp),
                                       mayusculas: .characters, longitudMaxima: 18, soloMayusculas: true)
                    }
                }
                if !vm.mensajes.isEmpty {
                    AvisoError(titulo: "Revisa tus datos", mensajes: vm.mensajes)
                } else if let error = vm.errorServidor {
                    AvisoError(titulo: "No pudimos registrar al cliente", mensajes: [error])
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Registrar cliente", cargando: vm.cargando) {
                Task {
                    if let cliente = await vm.registrar() {
                        await datos.cargarClientes(forzar: true)
                        alRegistrar(cliente)
                    }
                }
            }
        }
    }
}
