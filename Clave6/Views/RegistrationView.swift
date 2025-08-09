import SwiftUI

struct RegistrationEmpleadoView: View {
    @State private var dni = ""
    @State private var nombre = ""
    @State private var apellido = ""
    @State private var cargo = ""
    @State private var clave = ""
    @State private var confirmarClave = ""
    @State private var correo = ""
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var showClave = false
    @State private var showConfirmarClave = false
    @State private var pendingId: String? = nil
    @State private var codigoInvitacion = ""
    var body: some View {
        Form {
            Section(header: Text("Datos Personales")) {
                TextField("DNI", text: $dni)
                    .keyboardType(.numberPad)
                TextField("Nombre", text: $nombre)
                TextField("Apellido", text: $apellido)
                TextField("Código de invitación", text: $codigoInvitacion)
            }
            Section(header: Text("Credenciales")) {
                HStack {
                    if showClave {
                        TextField("Contraseña", text: $clave)
                    } else {
                        SecureField("Contraseña", text: $clave)
                    }
                    Button(action: { showClave.toggle() }) {
                        Image(systemName: showClave ? "eye.slash" : "eye")
                    }
                }
                HStack {
                    if showConfirmarClave {
                        TextField("Confirmar Contraseña", text: $confirmarClave)
                    } else {
                        SecureField("Confirmar Contraseña", text: $confirmarClave)
                    }
                    Button(action: { showConfirmarClave.toggle() }) {
                        Image(systemName: showConfirmarClave ? "eye.slash" : "eye")
                    }
                }
                TextField("Correo", text: $correo)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
            }
            if let error = errorMsg, !error.isEmpty {
                Section {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.body)
                        .multilineTextAlignment(.center)
                }
            }
            Section {
                Button(action: registrar) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Crear Cuenta")
                    }
                }
                .disabled(!isFormValid || isLoading)
            }
        }
        .navigationTitle("Registro")
        .navigationDestination(isPresented: Binding<Bool>(
            get: { pendingId != nil },
            set: { if !$0 { pendingId = nil } }
        )) {
            ConfirmOTPView(pendingId: pendingId ?? "")
        }
        .onChange(of: pendingId) { _, newValue in
            print("pendingId cambió a:", newValue ?? "nil")
        }
    }
    private var isFormValid: Bool {
        !dni.isEmpty && !nombre.isEmpty && !apellido.isEmpty && !clave.isEmpty && !confirmarClave.isEmpty && !correo.isEmpty && clave == confirmarClave && !codigoInvitacion.isEmpty
    }
    private func registrar() {
        guard clave == confirmarClave else {
            errorMsg = "Las contraseñas no coinciden."
            return
        }
        guard !codigoInvitacion.isEmpty else {
            errorMsg = "El código de invitación es obligatorio."
            return
        }
        isLoading = true
        errorMsg = nil
        APIService.shared.registerEmployeeNew(email: correo, dni: dni, nombre: nombre, apellido: apellido, password: clave, codigoInvitacion: codigoInvitacion) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let pid):
                    print("PENDING ID SET:", pid)
                    pendingId = pid
                case .failure(let err):
                    print("ERROR REGISTRO:", err.localizedDescription)
                    errorMsg = err.localizedDescription
                }
            }
        }
    }
}

#Preview {
    RegistrationEmpleadoView()
} 