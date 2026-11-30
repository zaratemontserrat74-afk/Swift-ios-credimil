# Credimil · iOS (SwiftUI)

App administrativa para gestionar clientes, productos de crédito, créditos otorgados y pagos semanales. Consume la API REST `acreditadora-api` (Railway) y guarda una copia local con SwiftData.

## Abrir y correr
1. Descomprime el zip y abre **`Credimil.xcodeproj`** (Xcode 16 o superior, iOS 17+).
2. Target **Credimil** → *Signing & Capabilities* → elige tu Team.
3. ⌘R.

## Arquitectura (MVVM)
```
Credimil/
├── CredimilApp.swift        Entrada: pantalla de carga, sesión, SwiftData
├── Models/                  Cliente, Producto, Credito, Pago, Usuario,
│                            ModelosLocales (@Model de SwiftData), DatosDePrueba (mock)
├── Services/                APIConfig, APIClient, CredimilService (endpoints REST),
│                            AlmacenLocal (SwiftData), Formatos, Validadores
├── ViewModel/               DatosViewModel, SesionViewModel, LoginViewModel,
│                            RegistroViewModel, RegistrarClienteViewModel,
│                            RegistrarProductoViewModel, Navegador (rutas)
├── Views/                   Una pantalla por archivo
│   └── Components/          Componentes reutilizables (CardView, PrimaryButton,
│                            InputTextField, VistaVacia, AvisoError, Tema…)
├── Fonts/                   Plus Jakarta Sans (licencia OFL)
├── Preview Content/         Preview Assets
└── Assets.xcassets          Logo, ícono de la app, colores
```

## Requerimientos del proyecto final
| Requerimiento | Dónde se cumple |
|---|---|
| **A1** NavigationStack con ≥ 3 vistas conectadas | `PrincipalView` (una NavigationStack por pestaña) y `FlujoAccesoView` |
| **A2** Detalle desde una lista | Clientes → `DetalleClienteView`, Productos → `DetalleProductoView`, Créditos → `DetalleCreditoView` |
| **A2** Flujo modal | `.sheet` para `RegistrarClienteView` y `RegistrarProductoView` |
| **B1** ≥ 3 componentes reutilizables | `CardView`, `PrimaryButton`, `InputTextField`, `VistaVacia`, `AvisoError`, `IndicadorPaso`, `PantallaCredimil`… |
| **B2** Text e Image | En todas las pantallas; `Image("LogoIcono")` en el encabezado y la pantalla de carga |
| **B2** Controles | `TextField` y `SecureField` (`InputTextField`), `Button`, `Toggle` (Recordar mi usuario, `LoginView`), `Picker` segmentado (orden en `ClientesView` y `ProductosView`), `Stepper` (plazo en `RegistrarProductoView`) |
| **C1** VStack, HStack, ZStack | `PantallaCredimil`, `SplashView`, `ConfirmacionView`, filas |
| **C2** List / ScrollView | `ScrollView` en todas las pantallas (`PantallaCredimil`) con listas de clientes, productos, créditos y pagos |
| **C3** Paleta de máximo 5 colores | `Views/Components/Tema.swift` |
| **D1** @State | Formularios, selección de cliente/producto, orden, hojas modales |
| **D2** SwiftData | `Models/ModelosLocales.swift` + `Services/AlmacenLocal.swift`: copia local de clientes, productos y créditos; se muestra sin conexión |
| **D2** API REST | `Services/CredimilService.swift` (login, usuarios, clientes, productos, créditos, pagos) |

## Paleta (5 colores)
| Color | Hex | Uso |
|---|---|---|
| Azul noche | #0B1B33 | Fondo y texto en tarjetas |
| Verde petróleo | #0B5A4A | Degradado del fondo |
| Esmeralda | #10B981 | Botones, enlaces, selección |
| Blanco | #FFFFFF | Tarjetas, campos, texto sobre fondo oscuro |
| Rojo | #DC2626 | Errores |

Los tonos secundarios son estos mismos colores con opacidad (p. ej. texto secundario = azul noche al 60%).

## Detalles de la API a corregir
1. `PagoController.getPagosPorCredito`: cambia `rs.getInt("id_pago")` por `rs.getInt("id_pagos")`; si no, la lista de pagos siempre llega vacía.
2. `registrarCliente` con CURP repetida responde 201 con `idCliente: -1`; la app ya lo detecta, pero lo correcto sería un 409.
