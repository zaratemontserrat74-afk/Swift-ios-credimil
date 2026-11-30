import Foundation

enum Formatos {
    private static let mx = Locale(identifier: "es_MX")

    private static let formateadorMoneda: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "en_US") // separadores 5,000.00 como en el diseño
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        return f
    }()

    /// 5000 → "$5,000.00"
    static func moneda(_ valor: Double) -> String {
        "$" + (formateadorMoneda.string(from: NSNumber(value: valor)) ?? String(format: "%.2f", valor))
    }

    /// 5000 → "$5,000.00 MXN"
    static func monedaMXN(_ valor: Double) -> String {
        moneda(valor) + " MXN"
    }

    /// "12 nov 2026"
    static func fechaCorta(_ fecha: Date) -> String {
        let f = DateFormatter()
        f.locale = mx
        f.dateFormat = "d MMM yyyy"
        return f.string(from: fecha).replacingOccurrences(of: ".", with: "")
    }

    /// "12/11/2026"
    static func fechaNumerica(_ fecha: Date) -> String {
        let f = DateFormatter()
        f.locale = mx
        f.dateFormat = "dd/MM/yyyy"
        return f.string(from: fecha)
    }

    /// "2026-11-12" (MySQL) → "12/11/2026"
    static func fecha(desdeAPI texto: String?) -> String {
        guard let texto, !texto.isEmpty else { return "—" }
        let entrada = DateFormatter()
        entrada.locale = Locale(identifier: "en_US_POSIX")
        entrada.dateFormat = "yyyy-MM-dd"
        guard let fecha = entrada.date(from: String(texto.prefix(10))) else { return texto }
        return fechaNumerica(fecha)
    }

    static func semanas(_ n: Int) -> String { n == 1 ? "1 semana" : "\(n) semanas" }

    static func idUsuario(_ id: Int) -> String { String(format: "USR-%05d", id) }
    static func idCliente(_ id: Int) -> String { String(format: "CLI-%05d", id) }
    static func idProducto(_ id: Int) -> String { String(format: "PRO-%05d", id) }
    static func idCredito(_ id: Int) -> String { String(format: "CR-%05d", id) }
    static func idPago(_ id: Int) -> String { String(format: "PAG-%05d", id) }

    /// Convierte lo que escribe el usuario ("$5,000.50") a número.
    static func numero(desde texto: String) -> Double? {
        let limpio = texto
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespaces)
        guard !limpio.isEmpty else { return nil }
        return Double(limpio)
    }
}
