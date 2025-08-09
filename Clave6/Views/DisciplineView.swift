import SwiftUI

struct DisciplineView: View {
    let reportID: String
    
    @State private var disciplinas: [String] = []
    @State private var selectedDisciplina: String?
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToActividad = false
    
    var body: some View {
        Form {
            if isLoading {
                Section {
                    ProgressView("Cargando disciplinas…")
                }
            } else {
                Section(header: Text("Disciplina")) {
                    Picker("Selecciona disciplina", selection: $selectedDisciplina) {
                        ForEach(disciplinas, id: \.self) { d in
                            Text(d)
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
                Button("Continuar") {
                    enviarDisciplina()
                }
                .disabled(isLoading || selectedDisciplina == nil)
            }
        }
        .navigationTitle("Disciplina")
        .navigationDestination(isPresented: $navigateToActividad) {
            ActivitiesView(reportID: reportID, disciplina: selectedDisciplina!)
        }
        .onAppear(perform: cargarDisciplinas)
    }
    
    private func cargarDisciplinas() {
        isLoading = true
        errorMsg = nil
        APIService.shared.obtenerDisciplinas(reportID: reportID) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.éxito:
                    disciplinas = resp.disciplinas
                case .success(let resp):
                    errorMsg = resp.mensaje
                case .failure(let err):
                    errorMsg = err.localizedDescription
                }
            }
        }
    }
    
    private func enviarDisciplina() {
        guard let disciplina = selectedDisciplina else { return }
        isLoading = true
        errorMsg = nil
        APIService.shared.enviarActividad(reportID: reportID, actividad: disciplina) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.éxito:
                    navigateToActividad = true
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
        DisciplineView(reportID: "123")
    }
} 