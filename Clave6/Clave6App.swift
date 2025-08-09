import SwiftUI
import Supabase
// UserRole ahora está definido globalmente en Models/UserRole.swift

@main
struct Clave6App: App {
    @StateObject private var vm = DisciplinaViewModel()
    
    @State private var sessionRole: UserRole? = nil
    @State private var dni: String = ""
    @State private var nombre: String = ""

    init() {
        if let savedDNI = UserDefaults.standard.string(forKey: "dniEmpleado") {
            _sessionRole = State(initialValue: .empleado)
            _dni = State(initialValue: savedDNI)
        } else if let savedGerenteDNI = UserDefaults.standard.string(forKey: "dniGerente") {
            _sessionRole = State(initialValue: .gerente)
            _dni = State(initialValue: savedGerenteDNI)
        } else {
            _sessionRole = State(initialValue: nil)
        }
    }
    
    var body: some Scene {
        WindowGroup {
            if let sessionRole = sessionRole {
                switch sessionRole {
                case .empleado:
                    MainView(
                        dni: dni,
                        nombre: nombre
                    )
                        .environmentObject(vm)
                case .gerente:
                    AdminView()
                        .environmentObject(vm)
                }
            } else {
                LoginView(onLogin: { dni, role in
                    self.dni = dni
                    self.sessionRole = role
                    if role == .empleado {
                        UserDefaults.standard.set(dni, forKey: "dniEmpleado")
                    } else if role == .gerente {
                        UserDefaults.standard.set(dni, forKey: "dniGerente")
                    }
                })
                    .environmentObject(vm)
            }
        }
    }
    
    func logout() {
        sessionRole = nil
        UserDefaults.standard.removeObject(forKey: "dniEmpleado")
        UserDefaults.standard.removeObject(forKey: "dniGerente")
        dni = ""
        nombre = ""
    }
} 