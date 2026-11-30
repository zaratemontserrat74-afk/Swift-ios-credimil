#if DEBUG
import Foundation

/// Datos de ejemplo (mock) para los Previews de Xcode. No se incluyen en la versión final.
enum DatosDePrueba {
    static let clientes: [Cliente] = [
        Cliente(idCliente: 151, nombre: "Ana Sofía", primerApellido: "Martínez", segundoApellido: "Ruiz",
                curp: "MARA950214MJCRZN07", fechaRegistro: "2026-11-07"),
        Cliente(idCliente: 150, nombre: "José Luis", primerApellido: "Ramírez", segundoApellido: "García",
                curp: "RAGJ880923HDFMRS05", fechaRegistro: "2026-11-05"),
        Cliente(idCliente: 149, nombre: "María", primerApellido: "Hernández", segundoApellido: "López",
                curp: "HELM900512MDFRPR08", fechaRegistro: "2026-10-20"),
    ]

    static let productos: [Producto] = [
        Producto(idProducto: 12, monto: 5_000, plazo: 12, pagoSemanal: 500),
        Producto(idProducto: 13, monto: 8_000, plazo: 16, pagoSemanal: 600),
        Producto(idProducto: 14, monto: 10_000, plazo: 20, pagoSemanal: 600),
    ]

    static let creditos: [Credito] = [
        Credito(idCredito: 83, idCliente: 151, idProducto: 14, monto: 10_000, plazo: 20, fechaRegistro: "2026-11-07"),
        Credito(idCredito: 82, idCliente: 150, idProducto: 13, monto: 8_000, plazo: 16, fechaRegistro: "2026-11-05"),
        Credito(idCredito: 81, idCliente: 149, idProducto: 12, monto: 5_000, plazo: 12, fechaRegistro: "2026-10-27"),
    ]
}
#endif
