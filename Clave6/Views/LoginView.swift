import SwiftUI

struct LoginView: View {
    var onLogin: ((String, UserRole) -> Void)? = nil
    @State private var selectedRole: UserRole = .empleado
    @State private var dni: String = ""
    @State private var clave: String = ""
    @State private var isLoading: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMsg: String = ""
    @State private var navigateToMain: Bool = false
    @State private var navigateToAdmin: Bool = false
    @State private var showRegistrationEmpleado = false
    @State private var showRegistrationGerente = false
    @State private var nombre: String = ""
    @State private var showClave: Bool = false
    @State private var codigoInvitacion: String = ""
    @State private var showRecuperarContrasena: Bool = false
    @State private var checkSession: Bool = true
    @EnvironmentObject var vm: DisciplinaViewModel
    private var totalPasos: Int {
        15
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.white.ignoresSafeArea()
                VStack(spacing: 0) {
                    Spacer(minLength: 32)
                    // Logo Acciona
                    Image("acciona_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 100)
                        .padding(.top, 32)
                        .padding(.bottom, 24)
                    Text("Inicia sesión en tu cuenta")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.bottom, 24)
                    VStack(spacing: 20) {
                        Picker("Rol", selection: $selectedRole) {
                            ForEach(UserRole.allCases) { role in
                                Text(role.rawValue).tag(role)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)
                        VStack(spacing: 16) {
                            TextField("DNI", text: $dni)
                                .keyboardType(.numberPad)
                                .padding()
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.black, lineWidth: 1.5)
                                )
                                .foregroundColor(.black)
                            HStack {
                                Group {
                                    if showClave {
                                        TextField("Clave", text: $clave)
                                    } else {
                                        SecureField("Clave", text: $clave)
                                    }
                                }
                                .padding()
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.black, lineWidth: 1.5)
                                )
                                .foregroundColor(.black)
                                Button(action: { showClave.toggle() }) {
                                    Image(systemName: showClave ? "eye.slash" : "eye")
                                        .foregroundColor(.gray)
                                }
                                .padding(.trailing, 8)
                            }
                        }
                        .padding(.horizontal, 8)
                    }
                    .padding(.bottom, 24)
                    Button(action: iniciarSesion) {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Iniciar sesión")
                                .font(.system(size: 18, weight: .semibold))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                    if selectedRole == .empleado {
                        Button("Registrarse como empleado") {
                            showRegistrationEmpleado = true
                        }
                        .foregroundColor(.blue)
                        .padding(.top, 8)
                    }
                    Spacer()
                    if selectedRole == .empleado {
                        HStack {
                            Spacer()
                            Button(action: {
                                showRecuperarContrasena = true
                            }) {
                                Text("¿Olvidaste tu contraseña?")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.blue)
                            }
                            Spacer()
                        }
                        .font(.subheadline)
                        .padding(.bottom, 24)
                    }
                }
                .padding(.horizontal, 24)
            }
            .alert("Error", isPresented: $showAlert, actions: {
                Button("OK", role: .cancel) { }
            }, message: {
                Text(alertMsg)
            })
            .navigationDestination(isPresented: $navigateToMain) {
                MainView(dni: dni, nombre: nombre)
                    .environmentObject(vm)
            }
            .navigationDestination(isPresented: $navigateToAdmin) {
                AdminView()
            }
            .navigationDestination(isPresented: $showRegistrationEmpleado) {
                RegistrationEmpleadoView()
            }
            .navigationDestination(isPresented: $showRegistrationGerente) {
                RegistrationGerenteView()
            }
            .navigationDestination(isPresented: $showRecuperarContrasena) {
                RecuperarContrasenaView()
            }
        }
        .onAppear {
            if checkSession {
                if let savedDNI = UserDefaults.standard.string(forKey: "dniEmpleado") {
                    dni = savedDNI
                    navigateToMain = true
                }
                checkSession = false
            }
        }
    }

    var camposCompletos: Bool {
        if selectedRole == .empleado {
            return !dni.isEmpty && !clave.isEmpty
        } else {
            return !dni.isEmpty && !clave.isEmpty
        }
    }

    func iniciarSesion() {
        isLoading = true
        alertMsg = ""
        if selectedRole == .empleado {
            validarEmpleado(dni: dni, clave: clave) { success, error in
                isLoading = false
                if success {
                    UserDefaults.standard.set(dni, forKey: "dniEmpleado")
                    if let onLogin = onLogin {
                        onLogin(dni, selectedRole)
                    } else {
                        navigateToMain = true // Navegar a MainView
                    }
                } else {
                    alertMsg = error ?? "Error desconocido"
                    showAlert = true
                }
            }
        } else {
            validarGerente(dni: dni, clave: clave) { success, error in
                isLoading = false
                if success {
                    if let onLogin = onLogin {
                        onLogin(dni, selectedRole)
                    } else {
                        navigateToAdmin = true // Navegar a AdminView
                    }
                } else {
                    alertMsg = error ?? "Error desconocido"
                    showAlert = true
                }
            }
        }
    }

    // Simulación de validación (reemplaza por tu lógica real)
    func validarEmpleado(dni: String, clave: String, completion: @escaping (Bool, String?) -> Void) {
        APIService.shared.iniciar(dni: dni, clave: clave, correo: "") { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if response.exito {
                        self.nombre = response.nombre ?? ""
                        completion(true, nil)
                    } else {
                        completion(false, response.mensaje)
                    }
                case .failure(let error):
                    completion(false, error.localizedDescription)
                }
            }
        }
    }

    func validarGerente(dni: String, clave: String, completion: @escaping (Bool, String?) -> Void) {
        let url = "https://guillesilva04business.app.n8n.cloud/webhook/iniciarsesiongerente"
        let payload: [String: String] = ["dni": dni, "contraseña": clave]
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, "Error de red: \(error.localizedDescription)")
                    return
                }
                guard let data = data else {
                    completion(false, "Respuesta inválida del servidor.")
                    return
                }
                // Intenta decodificar como array
                if let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
                   let first = jsonArray.first,
                   let response = first["response"] as? [String: Any],
                   let body = response["body"] as? [String: Any],
                   let exito = body["éxito"] as? Bool, exito == true {
                    completion(true, nil)
                    return
                }
                // Intenta decodificar como diccionario plano (por compatibilidad)
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let exito = json["éxito"] as? Bool, exito == true {
                        completion(true, nil)
                        return
                    } else if let success = json["success"] as? Bool, success == false {
                        if let message = json["message"] as? String {
                            completion(false, message)
                        } else {
                            completion(false, "Error desconocido en la respuesta del servidor.")
                        }
                        return
                    }
                }
                completion(false, "Formato de respuesta inválido.")
            }
        }.resume()
    }

    func cerrarSesionEmpleado() {
        UserDefaults.standard.removeObject(forKey: "dniEmpleado")
        dni = ""
        clave = ""
        navigateToMain = false
    }
}

// Vista de administración de supervisores (placeholder)
// struct AdminView: View {
//     var body: some View {
//         Text("Vista de administración de supervisores")
//             .font(.title)
//             .padding()
//     }
// }

#Preview {
    LoginView()
        .environmentObject(DisciplinaViewModel())
} 

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .preferredColorScheme(.light)
            .environmentObject(DisciplinaViewModel())
    }
}

extension LoginView {
    var loginForm: some View {
        VStack(spacing: 24) {
            Image("AppLogo") // Add your app logo image here
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
            
            Text("Iniciar Sesión")
                .font(.system(size: 28, weight: .bold))
            
            VStack(spacing: 16) {
                TextField("DNI", text: $dni)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                
                Group {
                    if showClave {
                        TextField("Clave", text: $clave)
                    } else {
                        SecureField("Clave", text: $clave)
                    }
                }
                .textFieldStyle(PlainTextFieldStyle())
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            }
            
            Button(action: iniciarSesion) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Iniciar sesión")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.black)
            .foregroundColor(.white)
            .cornerRadius(8)
            
            HStack {
                Text("¿No tienes una cuenta?")
                    .foregroundColor(.gray)
                Button(action: {
                    if selectedRole == .empleado {
                        showRegistrationEmpleado = true
                    } else {
                        showRegistrationGerente = true
                    }
                }) {
                    Text("Regístrate")
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }
            .font(.subheadline)
        }
        .padding(.horizontal, 24)
    }
}



