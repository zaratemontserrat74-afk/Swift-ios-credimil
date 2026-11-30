import SwiftUI
import SwiftData
import UIKit

@main
struct CredimilApp: App {
    @State private var sesion = SesionViewModel()
    @State private var datos: DatosViewModel
    @State private var mostrarSplash = true

    /// SwiftData: base de datos local de la app.
    private let contenedor: ModelContainer

    init() {
        let contenedor = AlmacenLocal.crearContenedor()
        self.contenedor = contenedor
        _datos = State(initialValue: DatosViewModel(almacen: AlmacenLocal(contexto: contenedor.mainContext)))
        Self.configurarBarraDePestanas()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Group {
                    if sesion.usuario != nil {
                        PrincipalView()
                            .transition(.opacity)
                    } else {
                        FlujoAccesoView()
                            .transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: sesion.usuario)

                if mostrarSplash {
                    SplashView {
                        withAnimation(.easeInOut(duration: 0.45)) { mostrarSplash = false }
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
            .environment(sesion)
            .environment(datos)
            .environment(\.locale, Locale(identifier: "es_MX"))
            .preferredColorScheme(.dark)
            .tint(Tema.esmeralda)
        }
        .modelContainer(contenedor)
    }

    /// Barra de pestañas de vidrio: deja ver el degradado del fondo.
    /// En iOS 26 el sistema aplica Liquid Glass automáticamente.
    private static func configurarBarraDePestanas() {
        let apariencia = UITabBarAppearance()
        apariencia.configureWithTransparentBackground()
        apariencia.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        apariencia.backgroundColor = UIColor(Tema.blanco).withAlphaComponent(0.06)
        apariencia.shadowColor = UIColor(Tema.blanco).withAlphaComponent(0.18)

        let fuente = UIFont(name: PesoFuente.semibold.rawValue, size: 11) ?? .systemFont(ofSize: 11, weight: .semibold)
        let normal = UIColor(Tema.blanco).withAlphaComponent(0.6)
        let seleccionado = UIColor(Tema.esmeralda)

        for layout in [apariencia.stackedLayoutAppearance, apariencia.inlineLayoutAppearance, apariencia.compactInlineLayoutAppearance] {
            layout.normal.iconColor = normal
            layout.normal.titleTextAttributes = [.foregroundColor: normal, .font: fuente]
            layout.selected.iconColor = seleccionado
            layout.selected.titleTextAttributes = [.foregroundColor: seleccionado, .font: fuente]
        }

        UITabBar.appearance().standardAppearance = apariencia
        UITabBar.appearance().scrollEdgeAppearance = apariencia
    }
}

/// Mantiene el gesto de deslizar para regresar aunque la barra de navegación esté oculta.
extension UINavigationController: UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1
    }
}
