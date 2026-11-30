import SwiftUI

/// Pestañas Clientes · Créditos · Productos, cada una con su propia pila de navegación.
struct PrincipalView: View {
    enum Pestana: Hashable { case clientes, creditos, productos }

    @State private var pestana: Pestana = .clientes
    @State private var navClientes = Navegador()
    @State private var navCreditos = Navegador()
    @State private var navProductos = Navegador()

    var body: some View {
        TabView(selection: $pestana) {
            pila(navClientes) { ClientesView() }
                .tabItem { Label("Clientes", systemImage: "person.2") }
                .tag(Pestana.clientes)

            pila(navCreditos) { CreditosView() }
                .tabItem { Label("Créditos", systemImage: "creditcard") }
                .tag(Pestana.creditos)

            pila(navProductos) { ProductosView() }
                .tabItem { Label("Productos", systemImage: "shippingbox") }
                .tag(Pestana.productos)
        }
    }

    private func pila<Raiz: View>(_ nav: Navegador, @ViewBuilder raiz: () -> Raiz) -> some View {
        NavegacionPestana(navegador: nav, raiz: raiz())
    }
}

private struct NavegacionPestana<Raiz: View>: View {
    @Bindable var navegador: Navegador
    let raiz: Raiz

    var body: some View {
        NavigationStack(path: $navegador.ruta) {
            raiz
                .navigationDestination(for: Ruta.self) { DestinoView(ruta: $0) }
        }
        .environment(navegador)
    }
}
