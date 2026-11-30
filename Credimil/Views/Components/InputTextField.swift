import SwiftUI

/// Campo dentro de una tarjeta blanca: etiqueta pequeña arriba y texto abajo.
/// Con `conError` la etiqueta, el texto y el placeholder se pintan en rojo.
struct InputTextField: View {
    let etiqueta: String
    let placeholder: String
    @Binding var texto: String

    var seguro = false
    var conError = false
    var teclado: UIKeyboardType = .default
    var mayusculas: TextInputAutocapitalization = .never
    var tipoContenido: UITextContentType?
    var longitudMaxima: Int?
    var soloMayusculas = false
    var prefijo: String?

    @State private var visible = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(etiqueta)
                .font(.credimil(12, .medium))
                .foregroundStyle(conError ? Tema.error : Tema.textoSecundario)

            HStack(spacing: 6) {
                if let prefijo {
                    Text(prefijo)
                        .font(.credimil(16, .medium))
                        .foregroundStyle(conError ? Tema.error : Tema.texto)
                }
                entrada
                    .font(.credimil(16, .medium))
                    .foregroundStyle(conError ? Tema.error : Tema.texto)
                    .tint(Tema.verde)
                    .keyboardType(teclado)
                    .textInputAutocapitalization(mayusculas)
                    .autocorrectionDisabled()
                    .textContentType(tipoContenido)

                if seguro {
                    Button {
                        visible.toggle()
                    } label: {
                        Image(systemName: visible ? "eye.slash" : "eye")
                            .font(.system(size: 16))
                            .foregroundStyle(Tema.textoSecundario)
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(visible ? "Ocultar contraseña" : "Mostrar contraseña")
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
        .onChange(of: texto) { _, nuevo in
            var ajustado = soloMayusculas ? nuevo.uppercased() : nuevo
            if let longitudMaxima, ajustado.count > longitudMaxima {
                ajustado = String(ajustado.prefix(longitudMaxima))
            }
            if ajustado != nuevo { texto = ajustado }
        }
    }

    @ViewBuilder
    private var entrada: some View {
        let prompt = Text(placeholder)
            .foregroundStyle(conError ? Tema.error.opacity(0.85) : Tema.placeholder)

        if seguro && !visible {
            SecureField("", text: $texto, prompt: prompt)
        } else {
            TextField("", text: $texto, prompt: prompt)
        }
    }
}
