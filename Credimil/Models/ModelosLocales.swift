import Foundation
import SwiftData

// Modelos de SwiftData: copia local de lo que llega de la API REST.
// Permiten seguir consultando clientes, productos y créditos sin conexión.

@Model
final class ClienteGuardado {
    var idCliente: Int
    var nombre: String?
    var primerApellido: String?
    var segundoApellido: String?
    var curp: String?
    var fechaRegistro: String?
    var guardadoEl: Date

    init(_ c: Cliente) {
        idCliente = c.idCliente
        nombre = c.nombre
        primerApellido = c.primerApellido
        segundoApellido = c.segundoApellido
        curp = c.curp
        fechaRegistro = c.fechaRegistro
        guardadoEl = .now
    }

    var cliente: Cliente {
        Cliente(idCliente: idCliente, nombre: nombre, primerApellido: primerApellido,
                segundoApellido: segundoApellido, curp: curp, fechaRegistro: fechaRegistro)
    }
}

@Model
final class ProductoGuardado {
    var idProducto: Int
    var monto: Double
    var plazo: Int
    var pagoSemanal: Double
    var guardadoEl: Date

    init(_ p: Producto) {
        idProducto = p.idProducto
        monto = p.monto
        plazo = p.plazo
        pagoSemanal = p.pagoSemanal
        guardadoEl = .now
    }

    var producto: Producto {
        Producto(idProducto: idProducto, monto: monto, plazo: plazo, pagoSemanal: pagoSemanal)
    }
}

@Model
final class CreditoGuardado {
    var idCredito: Int
    var idCliente: Int
    var idProducto: Int
    var monto: Double
    var plazo: Int
    var fechaRegistro: String?
    var guardadoEl: Date

    init(_ c: Credito) {
        idCredito = c.idCredito
        idCliente = c.idCliente
        idProducto = c.idProducto
        monto = c.monto
        plazo = c.plazo
        fechaRegistro = c.fechaRegistro
        guardadoEl = .now
    }

    var credito: Credito {
        Credito(idCredito: idCredito, idCliente: idCliente, idProducto: idProducto,
                monto: monto, plazo: plazo, fechaRegistro: fechaRegistro)
    }
}
