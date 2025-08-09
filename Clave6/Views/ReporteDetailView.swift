import SwiftUI

struct ReporteDetailView: View {
    @EnvironmentObject var vm: DisciplinaViewModel
    @State private var notasTexto: String
    let reporte: ReporteMDT

    init(reporte: ReporteMDT) {
        self.reporte = reporte
        _notasTexto = State(initialValue: reporte.notas ?? "")
    }

    var body: some View {
        Form {
            Section(header: Text("Frente")) {
                if let frente = vm.frentes.first(where: { $0.id == reporte.frenteId }) {
                    Text(frente.frentes)
                } else {
                    Text("–")
                }
            }
            Section(header: Text("Supervisor")) {
                if let sup = vm.supervisores.first(where: { $0.id == reporte.supervisorId }) {
                    Text(sup.nombreYApellido)
                } else {
                    Text("–")
                }
            }
            Section(header: Text("Disciplina")) {
                if let disciplina = vm.disciplinas.first(where: { $0.id == reporte.disciplinaId }) {
                    Text(disciplina.disciplina)
                } else {
                    Text("–")
                }
            }
            Section(header: Text("Actividad")) {
                if let actividades = vm.actividadesPorDisciplina[reporte.disciplinaId],
                   let actividad = actividades.first(where: { $0.id == reporte.actividadId }) {
                    Text(actividad.nombre)
                } else {
                    Text("–")
                }
            }
            Section(header: Text("Notas")) {
                TextEditor(text: $notasTexto)
                    .frame(height: 150)
            }
        }
        .navigationTitle("Detalle Reporte")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Guardar") {
                    Task {
                        do {
                            _ = try await SupabaseClientManager.shared.client
                                .from("reportes_mdt")
                                .update(["notas": notasTexto])
                                .eq("id", value: reporte.id.uuidString)
                                .execute()
                            await vm.fetchReportes()
                        } catch {
                            print("Error actualizando reporte:", error.localizedDescription)
                        }
                    }
                }
            }
        }
    }
}

struct ReporteDetailView_Previews: PreviewProvider {
    static var previews: some View {
        // Ejemplo genérico para vista previa
        let ejemplo = ReporteMDT(
            id: UUID(),
            frenteId: UUID(),
            supervisorId: UUID(),
            disciplinaId: UUID(),
            actividadId: UUID(),
            notas: "Notas de ejemplo",
            createdAt: nil,
            updatedAt: nil
        )
        ReporteDetailView(reporte: ejemplo)
            .environmentObject(DisciplinaViewModel())
    }
} 