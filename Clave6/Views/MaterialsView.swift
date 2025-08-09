import SwiftUI

struct MaterialsView: View {
    let reportID: String
    
    // Lista de materiales que pueden cambiarse o cargarse estáticamente
    private let materialesDisponibles = [
        "Cemento", "Arena", "Grava", "Acero", "Madera"
    ]
    @State private var cantidades: [String: String] = [:]
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToSummary = false
    
    var body: some View {
        Form {
            Section(header: Text("Materiales Utilizados")) {
                ForEach(materialesDisponibles, id: \.self) { mat in
                    HStack {
                        Text(mat)
                        Spacer()
                        TextField("Cantidad", text: Binding(
                            get: { cantidades[mat] ?? "" },
                            set: { cantidades[mat] = $0 }
                        ))
                        .keyboardType(.numberPad)
                        .frame(width: 80)
                        .multilineTextAlignment(.trailing)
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
                        // Convertimos las cantidades ingresadas a Int
                        var payload: [String: Int] = [:]
                        for (mat, qtyStr) in cantidades {
                            if let qty = Int(qtyStr) {
                                payload[mat] = qty
                            }
                        }
                        do {
                            // Supabase: guardar materiales
                            let insertObj = MaterialesInsert(reportID: reportID, materiales: payload)
                            _ = try await SupabaseClientManager.shared.client
                                .from("materiales")
                                .insert([insertObj])
                                .execute()
                            navigateToSummary = true
                        } catch {
                            errorMsg = error.localizedDescription
                        }
                        isLoading = false
                    }
                }) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Guardar Materiales")
                    }
                }
                .disabled(isLoading || cantidades.isEmpty)
            }
        }
        .navigationTitle("Materiales")
        .navigationDestination(isPresented: $navigateToSummary) {
            SummaryView(dni: reportID, pasoActual: .constant(14), onEditarCampo: { _ in })
        }
    }
}

struct MaterialesInsert: Encodable {
    let reportID: String
    let materiales: [String: Int]
}

#Preview {
    NavigationStack {
        MaterialsView(reportID: "123")
    }
} 