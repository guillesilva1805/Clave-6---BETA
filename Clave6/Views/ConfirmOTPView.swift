import SwiftUI

struct ConfirmOTPView: View {
    let pendingId: String
    @State private var otp = ""
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var confirmed = false
    @State private var showLogin = false
    
    var body: some View {
        VStack(spacing: 20) {
            if confirmed {
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .frame(width: 64, height: 64)
                    .foregroundColor(.green)
                Text("¡Tu cuenta ha sido creada!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                Text("Ahora puedes iniciar sesión.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                Button(action: { showLogin = true }) {
                    Text("Ir a Iniciar Sesión")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            } else {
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
        }
        .padding()
        .navigationTitle("Confirmar OTP")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showLogin) {
            LoginView()
        }
    }
    
    private func confirmar() {
        isLoading = true
        errorMsg = nil
        APIService.shared.verifyEmployeeOTP(pendingId: pendingId, code: otp) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success:
                    confirmed = true
                case .failure(let err):
                    errorMsg = err.localizedDescription
                }
            }
        }
    }
}

#Preview {
    ConfirmOTPView(pendingId: "12345678")
} 
