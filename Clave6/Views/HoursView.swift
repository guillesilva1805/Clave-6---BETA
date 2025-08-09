import SwiftUI

struct HoursView: View {
    let reportID: String
    
    @State private var horaInicio = Date()
    @State private var horaFin = Date()
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToMedia = false
    
    var body: some View {
        Form {
            Section(header: Text("Horas de trabajo")) {
                DatePicker("Hora Inicio", selection: $horaInicio, displayedComponents: .hourAndMinute)
                DatePicker("Hora Fin", selection: $horaFin, displayedComponents: .hourAndMinute)
            }
            
            if let err = errorMsg {
                Section {
                    Text(err)
                        .foregroundColor(.red)
                }
            }
            
            Section {
                Button(action: enviarHoras) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Guardar Horas")
                    }
                }
                .disabled(isLoading)
            }
        }
        .navigationTitle("Horas")
        .navigationDestination(isPresented: $navigateToMedia) {
            MediaURLsView(reportID: reportID)
        }
    }
    
    private func enviarHoras() {
        isLoading = true
        errorMsg = nil
        
        let inicio = Calendar.current.dateComponents([.hour, .minute], from: horaInicio)
        let fin = Calendar.current.dateComponents([.hour, .minute], from: horaFin)
        
        APIService.shared.enviarHoras(
            reportID: reportID,
            horas: Double(fin.hour! * 60 + fin.minute! - (inicio.hour! * 60 + inicio.minute!)) / 60.0
        ) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.éxito:
                    navigateToMedia = true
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
        HoursView(reportID: "123")
    }
} 