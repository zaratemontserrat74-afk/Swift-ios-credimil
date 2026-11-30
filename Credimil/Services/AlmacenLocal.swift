import Foundation
import SwiftData

/// Almacenamiento local con SwiftData.
/// Cada vez que la API responde, se reemplaza la copia local; si la API falla, se lee de aquí.
@MainActor
struct AlmacenLocal {
    let contexto: ModelContext

    /// Contenedor de la app. Si el almacén en disco falla, usa uno en memoria para no cerrar la app.
    static func crearContenedor() -> ModelContainer {
        let esquema = Schema([ClienteGuardado.self, ProductoGuardado.self, CreditoGuardado.self])
        do {
            return try ModelContainer(for: esquema)
        } catch {
            let enMemoria = ModelConfiguration(schema: esquema, isStoredInMemoryOnly: true)
            // Si esto también falla, no hay forma de continuar.
            return try! ModelContainer(for: esquema, configurations: enMemoria)
        }
    }

    // MARK: Clientes

    func guardar(clientes: [Cliente]) {
        try? contexto.delete(model: ClienteGuardado.self)
        clientes.forEach { contexto.insert(ClienteGuardado($0)) }
        try? contexto.save()
    }

    func clientes() -> [Cliente] {
        let orden = FetchDescriptor<ClienteGuardado>(sortBy: [SortDescriptor(\.idCliente, order: .reverse)])
        return ((try? contexto.fetch(orden)) ?? []).map(\.cliente)
    }

    // MARK: Productos

    func guardar(productos: [Producto]) {
        try? contexto.delete(model: ProductoGuardado.self)
        productos.forEach { contexto.insert(ProductoGuardado($0)) }
        try? contexto.save()
    }

    func productos() -> [Producto] {
        let orden = FetchDescriptor<ProductoGuardado>(sortBy: [SortDescriptor(\.monto)])
        return ((try? contexto.fetch(orden)) ?? []).map(\.producto)
    }

    // MARK: Créditos

    func guardar(creditos: [Credito]) {
        try? contexto.delete(model: CreditoGuardado.self)
        creditos.forEach { contexto.insert(CreditoGuardado($0)) }
        try? contexto.save()
    }

    func creditos() -> [Credito] {
        let orden = FetchDescriptor<CreditoGuardado>(sortBy: [SortDescriptor(\.idCredito, order: .reverse)])
        return ((try? contexto.fetch(orden)) ?? []).map(\.credito)
    }
}
