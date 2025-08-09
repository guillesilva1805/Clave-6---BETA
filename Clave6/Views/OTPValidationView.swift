import SwiftUI

struct OTPValidationView: View {
    let dni: String
    var onRestart: (() -> Void)? = nil
    @State private var otp = ""
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var validated = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                Button(action: {
                    onRestart?()
                }) {
                    Text("Reiniciar")
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
            }
            .padding(.top)
            Text("Validar código OTP")
                .font(.title2)
                .bold()
            Text("Ingresa el código que recibiste para validar tu cuenta.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            TextField("Código OTP", text: $otp)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .onChange(of: otp) { _, newValue in
                    if newValue.count > 6 {
                        // ... existing code ...
                    }
                }
            if let error = errorMsg {
                Text(error)
                    .foregroundColor(.red)
            }
            Button(action: confirmarOTP) {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Confirmar código")
                        .frame(maxWidth: .infinity)
                }
            }
            .disabled(otp.isEmpty || isLoading)
            .frame(height: 44)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            Button("Test Print") {
                print("¡Botón de prueba presionado!")
            }
            Spacer()
        }
        .padding()
        .navigationTitle("Validar OTP")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $validated) {
            LoginView()
        }
    }

    private func confirmarOTP() {
        print("URL de validación OTP:", Config.Webhooks.validarOTP)
        print("DNI:", dni, "OTP:", otp)
        isLoading = true
        errorMsg = nil
        APIService.shared.validarOTP(dni: dni, otp: otp) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.éxito:
                    validated = true
                case .success(let resp):
                    errorMsg = resp.mensaje
                case .failure(let err):
                    errorMsg = err.localizedDescription
                }
            }
        }
    }
}

#Preview {
    OTPValidationView(dni: "70297350")
} 
