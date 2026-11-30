import Foundation

/// Configuración de la API Credimil (proyecto `acreditadora-api`, Java + Jersey).
/// Todos los recursos viven bajo `/api/Acreditadora/...`.
enum APIConfig {
    /// Producción en Railway.
    /// Para probar con la API en tu Mac usa: `http://localhost:8080/api/Acreditadora`
    static let baseURL = URL(string: "https://acreditadoraios-production.up.railway.app/api/Acreditadora")!

    /// Segundos máximos de espera por petición.
    static let timeout: TimeInterval = 25
}
