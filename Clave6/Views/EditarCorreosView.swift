import SwiftUI

struct EditarCorreosView: View {
    @Binding var isPresented: Bool
    @StateObject var vm = CorreosViewModel()
    @State private var nuevoCorreo = ""
    @State private var editCorreo: CorreoNotificacion?
    @State private var editEmail = ""
    @State private var showDeleteAlert = false
    @State private var correoAEliminar: CorreoNotificacion?

    var body: some View {
        VStack {
            HStack {
                Button(action: { isPresented = false }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Panel de Gerente")
                    }
                }
                .padding(.leading)
                Spacer()
            }
            .padding(.top, 8)
            Text("Editar Correos")
                .font(.largeTitle)
                .bold()
                .padding(.bottom, 16)
            if let error = vm.errorMsg {
                Text(error).foregroundColor(.red)
            }
            List {
                if vm.correos.isEmpty {
                    Text("No hay correos registrados.")
                        .foregroundColor(.gray)
                }
                ForEach(vm.correos) { correo in
                    HStack {
                        Text(correo.email)
                        Spacer()
                        Button("Editar") {
                            editCorreo = correo
                            editEmail = correo.email
                        }
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        let correo = vm.correos[index]
                        Task { await vm.deleteCorreo(id: correo.id) }
                    }
                }
            }
            HStack {
                TextField("Nuevo correo", text: $nuevoCorreo)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button("Agregar") {
                    Task {
                        await vm.addCorreo(email: nuevoCorreo)
                        nuevoCorreo = ""
                    }
                }
                .disabled(nuevoCorreo.isEmpty)
            }
            .padding()
            Spacer()
        }
        .onAppear {
            Task { await vm.fetchCorreos() }
        }
        .sheet(item: $editCorreo) { correo in
            VStack(spacing: 16) {
                Text("Editar correo")
                TextField("Correo", text: $editEmail)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button("Guardar") {
                    Task {
                        await vm.updateCorreo(correo: CorreoNotificacion(id: correo.id, email: editEmail))
                        editCorreo = nil
                    }
                }
                .disabled(editEmail.isEmpty)
                Button("Eliminar") {
                    correoAEliminar = correo
                    showDeleteAlert = true
                }
                .foregroundColor(.red)
                Button("Cancelar") { editCorreo = nil }
            }
            .padding()
            .alert(isPresented: $showDeleteAlert) {
                Alert(
                    title: Text("¿Estás seguro?"),
                    message: Text("¿Deseas eliminar este correo?"),
                    primaryButton: .destructive(Text("Sí")) {
                        if let correo = correoAEliminar {
                            Task { await vm.deleteCorreo(id: correo.id) }
                            editCorreo = nil
                        }
                        correoAEliminar = nil
                    },
                    secondaryButton: .cancel(Text("No")) {
                        correoAEliminar = nil
                    }
                )
            }
        }
    }
}

#Preview {
    EditarCorreosView(isPresented: .constant(true))
} 