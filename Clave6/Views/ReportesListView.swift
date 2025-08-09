import SwiftUI

struct ReportesListView: View {
    @EnvironmentObject var vm: DisciplinaViewModel

    var body: some View {
        NavigationView {
            List(vm.reportes) { reporte in
                NavigationLink(destination: ReporteDetailView(reporte: reporte)) {
                    ReporteRowView(
                        reporte: reporte,
                        frentes: vm.frentes,
                        supervisores: vm.supervisores,
                        disciplinas: vm.disciplinas,
                        actividadesPorDisciplina: vm.actividadesPorDisciplina
                    )
                }
            }
            .onAppear {
                Task {
                    await vm.fetchReportes()
                    print("Reportes cargados:", vm.reportes.count)
                }
            }
            .navigationTitle("Reportes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: CrearReporteView()) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        Task {
                            print("[DEBUG] Recargando supervisores y reportes manualmente...")
                            await vm.fetchSupervisores()
                            await vm.fetchReportes()
                            print("[DEBUG] Supervisores cargados:", vm.supervisores.count)
                            print("[DEBUG] Reportes cargados:", vm.reportes.count)
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
    }
}

struct ReporteRowView: View {
    let reporte: ReporteMDT
    let frentes: [Frente]
    let supervisores: [Supervisor]
    let disciplinas: [Disciplina]
    let actividadesPorDisciplina: [UUID: [Actividad]]

    var body: some View {
        VStack(alignment: .leading) {
            if let frente = frentes.first(where: { $0.id == reporte.frenteId }) {
                Text("Frente: \(frente.frentes)")
                    .font(.headline)
            } else {
                Text("Frente: –").font(.headline)
            }
            if let sup = supervisores.first(where: { $0.id == reporte.supervisorId }) {
                Text("Supervisor: \(sup.nombreYApellido)").font(.subheadline)
            } else {
                Text("Supervisor: –").font(.subheadline)
            }
            if let disciplina = disciplinas.first(where: { $0.id == reporte.disciplinaId }) {
                Text("Disciplina: \(disciplina.disciplina)").font(.subheadline)
            } else {
                Text("Disciplina: –").font(.subheadline)
            }
            if let actividades = actividadesPorDisciplina[reporte.disciplinaId],
               let actividad = actividades.first(where: { $0.id == reporte.actividadId }) {
                Text("Actividad: \(actividad.nombre)").font(.subheadline)
            } else {
                Text("Actividad: –").font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ReportesListView_Previews: PreviewProvider {
    static var previews: some View {
        ReportesListView()
        // .environmentObject(DisciplinaViewModel()) // Solo para desarrollo, comentar en producción
    }
} 