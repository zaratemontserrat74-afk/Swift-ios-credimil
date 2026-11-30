import SwiftUI

/// Acciones de la barra superior en las pantallas raíz: cerrar sesión y agregar.
struct AccionesRaiz: View {
    let etiquetaAgregar: String
    let agregar: () -> Void

    @Environment(SesionViewModel.self) private var sesion
    @Environment(DatosViewModel.self) private var datos
    @State private var confirmarSalida = false

    var body: some View {
        BotonIcono(sistema: "rectangle.portrait.and.arrow.right", etiqueta: "Cerrar sesión") {
            confirmarSalida = true
        }
        BotonIcono(sistema: "plus", etiqueta: etiquetaAgregar, accion: agregar)
            .confirmationDialog("¿Quieres cerrar sesión?", isPresented: $confirmarSalida, titleVisibility: .visible) {
                Button("Cerrar sesión", role: .destructive) {
                    datos.limpiar()
                    sesion.cerrar()
                }
                Button("Cancelar", role: .cancel) {}
            }
    }
}
