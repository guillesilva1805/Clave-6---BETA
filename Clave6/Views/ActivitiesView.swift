import SwiftUI

struct ActivitiesView: View {
    let reportID: String
    let disciplina: String
    var onGuardar: ((String, String) -> Void)? = nil
    var onAvanzar: (() -> Void)? = nil
    var onRetroceder: (() -> Void)? = nil

    @State private var selectedDisciplina: DisciplinaActividad? = nil
    @State private var selectedActividad: String? = nil

    var body: some View {
        VStack(spacing: 24) {
            Text("Selecciona una disciplina")
                .font(.headline)
            Picker("Disciplina", selection: $selectedDisciplina) {
                Text("Selecciona una disciplina").tag(DisciplinaActividad?.none)
                ForEach(DisciplinasYActividades.todas) { disciplina in
                    Text(disciplina.nombre).tag(Optional(disciplina))
                }
            }
            .pickerStyle(.menu)
            .padding(.vertical)

            if let disciplina = selectedDisciplina {
                Text("Selecciona una actividad")
                    .font(.headline)
                Picker("Actividad", selection: $selectedActividad) {
                    Text("Selecciona una actividad").tag(String?.none)
                    ForEach(disciplina.actividades, id: \ .self) { actividad in
                        Text(actividad).tag(Optional(actividad))
                    }
                }
                .pickerStyle(.menu)
                .padding(.vertical)
            }

            HStack(spacing: 16) {
                Button(action: {
                    onRetroceder?()
                }) {
                    Text("Retroceder")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.blue)
                        .cornerRadius(8)
                }
                .contentShape(Rectangle())

                Button(action: {
                    guard let disciplina = selectedDisciplina, let actividad = selectedActividad else { return }
                    onGuardar?(disciplina.nombre, actividad)
                    onAvanzar?()
                }) {
                    Text("Continuar")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background((selectedDisciplina != nil && selectedActividad != nil) ? Color.blue : Color.gray.opacity(0.2))
                        .foregroundColor((selectedDisciplina != nil && selectedActividad != nil) ? .white : .gray)
                        .cornerRadius(8)
                }
                .disabled(selectedDisciplina == nil || selectedActividad == nil)
            }
        }
        .padding()
        .navigationTitle("Disciplina y Actividad")
        .onChange(of: selectedDisciplina) { _, nueva in
            selectedActividad = nil
        }
    }
}

struct ActividadesDeDisciplinaView: View {
    let disciplina: DisciplinaActividad
    let onSeleccion: (String) -> Void

    var body: some View {
        NavigationStack {
            List(disciplina.actividades, id: \.self) { actividad in
                Button(actividad) {
                    onSeleccion(actividad)
                }
            }
            .navigationTitle("Actividades: \(disciplina.nombre)")
        }
    }
}

struct MeasurementView: View {
    let reportID: String
    let actividad: String
    
    var body: some View {
        Text("Measurement View")
            .navigationTitle("Metrado")
    }
}

// Preview wrapper para evitar crash por nil
struct ActivitiesViewPreviewWrapper: View {
    @State private var actividades = ["Actividad 1", "Actividad 2"]
    @State private var selectedActividad: String? = "Actividad 1"
    
    var body: some View {
        NavigationStack {
            ActivitiesView(reportID: "123", disciplina: "Topografía")
                .onAppear {
                    // No hace nada, solo para el preview
                }
        }
    }
}

#Preview {
    ActivitiesViewPreviewWrapper()
} 
