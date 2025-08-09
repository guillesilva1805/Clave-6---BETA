import SwiftUI

struct SelectionView: View {
    let reportID: String
    @EnvironmentObject var vm: DisciplinaViewModel
    @State private var selectedSupervisor: Supervisor? = nil
    @State private var selectedFront: Frente? = nil
    @State private var selectedDisciplina: Disciplina? = nil
    @State private var selectedActividad: Actividad? = nil
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToLocation = false
    
    var body: some View {
        VStack {
            Form {
                Section("Selecciona un supervisor") {
                    Picker("Selecciona un supervisor", selection: $selectedSupervisor) {
                        Text("Selecciona un supervisor").tag(nil as Supervisor?)
                        ForEach(vm.supervisores) { sup in
                            Text(sup.nombreYApellido).tag(Optional(sup))
                        }
                    }
                }
                
                Section("Frente de Trabajo") {
                    Picker("Selecciona Frente", selection: $selectedFront) {
                        Text("Selecciona un frente").tag(nil as Frente?)
                        ForEach(vm.frentes) { fr in
                            Text(fr.frentes).tag(Optional(fr))
                        }
                    }
                }
                
                Section("Disciplina") {
                    Picker("Selecciona Disciplina", selection: $selectedDisciplina) {
                        Text("Selecciona una disciplina").tag(nil as Disciplina?)
                        ForEach(vm.disciplinas) { disc in
                            Text(disc.disciplina).tag(Optional(disc))
                        }
                    }
                    .onChange(of: selectedDisciplina) { _, nueva in
                        selectedActividad = nil
                        if let disc = nueva {
                            Task { await vm.fetchActividades(for: disc.id) }
                        }
                    }
                }
                
                Section("Actividad") {
                    Picker("Selecciona Actividad", selection: $selectedActividad) {
                        Text("Selecciona una actividad").tag(nil as Actividad?)
                        if let disc = selectedDisciplina {
                            ForEach(vm.actividadesPorDisciplina[disc.id] ?? []) { act in
                                Text(act.nombre).tag(Optional(act))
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
            }
            Section {
                Button(action: confirmarDatos) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                    } else {
                        Text("Confirmar Datos")
                    }
                }
                .disabled(isLoading || selectedSupervisor == nil || selectedFront == nil || selectedDisciplina == nil || selectedActividad == nil)
            }
            Button(action: {
                Task {
                    await vm.fetchFrentes()
                }
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Recargar frentes")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .padding(.top, 16)
        }
        .navigationTitle("Selección")
        .navigationDestination(isPresented: $navigateToLocation) {
            LocationView(reportID: reportID)
        }
        .onAppear {
            Task {
                await vm.fetchSupervisores()
                await vm.fetchFrentes()
                await vm.fetchDisciplinas()
            }
        }
    }
    
    private func confirmarDatos() {
        guard let sup = selectedSupervisor, let fr = selectedFront, let _ = selectedDisciplina, let _ = selectedActividad else { return }
        isLoading = true
        errorMsg = nil
        // Aquí deberías adaptar la llamada a tu API para incluir disciplina y actividad si es necesario
        APIService.shared.nuevoReporte(reportID: reportID, supervisor: sup.nombreYApellido, frente: fr.frentes) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.exito:
                    navigateToLocation = true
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
        SelectionView(reportID: "123")
            .environmentObject(DisciplinaViewModel())
    }
} 
