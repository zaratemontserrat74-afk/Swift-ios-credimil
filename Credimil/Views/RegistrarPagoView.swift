import SwiftUI

/// 20 · Registrar pago
struct RegistrarPagoView: View {
    let resumen: ResumenCredito
    @Environment(Navegador.self) private var nav
    @Environment(DatosViewModel.self) private var datos

    @State private var monto = ""
    @State private var mostrarError = false
    @State private var cargando = false
    @State private var errorServidor: String?

    private var montoValor: Double? { Formatos.numero(desde: monto) }
    private var montoValido: Bool { (montoValor ?? 0) > 0 }
    private var saldoTras: Double { max(resumen.saldoPendiente - (montoValor ?? 0), 0) }

    var body: some View {
        PantallaCredimil(titulo: "Registrar pago",
                         subtitulo: "\(Formatos.idCredito(resumen.idCredito)) · \(resumen.cliente)") {
            BarraRegreso(titulo: "Detalle de crédito")
        } contenido: {
            VStack(spacing: 24) {
                Seccion("Resumen del crédito") {
                    CardView {
                        FilaDato(etiqueta: "Cliente", valor: resumen.cliente)
                        SeparadorFila()
                        FilaDato(etiqueta: "Saldo pendiente", valor: Formatos.monedaMXN(resumen.saldoPendiente))
                        SeparadorFila()
                        FilaDato(etiqueta: "Pago semanal", valor: Formatos.monedaMXN(resumen.pagoSemanal))
                    }
                }

                Seccion("Datos del pago") {
                    CardView {
                        InputTextField(etiqueta: "Monto *",
                                        placeholder: "0.00",
                                        texto: $monto,
                                        conError: mostrarError && !montoValido,
                                        teclado: .decimalPad,
                                        prefijo: "$")
                    }
                    if mostrarError && !montoValido {
                        AvisoError(titulo: "Revisa el monto", mensajes: ["Ingresa un monto mayor que $0.00."])
                    } else if let errorServidor {
                        AvisoError(titulo: "No pudimos registrar el pago", mensajes: [errorServidor])
                    } else {
                        NotaAyuda(texto: "Pago semanal precargado. Puedes ajustar el monto.\nFecha de registro: \(Formatos.fechaNumerica(Date())).")
                    }
                }

                CardView {
                    FilaDato(etiqueta: "Saldo tras el pago", valor: Formatos.monedaMXN(saldoTras), destacado: true)
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Registrar pago", cargando: cargando) {
                Task { await registrar() }
            }
        }
        .onAppear {
            if monto.isEmpty, resumen.pagoSemanal > 0 {
                monto = String(format: "%.2f", min(resumen.pagoSemanal, max(resumen.saldoPendiente, 0)))
            }
        }
    }

    private func registrar() async {
        errorServidor = nil
        mostrarError = true
        guard let valor = montoValor, valor > 0 else { return }
        cargando = true
        defer { cargando = false }
        do {
            let id = try await CredimilService.shared.registrarPago(credito: resumen.idCredito, monto: valor)
            nav.reemplazar(con: .pagoRegistrado(PagoRegistrado(
                idPago: id, idCredito: resumen.idCredito, cliente: resumen.cliente,
                monto: valor, fecha: Date(), saldoRestante: max(resumen.saldoPendiente - valor, 0))))
        } catch {
            errorServidor = error.localizedDescription
        }
    }
}
