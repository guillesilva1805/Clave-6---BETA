import SwiftUI

struct Paso7View: View {
    @Binding var horaInicio: Date
    @Binding var horaFin: Date
    @Binding var errorAlGuardar: String?
    let onGuardar: (String) -> Void
    let onAvanzar: () -> Void
    let onRetroceder: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Hora de Inicio")
                .font(.headline)
            DatePicker("Selecciona la hora de inicio", selection: $horaInicio, displayedComponents: .hourAndMinute)
                .datePickerStyle(.compact)
                .labelsHidden()

            Text("Hora de Fin")
                .font(.headline)
            DatePicker("Selecciona la hora de fin", selection: $horaFin, displayedComponents: .hourAndMinute)
                .datePickerStyle(.compact)
                .labelsHidden()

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
                if horaFin <= horaInicio {
                    errorAlGuardar = "La hora de fin debe ser mayor a la de inicio."
                    return
                }
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm" // 24 horas
                let horaInicioStr = formatter.string(from: horaInicio)
                let horaFinStr = formatter.string(from: horaFin)
                let valor = "Inicio: \(horaInicioStr) - Fin: \(horaFinStr)"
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
            .disabled(horaFin <= horaInicio)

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
    Paso7View(
        horaInicio: .constant(Date()),
        horaFin: .constant(Date().addingTimeInterval(3600)),
        errorAlGuardar: .constant(nil),
        onGuardar: { _ in },
        onAvanzar: { },
        onRetroceder: { }
    )
} 