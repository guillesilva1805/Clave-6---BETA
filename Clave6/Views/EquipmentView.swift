import SwiftUI

struct EquipmentView: View {
    let reportID: String
    
    @State private var equipos: [String] = []
    @State private var selectedEquipos: Set<String> = []
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToMaterials = false
    
    // Ejemplo de lista de equipos; en una app real podrías cargarla de un endpoint o configurarla estáticamente
    private let opcionesEquipos = [
        "Perforadora X-200",
        "Camión Volquete 14m3",
        "Generador Honda 5kVA",
        "Grúa Telescópica",
        "Bulldozer D8"
    ]
    
    var body: some View {
        Form {
            Section(header: Text("Equipos Utilizados")) {
                ForEach(opcionesEquipos, id: \.self) { equipo in
                    MultipleSelectionRow(title: equipo, isSelected: selectedEquipos.contains(equipo)) {
                        if selectedEquipos.contains(equipo) {
                            selectedEquipos.remove(equipo)
                        } else {
                            selectedEquipos.insert(equipo)
                        }
                    }
                }
            }
            
            if let err = errorMsg {
                Section {
                    Text(err)
                        .foregroundColor(.red)
                }
            }
            
            Section {
                Button(action: {
                    Task {
                        isLoading = true
                        errorMsg = nil
                        let lista = Array(selectedEquipos)
                        do {
                            // Supabase: guardar equipos
                            let insertObj = EquiposInsert(reportID: reportID, equipos: lista)
                            _ = try await SupabaseClientManager.shared.client
                                .from("equipos")
                                .insert(insertObj)
                                .execute()
                            navigateToMaterials = true
                        } catch {
                            errorMsg = error.localizedDescription
                        }
                        isLoading = false
                    }
                }) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Guardar Equipos")
                    }
                }
                .disabled(isLoading || selectedEquipos.isEmpty)
            }
        }
        .navigationTitle("Equipos")
        .navigationDestination(isPresented: $navigateToMaterials) {
            MaterialsView(reportID: reportID)
        }
    }
    
    private func enviarEquipos() {
        isLoading = true
        errorMsg = nil
        let lista = Array(selectedEquipos)
        APIService.shared.enviarEquipos(reportID: reportID, equipos: lista) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.éxito:
                    navigateToMaterials = true
                case .success(let resp):
                    errorMsg = resp.mensaje
                case .failure(let err):
                    errorMsg = err.localizedDescription
                }
            }
        }
    }
}

// Componente auxiliar para selección múltiple
struct MultipleSelectionRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                }
            }
        }
        .foregroundColor(.primary)
    }
}

struct EquiposInsert: Encodable {
    let reportID: String
    let equipos: [String]
}

#Preview {
    NavigationStack {
        EquipmentView(reportID: "123")
    }
}
