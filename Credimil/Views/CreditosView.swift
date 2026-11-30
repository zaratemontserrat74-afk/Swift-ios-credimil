import SwiftUI

/// 16 · Créditos
struct CreditosView: View {
    @Environment(DatosViewModel.self) private var datos
    @Environment(Navegador.self) private var nav

    var body: some View {
        PantallaCredimil(titulo: "Créditos", subtitulo: subtitulo) {
            BarraMarca {
                AccionesRaiz(etiquetaAgregar: "Otorgar crédito") { otorgar() }
            }
        } contenido: {
            ContenidoCargable(estado: datos.estadoCreditos, reintentar: { Task { await datos.cargarCreditos(forzar: true) } }) {
                if datos.creditos.isEmpty {
                    VistaVacia(icono: "creditcard", titulo: "Aún no hay créditos",
                                mensaje: "Otorga el primer crédito eligiendo un cliente y un producto.")
                } else {
                    VStack(spacing: 16) {
                        AvisoSinConexion(visible: datos.sinConexion)
                        resumen
                        Seccion("Créditos registrados", nota: "Selecciona un crédito para consultar sus pagos.") {
                            CardView {
                                ForEach(Array(datos.creditos.enumerated()), id: \.element.id) { i, c in
                                    if i > 0 { SeparadorFila() }
                                    FilaNavegable(accion: { nav.ir(.credito(c.idCredito)) }) {
                                        TextoPrincipal(texto: datos.cliente(c.idCliente)?.nombreCompleto
                                                       ?? Formatos.idCliente(c.idCliente))
                                        TextoSecundario(texto: "\(Formatos.idCredito(c.idCredito)) · \(Formatos.fecha(desdeAPI: c.fechaRegistro))")
                                        Text(Formatos.monedaMXN(c.monto))
                                            .font(.credimil(16, .bold))
                                            .foregroundStyle(Tema.texto)
                                            .padding(.top, 2)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Otorgar crédito") { otorgar() }
        }
        .task { await datos.cargarCreditos() }
        .refreshable { await datos.cargarCreditos(forzar: true) }
    }

    /// Total colocado, en una tarjeta de vidrio.
    private var resumen: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Total otorgado")
                .font(.credimil(13, .medium))
                .foregroundStyle(Tema.blancoSecundario)
            Text(Formatos.moneda(datos.creditos.reduce(0) { $0 + $1.monto }))
                .font(.credimil(32, .extrabold))
                .tracking(-0.8)
                .foregroundStyle(Tema.blanco)
            Text("MXN en \(datos.creditos.count) \(datos.creditos.count == 1 ? "crédito" : "créditos")")
                .font(.credimil(13, .medium))
                .foregroundStyle(Tema.menta)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .estiloVidrio()
    }

    private var subtitulo: String {
        let n = datos.creditos.count
        return (n == 1 ? "1 crédito registrado" : "\(n) créditos registrados") + " · Montos en MXN"
    }

    private func otorgar() { nav.ir(.otorgarCliente(productoPreseleccionado: nil)) }
}

#if DEBUG
#Preview("Créditos con datos de prueba") {
    NavigationStack { CreditosView() }
        .environment(DatosViewModel.deMuestra())
        .environment(Navegador())
        .environment(SesionViewModel())
        .preferredColorScheme(.dark)
}
#endif
