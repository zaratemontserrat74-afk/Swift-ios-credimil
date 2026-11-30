import Foundation

enum Validadores {
    static func estaVacio(_ texto: String) -> Bool {
        texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// 18 caracteres alfanuméricos.
    static func esCURPValida(_ curp: String) -> Bool {
        coincide(curp, "^[A-Z0-9]{18}$")
    }

    /// 4–20 caracteres, sin espacios.
    static func esUsuarioValido(_ usuario: String) -> Bool {
        coincide(usuario, "^\\S{4,20}$")
    }

    /// Mínimo 8 caracteres, una mayúscula y un número.
    static func esPasswordValida(_ password: String) -> Bool {
        password.count >= 8
            && password.rangeOfCharacter(from: .uppercaseLetters) != nil
            && password.rangeOfCharacter(from: .decimalDigits) != nil
    }

    static func esEmailValido(_ email: String) -> Bool {
        coincide(email, "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")
    }

    private static func coincide(_ texto: String, _ patron: String) -> Bool {
        texto.range(of: patron, options: .regularExpression) != nil
    }
}
