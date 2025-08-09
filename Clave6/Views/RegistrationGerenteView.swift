import SwiftUI

struct RegistrationGerenteView: View {
    @State private var dni = ""
    @State private var nombre = ""
    @State private var apellido = ""
    @State private var clave = ""
    @State private var confirmarClave = ""
    @State private var correo = ""
    @State private var codigoInvitacion = ""
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToOTP = false
    @State private var registeredDNI = ""
    @State private var showClave = false
    @State private var showConfirmarClave = false
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Datos Personales")) {
                    TextField("DNI", text: $dni)
                        .keyboardType(.numberPad)
                    TextField("Nombre", text: $nombre)
                    TextField("Apellido", text: $apellido)
                    TextField("Código de invitación", text: $codigoInvitacion)
                        .textFieldStyle(.roundedBorder)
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
            .navigationDestination(isPresented: $navigateToOTP) {
                ConfirmOTPView(pendingId: registeredDNI)
            }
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
        if codigoInvitacion != "GERENTE2024" {
            errorMsg = "Código de invitación incorrecto."
            return
        }
        isLoading = true
        errorMsg = nil
        APIService.shared.registerUserCustomURL(
            dni: dni,
            nombre: nombre,
            apellido: apellido,
            cargo: "Gerente",
            clave: clave,
            correo: correo,
            url: "https://guillesilva04.app.n8n.cloud/webhook/recursos-humanos/registroprimeravezgerente"
        ) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp):
                    registeredDNI = dni
                    errorMsg = resp.mensaje.isEmpty ? "Registro exitoso." : resp.mensaje
                    navigateToOTP = true
                case .failure(let err):
                    errorMsg = err.localizedDescription
                }
            }
        }
    }
}

#Preview {
    RegistrationGerenteView()
} 
