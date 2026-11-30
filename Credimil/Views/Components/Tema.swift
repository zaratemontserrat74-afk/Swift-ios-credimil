import SwiftUI

extension Color {
    /// Color desde hexadecimal: `Color(hex: 0x0B1B33)`.
    init(hex: UInt32, opacidad: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacidad)
    }
}

/// Paleta de Credimil: **5 colores**. Todo lo demás son estos mismos colores con opacidad.
enum Tema {

    // MARK: - Los 5 colores de la app

    /// 1 · Azul noche: fondo y texto sobre tarjetas.
    static let azulNoche = Color(hex: 0x0B1B33)
    /// 2 · Verde petróleo: segundo color del degradado del fondo.
    static let petroleo = Color(hex: 0x0B5A4A)
    /// 3 · Esmeralda: botones, enlaces, selección y acentos.
    static let esmeralda = Color(hex: 0x10B981)
    /// 4 · Blanco: tarjetas, campos y texto sobre el fondo oscuro.
    static let blanco = Color(hex: 0xFFFFFF)
    /// 5 · Rojo: errores.
    static let rojo = Color(hex: 0xDC2626)

    // MARK: - Usos (derivados de los 5 colores)

    static let texto = azulNoche
    static let textoSecundario = azulNoche.opacity(0.6)
    static let placeholder = azulNoche.opacity(0.4)
    static let separador = azulNoche.opacity(0.08)
    static let bordeOpcion = azulNoche.opacity(0.35)

    static let verde = esmeralda
    static let menta = esmeralda

    static let blancoSecundario = blanco.opacity(0.72)
    static let blancoTenue = blanco.opacity(0.55)
    static let tarjeta = blanco

    static let error = rojo
    static let fondoError = rojo.opacity(0.08)

    // MARK: - Medidas

    static let margen: CGFloat = 24
    static let radioTarjeta: CGFloat = 20
    static let radioBoton: CGFloat = 18
    static let radioAviso: CGFloat = 16

    // MARK: - Degradados

    /// Fondo: de azul noche (arriba a la izquierda) a verde petróleo (abajo a la derecha).
    /// `startPoint` y `endPoint` son `UnitPoint`: (0,0) es la esquina superior izquierda y (1,1) la inferior derecha.
    static let degradadoFondo = LinearGradient(
        colors: [azulNoche, petroleo],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Botón: esmeralda que se oscurece hacia petróleo. El `endPoint` sale del botón (x: 1.8)
    /// para que sólo se vea el inicio de la transición y el botón se mantenga verde.
    static let degradadoBoton = LinearGradient(
        colors: [esmeralda, petroleo],
        startPoint: .leading,
        endPoint: UnitPoint(x: 1.8, y: 0.5)
    )
}

/// Tipografía (Plus Jakarta Sans, incluida en la carpeta Fonts)
enum PesoFuente: String {
    case regular = "PlusJakartaSans-Regular"
    case medium = "PlusJakartaSans-Medium"
    case semibold = "PlusJakartaSans-SemiBold"
    case bold = "PlusJakartaSans-Bold"
    case extrabold = "PlusJakartaSans-ExtraBold"
}

extension Font {
    static func credimil(_ tamano: CGFloat, _ peso: PesoFuente = .regular) -> Font {
        .custom(peso.rawValue, size: tamano)
    }
}
