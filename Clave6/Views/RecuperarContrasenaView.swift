import SwiftUI

struct RecuperarContrasenaView: View {
    @State private var correo: String = ""
    @State private var codigo: String = ""
    @State private var nuevaClave: String = ""
    @State private var nuevaClaveRepetida: String = ""
    @State private var showNuevaClave: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMsg: String? = nil
    @State private var enviado: Bool = false
    @Environment(\.dismiss) private var dismiss
    @State private var showSuccessAlert: Bool = false
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Recuperar contraseña")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top, 32)
            Text("Ingresa tu correo electrónico para recibir un código de verificación.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            TextField("Correo electrónico", text: $correo)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
            Button(action: enviarCodigo) {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Enviar")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
            }
            .disabled(correo.isEmpty || isLoading)
            .frame(height: 44)
            .background((correo.isEmpty || isLoading) ? Color.gray : Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            if enviado {
                VStack(spacing: 16) {
                    Text("Escribe tu nueva contraseña y el código de verificación que recibiste al correo")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .padding(.top, 16)
                    VStack(spacing: 12) {
                        HStack {
                            if showNuevaClave {
                                TextField("Escribe tu nueva contraseña", text: $nuevaClave)
                            } else {
                                SecureField("Escribe tu nueva contraseña", text: $nuevaClave)
                            }
                            Button(action: { showNuevaClave.toggle() }) {
                                Image(systemName: showNuevaClave ? "eye.slash" : "eye")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        HStack {
                            if showNuevaClave {
                                TextField("Repite tu nueva contraseña", text: $nuevaClaveRepetida)
                            } else {
                                SecureField("Repite tu nueva contraseña", text: $nuevaClaveRepetida)
                            }
                            Button(action: { showNuevaClave.toggle() }) {
                                Image(systemName: showNuevaClave ? "eye.slash" : "eye")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        TextField("Código de verificación", text: $codigo)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    Button(action: enviarCodigoVerificacion) {
                        Text("Enviar código")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                    }
                    .frame(height: 44)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .disabled(nuevaClave.isEmpty || nuevaClaveRepetida.isEmpty || nuevaClave != nuevaClaveRepetida || codigo.isEmpty)
                }
            }
            if let error = errorMsg {
                Text(error)
                    .foregroundColor(.red)
            }
            Spacer()
        }
        .padding()
        .navigationTitle("Recuperar contraseña")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Éxito", isPresented: $showSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("La contraseña fue restablecida correctamente.")
        }
    }
    
    private func enviarCodigo() {
        isLoading = true
        errorMsg = nil
        let correoEncoded = correo.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? correo
        let urlString = "https://guillesilva04business.app.n8n.cloud/webhook/cambiarcontra?correo=\(correoEncoded)"
        guard let url = URL(string: urlString) else {
            errorMsg = "URL inválida."
            isLoading = false
            return
        }
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    errorMsg = "Error de red: \(error.localizedDescription)"
                    return
                }
                guard let data = data else {
                    errorMsg = "Respuesta vacía del servidor."
                    return
                }
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let all = json["all"] as? String, all == "succes" {
                    enviado = true
                } else {
                    errorMsg = "No se pudo enviar el código. Intenta nuevamente."
                }
            }
        }.resume()
    }
    
    private func enviarCodigoVerificacion() {
        isLoading = true
        errorMsg = nil
        let claveEncoded = nuevaClave.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? nuevaClave
        let codigoEncoded = codigo.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? codigo
        let urlString = "https://guillesilva04business.app.n8n.cloud/webhook/otp2?nueva_contrasena=\(claveEncoded)&codigo=\(codigoEncoded)"
        guard let url = URL(string: urlString) else {
            errorMsg = "URL inválida."
            isLoading = false
            return
        }
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    errorMsg = "Error de red: \(error.localizedDescription)"
                    return
                }
                guard let data = data else {
                    errorMsg = "Respuesta vacía del servidor."
                    return
                }
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let all = json["all"] as? String, all == "succes" {
                    showSuccessAlert = true
                } else {
                    errorMsg = "Código o contraseña incorrectos."
                }
            }
        }.resume()
    }
}

#Preview {
    RecuperarContrasenaView()
} 