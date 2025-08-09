import SwiftUI

struct Paso6View: View {
    @Binding var customMetrado: String
    @Binding var errorAlGuardar: String?
    let onGuardar: (String) -> Void
    let onAvanzar: () -> Void
    let onRetroceder: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack(alignment: .topLeading) {
                if customMetrado.isEmpty {
                    Text("Cargar Metrado")
                        .foregroundColor(.gray)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 12)
                }
                TextEditor(text: $customMetrado)
                    .frame(height: 100)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
                    .padding(.vertical, 4)
            }
            if !customMetrado.isEmpty {
                Text("Metrado ingresado: \(customMetrado)")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding(.top, 8)
            }
            if let error = errorAlGuardar {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text(error)
                        .foregroundColor(.red)
                        .font(.body)
                }
                .padding(.top, 8)
            }
            Button(action: {
                if customMetrado.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    errorAlGuardar = "Por favor, especifica el metrado."
                    return
                }
                onGuardar(customMetrado)
                errorAlGuardar = nil
                onAvanzar()
            }) {
                Text("Continuar")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)

            Button("Retroceder") {
                onRetroceder()
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.gray.opacity(0.2))
            .foregroundColor(.blue)
            .cornerRadius(8)
        }
        .padding()
        .onAppear {
            print("Paso6View onAppear, customMetrado:", customMetrado)
            errorAlGuardar = nil
        }
    }
}

#Preview {
    Paso6View(
        customMetrado: .constant(""),
        errorAlGuardar: .constant(nil),
        onGuardar: { _ in },
        onAvanzar: { },
        onRetroceder: { }
    )
} 