import SwiftUI

struct Paso1View: View {
    @Binding var selectedSupervisor: String
    @Binding var errorAlGuardar: String?
    let supervisores: [Supervisor]
    let onGuardar: (String) -> Void
    let onAvanzar: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("SELECCIONA SUPERVISOR")
                .font(.title3)
                .fontWeight(.medium)
            
            HStack {
                Picker(selection: $selectedSupervisor, label: Text("")) {
                    Text("Selecciona un supervisor").foregroundColor(.gray).tag("")
                    ForEach(supervisores) { sup in
                        Text(sup.nombreYApellido).tag(sup.nombreYApellido)
                    }
                }
                .pickerStyle(.menu)
                .padding()
                Button(action: {
                    // Recargar supervisores (puedes pasar una closure si lo deseas)
                }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.blue)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.blue, lineWidth: 1))
                }
                .accessibilityLabel("Recargar supervisores")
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
            if !selectedSupervisor.isEmpty {
                Text("Supervisor seleccionado: \(selectedSupervisor)")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding(.top, 8)
            }
            Button(action: {
                if selectedSupervisor.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    errorAlGuardar = "Por favor, selecciona un supervisor."
                    return
                }
                onGuardar(selectedSupervisor)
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
        }
        .padding()
    }
}

#Preview {
    Paso1View(
        selectedSupervisor: .constant(""),
        errorAlGuardar: .constant(nil),
        supervisores: [Supervisor(id: UUID(), nombreYApellido: "Juan Pérez")],
        onGuardar: { _ in },
        onAvanzar: { }
    )
} 
