import Foundation

struct ReporteMDT: Identifiable, Codable {
    let id: UUID
    let frenteId: UUID
    let supervisorId: UUID
    let disciplinaId: UUID
    let actividadId: UUID
    var notas: String?
    var createdAt: String?
    var updatedAt: String?
} 