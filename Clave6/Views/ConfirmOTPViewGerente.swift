import SwiftUI

struct ConfirmOTPViewGerente: View {
    let dni: String
    @State private var otp = ""
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var confirmed = false
    @State private var showAdmin = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Confirma tu cuenta")
                .font(.headline)
            Text("Se ha enviado un código OTP a tu correo. Ingrésalo para confirmar tu registro.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
            TextField("Código OTP", text: $otp)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
            if let error = errorMsg {
                Text(error)
                    .foregroundColor(.red)
            }
            Button(action: confirmar) {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Confirmar")
                        .frame(maxWidth: .infinity)
                }
            }
            .disabled(otp.isEmpty || isLoading)
            .frame(height: 44)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            .padding(.top)
            Spacer()
        }
        .padding()
        .navigationTitle("Confirmar OTP")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showAdmin) {
            AdminView()
        }
    }
    
    private func confirmar() {
        isLoading = true
        errorMsg = nil
        // Endpoint exclusivo para gerentes. Puedes personalizar la lógica de validación aquí en el futuro.
        let url = "https://guillesilva04.app.n8n.cloud/webhook/recursos-humanos/validargerete"
        let payload: [String: String] = ["dni": dni, "otp": otp]
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)
        URLSession.shared.dataTask(with: request) { data, response, _ in
            DispatchQueue.main.async {
                isLoading = false
                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    errorMsg = "Respuesta inválida del servidor."
                    return
                }
                if let exito = json["éxito"] as? Bool, exito == true {
                    showAdmin = true
                } else if let mensaje = json["mensaje"] as? String {
                    errorMsg = mensaje
                } else {
                    errorMsg = "Código OTP inválido."
                }
            }
        }.resume()
    }
}

#Preview {
    ConfirmOTPViewGerente(dni: "12345678")
} 