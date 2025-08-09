import SwiftUI

struct Paso9View: View {
    @Binding var customEquipos: String
    @Binding var errorAlGuardar: String?
    let onGuardar: (String) -> Void
    let onAvanzar: () -> Void
    let onRetroceder: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack(alignment: .topLeading) {
                if customEquipos.isEmpty {
                    Text("Ingresa Equipos Utilizados")
                        .foregroundColor(.gray)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 12)
                }
                TextEditor(text: $customEquipos)
                    .frame(height: 100)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
                    .padding(.vertical, 4)
            }
            if !customEquipos.isEmpty {
                Text("Equipos utilizados ingresados: \(customEquipos)")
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
                if customEquipos.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    errorAlGuardar = "Por favor, especifica los equipos utilizados."
                    return
                }
                onGuardar(customEquipos)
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
            print("Paso9View onAppear, customEquipos:", customEquipos)
            errorAlGuardar = nil
        }
    }
}

#Preview {
    Paso9View(
        customEquipos: .constant(""),
        errorAlGuardar: .constant(nil),
        onGuardar: { _ in },
        onAvanzar: { },
        onRetroceder: { }
    )
} 