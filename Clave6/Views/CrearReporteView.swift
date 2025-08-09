import SwiftUI

struct CrearReporteView: View {
    @EnvironmentObject var vm: DisciplinaViewModel
    @Environment(\.presentationMode) private var presentationMode

    // Selecciones del usuario
    @State private var seleccionadoFrente: Frente?
    @State private var seleccionadoSupervisor: Supervisor?
    @State private var seleccionadoDisciplina: Disciplina?
    @State private var seleccionadoActividad: Actividad?
    @State private var notasTexto: String = ""

    var body: some View {
        VStack {
            Form {
                Section(header: Text("Frente")) {
                    Picker("Seleccione un frente", selection: $seleccionadoFrente) {
                        Text("–").tag(nil as Frente?)
                        ForEach(vm.frentes) { frente in
                            Text(frente.frentes).tag(frente as Frente?)
                        }
                    }
                }

                Section(header: Text("Supervisor")) {
                    Picker("Seleccione un supervisor", selection: $seleccionadoSupervisor) {
                        Text("–").tag(nil as Supervisor?)
                        ForEach(vm.supervisores) { sup in
                            Text(sup.nombreYApellido).tag(sup as Supervisor?)
                        }
                    }
                }

                Section(header: Text("Disciplina")) {
                    Picker("Seleccione una disciplina", selection: $seleccionadoDisciplina) {
                        Text("–").tag(nil as Disciplina?)
                        ForEach(vm.disciplinas) { disc in
                            Text(disc.disciplina).tag(disc as Disciplina?)
                        }
                    }
                    .onChange(of: seleccionadoDisciplina) { _, nueva in
                        if let disc = nueva {
                            Task { await vm.fetchActividades(for: disc.id) }
                            seleccionadoActividad = nil
                        }
                    }
                }

                Section(header: Text("Actividad")) {
                    Picker("Seleccione una actividad", selection: $seleccionadoActividad) {
                        Text("–").tag(nil as Actividad?)
                        if let disc = seleccionadoDisciplina {
                            ForEach(vm.actividadesPorDisciplina[disc.id] ?? []) { act in
                                Text(act.nombre).tag(act as Actividad?)
                            }
                        }
                    }
                }

                Section(header: Text("Notas")) {
                    TextEditor(text: $notasTexto)
                        .frame(height: 120)
                }
            }
            Button("Simular modo offline y guardar pendiente") {
                if let frente = seleccionadoFrente,
                   let sup = seleccionadoSupervisor,
                   let disc = seleccionadoDisciplina,
                   let act = seleccionadoActividad {
                    let reporteMDT = ReporteMDT(
                        id: UUID(),
                        frenteId: frente.id,
                        supervisorId: sup.id,
                        disciplinaId: disc.id,
                        actividadId: act.id,
                        notas: notasTexto,
                        createdAt: nil,
                        updatedAt: nil
                    )
                    Task {
                        print("Simulando modo offline…")
                        vm.saveReportePendiente(reporteMDT)
                    }
                }
            }
            .padding()
            Button("Sincronizar pendientes") {
                Task {
                    await vm.syncPendientes()
                }
            }
            .padding()
        }
        .navigationTitle("Nuevo Reporte")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Guardar") {
                    if let frente = seleccionadoFrente,
                       let sup = seleccionadoSupervisor,
                       let disc = seleccionadoDisciplina,
                       let act = seleccionadoActividad {
                        Task {
                            do {
                                let response = try await SupabaseClientManager.shared.client
                                    .from("reportes_mdt")
                                    .insert(NuevoReporte(
                                        frente_id: frente.id.uuidString,
                                        supervisor_id: sup.id.uuidString,
                                        disciplinaId: disc.id.uuidString,
                                        actividad_id: act.id.uuidString,
                                        notas: notasTexto
                                    ))
                                    .execute()
                                print("Insert exitoso:", response)
                                await vm.fetchReportes()
                                presentationMode.wrappedValue.dismiss()
                            } catch {
                                print("Error creando reporte:", error.localizedDescription)
                            }
                        }
                    }
                }
                .disabled(seleccionadoFrente == nil
                          || seleccionadoSupervisor == nil
                          || seleccionadoDisciplina == nil
                          || seleccionadoActividad == nil)
            }
        }
    }
}

struct CrearReporteView_Previews: PreviewProvider {
    static var previews: some View {
        CrearReporteView()
            .environmentObject(DisciplinaViewModel())
    }
}

struct NuevoReporte: Encodable {
    let frente_id: String
    let supervisor_id: String
    let disciplinaId: String
    let actividad_id: String
    let notas: String
} 
