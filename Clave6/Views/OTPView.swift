import SwiftUI

struct OTPView: View {
    let reportID: String
    let supervisores: [String]
    let frentes: [String]
    
    @State private var otp = ""
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToSelection = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Ingresa el código de 6 dígitos")
                .font(.headline)
            
            TextField("OTP", text: $otp)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.numberPad)
                .onChange(of: otp) { _, newValue in
                    if newValue.count > 6 {
                        otp = String(newValue.prefix(6))
                    }
                }
            
            if let error = errorMsg {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button(action: verificarOTP) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Verificar")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 44)
            .background(Color.blue)
            .cornerRadius(8)
            .disabled(isLoading || otp.count != 6)
        }
        .padding()
        .navigationTitle("Verificación OTP")
        .navigationDestination(isPresented: $navigateToSelection) {
            SelectionView(reportID: reportID)
        }
    }
    
    private func verificarOTP() {
        isLoading = true
        errorMsg = nil
        
        APIService.shared.confirmarOTP(dni: reportID, otp: otp) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.exito:
                    navigateToSelection = true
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
    NavigationStack {
        OTPView(reportID: "123", supervisores: ["Supervisor 1"], frentes: ["Frente 1"])
    }
} 