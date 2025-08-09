import SwiftUI

struct LocationView: View {
    let reportID: String
    
    @State private var latitud = ""
    @State private var longitud = ""
    @State private var direccion = ""
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToDiscipline = false
    
    var body: some View {
        Form {
            Section(header: Text("Coordenadas")) {
                TextField("Latitud", text: $latitud)
                    .keyboardType(.decimalPad)
                TextField("Longitud", text: $longitud)
                    .keyboardType(.decimalPad)
            }
            
            Section(header: Text("Dirección")) {
                TextField("Dirección completa", text: $direccion)
            }
            
            if let err = errorMsg {
                Section {
                    Text(err)
                        .foregroundColor(.red)
                }
            }
            
            Section {
                Button(action: enviarUbicacion) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                    } else {
                        Text("Confirmar Ubicación")
                    }
                }
                .disabled(isLoading || latitud.isEmpty || longitud.isEmpty || direccion.isEmpty)
            }
        }
        .navigationTitle("Ubicación")
        .navigationDestination(isPresented: $navigateToDiscipline) {
            DisciplineView(reportID: reportID)
        }
    }
    
    private func enviarUbicacion() {
        guard let lat = Double(latitud),
              let lon = Double(longitud) else {
            errorMsg = "Latitud o longitud inválida"
            return
        }
        isLoading = true
        errorMsg = nil
        
        APIService.shared.enviarUbicacion(reportID: reportID,
                                        latitud: lat,
                                        longitud: lon,
                                        direccion: direccion) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.éxito:
                    navigateToDiscipline = true
                case .success(let resp):
                    errorMsg = resp.mensaje
                case .failure(let err):
                    errorMsg = err.localizedDescription
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        LocationView(reportID: "123")
    }
} 