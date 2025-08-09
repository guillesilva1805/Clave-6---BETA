import SwiftUI

struct Paso12View: View {
    @Binding var customRecursos: String
    @Binding var errorAlGuardar: String?
    let onGuardar: (String) -> Void
    let onAvanzar: () -> Void
    let onRetroceder: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack(alignment: .topLeading) {
                if customRecursos.isEmpty {
                    Text("Cargar restricciones de recursos")
                        .foregroundColor(.gray)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 12)
                }
                TextEditor(text: $customRecursos)
                    .frame(height: 100)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
                    .padding(.vertical, 4)
            }
            if !customRecursos.isEmpty {
                Text("Restricciones de recursos ingresadas: \(customRecursos)")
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
                if customRecursos.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    errorAlGuardar = "Por favor, especifica las restricciones de recursos."
                    return
                }
                onGuardar(customRecursos)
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

            Button(action: {
                onRetroceder()
            }) {
                Text("Retroceder")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.blue)
                    .cornerRadius(8)
                    .contentShape(Rectangle())
            }
        }
        .padding()
        .onAppear {
            print("Paso12View onAppear, customRecursos:", customRecursos)
            errorAlGuardar = nil
        }
    }
}

#Preview {
    Paso12View(
        customRecursos: .constant(""),
        errorAlGuardar: .constant(nil),
        onGuardar: { _ in },
        onAvanzar: { },
        onRetroceder: { }
    )
} 