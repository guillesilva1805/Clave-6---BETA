import SwiftUI

struct Paso5View: View {
    @Binding var selectedDisciplina: Disciplina?
    @Binding var selectedActividad: Actividad?
    @Binding var errorAlGuardar: String?
    let disciplinas: [Disciplina]
    let actividadesPorDisciplina: [UUID: [Actividad]]
    let onRecargarDisciplinas: () -> Void
    let onRecargarActividades: (Disciplina) -> Void
    let onGuardar: (String) -> Void
    let onAvanzar: () -> Void
    let onRetroceder: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Cargar Disciplina")
                .font(.headline)
            Picker(selection: $selectedDisciplina, label: Text(selectedDisciplina?.disciplina ?? "Selecciona una disciplina").foregroundColor(selectedDisciplina == nil ? .gray : .blue)) {
                Text("Selecciona una disciplina").foregroundColor(.gray).tag(nil as Disciplina?)
                ForEach(disciplinas) { disciplina in
                    Text(disciplina.disciplina).tag(Optional(disciplina))
                }
            }
            .pickerStyle(.menu)
            .padding(.vertical)
            Button(action: onRecargarDisciplinas) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Recargar disciplinas")
                }
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
            .accessibilityLabel("Recargar disciplinas")
            Text("Disciplinas cargadas: \(disciplinas.count)")
            Text("Cargar Actividad")
                .font(.headline)
            Picker(selection: $selectedActividad, label: Text(selectedActividad?.nombre ?? "Selecciona una actividad").foregroundColor(selectedActividad == nil ? .gray : .blue)) {
                Text("Selecciona una actividad").foregroundColor(.gray).tag(nil as Actividad?)
                if let disc = selectedDisciplina {
                    ForEach(actividadesPorDisciplina[disc.id] ?? []) { actividad in
                        Text(actividad.nombre).tag(Optional(actividad))
                    }
                }
            }
            .pickerStyle(.menu)
            .padding(.vertical)
            Button(action: {
                if let disc = selectedDisciplina {
                    onRecargarActividades(disc)
                }
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Recargar actividades")
                }
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
            .accessibilityLabel("Recargar actividades")
            if let error = errorAlGuardar {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text(error)
                        .foregroundColor(.red)
                        .font(.body)
                }
                .padding(.top, 8)
            }
            Button(action: {
                if selectedDisciplina == nil || selectedActividad == nil {
                    errorAlGuardar = "Por favor, selecciona una disciplina y una actividad."
                    return
                }
                let valor = (selectedDisciplina?.disciplina ?? "") + " - " + (selectedActividad?.nombre ?? "")
                onGuardar(valor)
                errorAlGuardar = nil
                onAvanzar()
            }) {
                Text("Continuar")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            .disabled(selectedDisciplina == nil || selectedActividad == nil)

            Button(action: {
                onRetroceder()
            }) {
                Text("Retroceder")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.blue)
                    .cornerRadius(8)
                    .contentShape(Rectangle())
            }
        }
        .padding()
    }
}

#Preview {
    Paso5View(
        selectedDisciplina: .constant(nil),
        selectedActividad: .constant(nil),
        errorAlGuardar: .constant(nil),
        disciplinas: [Disciplina(id: UUID(), disciplina: "Eléctrica")],
        actividadesPorDisciplina: [:],
        onRecargarDisciplinas: {},
        onRecargarActividades: { _ in },
        onGuardar: { _ in },
        onAvanzar: { },
        onRetroceder: { }
    )
} 