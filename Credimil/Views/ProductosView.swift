import SwiftUI

/// 12 · Lista de productos (pestaña Productos).
struct ProductosView: View {
    enum Orden: String, CaseIterable, Identifiable {
        case monto = "Monto"
        case plazo = "Plazo"
        var id: String { rawValue }
    }

    @Environment(DatosViewModel.self) private var datos
    @Environment(Navegador.self) private var nav

    @State private var orden: Orden = .monto
    @State private var mostrarRegistro = false

    private var productosOrdenados: [Producto] {
        switch orden {
        case .monto: return datos.productos.sorted { $0.monto < $1.monto }
        case .plazo: return datos.productos.sorted { $0.plazo < $1.plazo }
        }
    }

    var body: some View {
        PantallaCredimil(titulo: "Productos", subtitulo: subtitulo) {
            BarraMarca {
                AccionesRaiz(etiquetaAgregar: "Registrar producto") { mostrarRegistro = true }
            }
        } contenido: {
            ContenidoCargable(estado: datos.estadoProductos, reintentar: { Task { await datos.cargarProductos(forzar: true) } }) {
                if datos.productos.isEmpty {
                    VistaVacia(icono: "shippingbox", titulo: "Aún no hay productos",
                                mensaje: "Registra un producto para empezar a otorgar créditos.")
                } else {
                    VStack(spacing: 20) {
                        AvisoSinConexion(visible: datos.sinConexion)

                        Picker("Ordenar por", selection: $orden) {
                            ForEach(Orden.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)

                        Seccion("Productos disponibles", nota: "Selecciona un producto para ver sus condiciones.") {
                            CardView {
                                ForEach(Array(productosOrdenados.enumerated()), id: \.element.id) { i, p in
                                    if i > 0 { SeparadorFila() }
                                    FilaNavegable(accion: { nav.ir(.producto(p.idProducto)) }) {
                                        Text(Formatos.monedaMXN(p.monto))
                                            .font(.credimil(18, .bold))
                                            .foregroundStyle(Tema.texto)
                                        TextoSecundario(texto: "Plazo: \(Formatos.semanas(p.plazo))")
                                        TextoSecundario(texto: "Pago semanal: \(Formatos.moneda(p.pagoSemanal))")
                                    }
                                }
                            }
                        }
                    }
                }
            }
        } inferior: {
            PrimaryButton(titulo: "Registrar producto") { mostrarRegistro = true }
        }
        .task { await datos.cargarProductos() }
        .refreshable { await datos.cargarProductos(forzar: true) }
        // Flujo modal: hoja para agregar un nuevo producto.
        .sheet(isPresented: $mostrarRegistro) {
            RegistrarProductoView { producto in
                mostrarRegistro = false
                nav.ir(.productoRegistrado(producto))
            }
            .environment(datos)
            .presentationDragIndicator(.visible)
        }
    }

    private var subtitulo: String {
        let n = datos.productos.count
        return (n == 1 ? "1 producto disponible" : "\(n) productos disponibles") + " · Montos en MXN"
    }
}

#if DEBUG
#Preview("Productos con datos de prueba") {
    NavigationStack { ProductosView() }
        .environment(DatosViewModel.deMuestra())
        .environment(Navegador())
        .environment(SesionViewModel())
        .preferredColorScheme(.dark)
}
#endif
