import Foundation

enum UserRole: String, CaseIterable, Identifiable {
    case empleado = "Empleado"
    case gerente = "Gerente"
    var id: String { self.rawValue }
} 