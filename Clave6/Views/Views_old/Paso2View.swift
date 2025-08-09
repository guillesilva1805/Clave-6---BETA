import SwiftUI

struct Paso2View: View {
    @Binding var selectedFrente: UUID?
    @Binding var errorAlGuardar: String?
    let frentes: [Frente]
    let onGuardar: (Frente, @escaping () -> Void) -> Void
    let onAvanzar: () -> Void
    let onRetroceder: () -> Void
    @Binding var isLoading: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker(selection: $selectedFrente, label: Text("")) {
                Text("Selecciona un frente de trabajo").foregroundColor(.gray).tag(UUID?.none)
                ForEach(frentes) { frente in
                    Text(frente.frentes).tag(Optional(frente.id))
                }
            }
            .pickerStyle(.menu)
            .padding()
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
            if let selected = selectedFrente, let frente = frentes.first(where: { $0.id == selected }) {
                Text("Frente seleccionado: \(frente.frentes)")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding(.top, 8)
            }
            Button(action: {
                if let selected = selectedFrente, let frente = frentes.first(where: { $0.id == selected }) {
                    isLoading = true
                    onGuardar(frente) {
                        isLoading = false
                        errorAlGuardar = nil
                        onAvanzar()
                    }
                } else {
                    errorAlGuardar = "Por favor, selecciona un frente de trabajo."
                }
            }) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    Text("Continuar")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            .disabled(isLoading)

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
            print("Paso2View onAppear, selectedFrente:", selectedFrente ?? "nil")
            print("Paso2View onAppear, frentes:", frentes)
            errorAlGuardar = nil
        }
    }
}

#Preview {
    Paso2View(
        selectedFrente: .constant(nil),
        errorAlGuardar: .constant(nil),
        frentes: [Frente(id: UUID(), frentes: "Frente A")],
        onGuardar: { _,_  in },
        onAvanzar: { },
        onRetroceder: { },
        isLoading: .constant(false)
    )
} 