import SwiftUI

struct Paso10View: View {
    @Binding var customMateriales: String
    @Binding var errorAlGuardar: String?
    let onGuardar: (String) -> Void
    let onAvanzar: () -> Void
    let onRetroceder: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack(alignment: .topLeading) {
                if customMateriales.isEmpty {
                    Text("Cargar materiales utilizados")
                        .foregroundColor(.gray)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 12)
                }
                TextEditor(text: $customMateriales)
                    .frame(height: 100)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
                    .padding(.vertical, 4)
            }
            if !customMateriales.isEmpty {
                Text("Materiales utilizados ingresados: \(customMateriales)")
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
                if customMateriales.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    errorAlGuardar = "Por favor, especifica los materiales utilizados."
                    return
                }
                onGuardar(customMateriales)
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
            print("Paso10View onAppear, customMateriales:", customMateriales)
            errorAlGuardar = nil
        }
    }
}

#Preview {
    Paso10View(
        customMateriales: .constant(""),
        errorAlGuardar: .constant(nil),
        onGuardar: { _ in },
        onAvanzar: { },
        onRetroceder: { }
    )
} 