import SwiftUI

/// Pantalla de carga animada que se muestra al abrir la app.
/// Empieza con el ícono centrado, igual que la pantalla de arranque del sistema
/// (Info.plist → UILaunchScreen), para que el cambio no se note.
struct SplashView: View {
    /// Se llama cuando termina la animación.
    let alTerminar: () -> Void

    @State private var subirIcono = false
    @State private var mostrarTexto = false
    @State private var pulso = false

    var body: some View {
        ZStack {
            FondoCredimil()

            // Brillo detrás del ícono
            Circle()
                .fill(Tema.esmeralda.opacity(pulso ? 0.28 : 0.12))
                .frame(width: 220, height: 220)
                .blur(radius: 50)
                .offset(y: subirIcono ? -50 : 0)

            Image("LogoIcono")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .scaleEffect(pulso ? 1.04 : 1)
                .offset(y: subirIcono ? -50 : 0)
                .accessibilityHidden(true)

            Image("LogoTexto")
                .resizable()
                .scaledToFit()
                .frame(width: 190)
                .opacity(mostrarTexto ? 1 : 0)
                .offset(y: mostrarTexto ? 62 : 80)
                .accessibilityLabel("Credimil")

            VStack {
                Spacer()
                ProgressView()
                    .tint(Tema.menta)
                    .opacity(mostrarTexto ? 1 : 0)
                    .padding(.bottom, 48)
            }
        }
        .task {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { subirIcono = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.25)) { mostrarTexto = true }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true).delay(0.4)) { pulso = true }
            try? await Task.sleep(for: .seconds(1.8))
            alTerminar()
        }
    }
}

#Preview {
    SplashView {}
        .preferredColorScheme(.dark)
}
