import SwiftUI

/// "Privacidad · Ayuda"
struct PieLegal: View {
    var body: some View {
        HStack(spacing: 8) {
            Text("Privacidad")
            Text("·")
            Text("Ayuda")
        }
        .font(.credimil(12, .medium))
        .foregroundStyle(Tema.blancoTenue)
        .frame(maxWidth: .infinity)
    }
}
