import SwiftUI

/// 14 / 15 · Registrar producto. Se presenta como hoja modal desde la lista de productos.
struct RegistrarProductoView: View {
    let alRegistrar: (Producto) -> Void

    @State private var vm = RegistrarProductoViewModel()
    @Environment(DatosViewModel.self) private var datos

    var body: some View {
        PantallaCredimil(titulo: "Registrar producto", subtitulo: "Define las condiciones del producto.") {
            BarraCerrar()
        } contenido: {
            VStack(spacing: 24) {
                Seccion("Datos del producto") {
                    CardView {
                        InputTextField(etiqueta: "Monto *", placeholder: "5,000.00", texto: $vm.monto,
                                       conError: vm.tieneError(.monto), teclado: .decimalPad, prefijo: "$")
                        SeparadorFila()

                        // Stepper: plazo en semanas
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Plazo en semanas *")
                                    .font(.credimil(12, .medium))
                                    .foregroundStyle(Tema.textoSecundario)
                                Text(Formatos.semanas(vm.plazo))
                                    .font(.credimil(16, .medium))
                                    .foregroundStyle(Tema.texto)
                            }
                            Spacer()
                            Stepper("Plazo en semanas", value: $vm.plazo,
                                    in: RegistrarProductoViewModel.plazoMinimo...RegistrarProductoViewModel.plazoMaximo)
                                .labelsHidden()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        SeparadorFila()

                        InputTextField(etiqueta: "Pago semanal *",
                                       placeholder: vm.tieneError(.pagoSemanal) ? "Ingresa el pago semanal" : "500.00",
                                       texto: $vm.pagoSemanal, conError: vm.tieneError(.pagoSemanal),
                                       teclado: .decimalPad, prefijo: "$")
                    }
                    if !vm.mensajes.isEmpty {
                        AvisoError(titulo: "Revisa los datos del producto", mensajes: vm.mensajes)
                    } else if let error = vm.errorServidor {
                        AvisoError(titulo: "No pudimos registrar el producto", mensajes: [error])
                    } else {
                        NotaAyuda(texto: "Importes en pesos mexicanos (MXN).\nEl plazo se expresa en semanas completas.\nLos campos con * son obligatorios.")
                    }
                }

                Seccion("Resumen") {
                    CardView {
                        FilaDato(etiqueta: "Total a pagar",
                                 valor: vm.total.map(Formatos.monedaMXN) ?? "—",
                                 destacado: true)
                    }
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Registrar producto", cargando: vm.cargando) {
                Task {
                    if let producto = await vm.registrar() {
                        await datos.cargarProductos(forzar: true)
                        alRegistrar(producto)
                    }
                }
            }
        }
    }
}
