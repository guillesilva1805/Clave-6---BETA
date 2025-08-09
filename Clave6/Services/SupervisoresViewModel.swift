import Foundation
import SwiftUI

struct SupervisorRemoto: Identifiable, Codable, Equatable {
    var id: UUID
    var nombreYApellido: String
    var createdAt: String?
    var updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case nombreYApellido = "nombre_y_apellido"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    init(id: UUID, nombreYApellido: String, createdAt: String? = nil, updatedAt: String? = nil) {
        self.id = id
        self.nombreYApellido = nombreYApellido
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let idString = try container.decode(String.self, forKey: .id)
        guard let uuid = UUID(uuidString: idString) else {
            throw DecodingError.dataCorruptedError(forKey: .id, in: container, debugDescription: "ID no es un UUID válido")
        }
        self.id = uuid
        self.nombreYApellido = try container.decode(String.self, forKey: .nombreYApellido)
        self.createdAt = try? container.decode(String.self, forKey: .createdAt)
        self.updatedAt = try? container.decode(String.self, forKey: .updatedAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(nombreYApellido, forKey: .nombreYApellido)
        try container.encodeIfPresent(createdAt, forKey: .createdAt)
        try container.encodeIfPresent(updatedAt, forKey: .updatedAt)
    }
}

@MainActor
class SupervisoresViewModel: ObservableObject {
    @Published var supervisores: [SupervisorRemoto] = []
    @Published var isLoading = false
    @Published var errorMsg: String?

    let supabaseURL = "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/supervisores"
    let supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74"

    func makeConfiguredSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.httpAdditionalHeaders = [
            "Connection": "close"
        ]
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.urlCache = nil
        config.httpCookieAcceptPolicy = .never
        config.httpShouldSetCookies = false
        return URLSession(configuration: config)
    }

    func fetchSupervisores() async {
        isLoading = true
        defer { isLoading = false }
        guard let url = URL(string: supabaseURL + "?select=*") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        do {
            let (data, _) = try await makeConfiguredSession().data(for: request)
            let lista = try JSONDecoder().decode([SupervisorRemoto].self, from: data)
            self.supervisores = lista
            self.errorMsg = nil
        } catch {
            print("[DEBUG] Error al cargar supervisores: \(error)")
            self.errorMsg = "Error al cargar supervisores: \(error.localizedDescription)"
        }
    }

    func addSupervisor(nombre: String) async {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nombreLimpio.isEmpty else {
            self.errorMsg = "El nombre del supervisor no puede estar vacío."
            return
        }
        guard let url = URL(string: supabaseURL) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let nuevo = SupervisorRemoto(id: UUID(), nombreYApellido: nombreLimpio)
        do {
            let jsonData = try JSONEncoder().encode([nuevo])
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("[DEBUG] JSON enviado a Supabase (supervisor):\n\(jsonString)")
            }
            request.httpBody = jsonData
            let (_, response) = try await makeConfiguredSession().data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 || httpResponse.statusCode == 200 {
                await fetchSupervisores()
            } else {
                self.errorMsg = "Error al agregar supervisor: Código de respuesta inesperado."
            }
        } catch {
            self.errorMsg = "Error al agregar supervisor: \(error.localizedDescription)"
        }
    }

    func deleteSupervisor(id: UUID) async {
        guard let url = URL(string: "\(supabaseURL)?id=eq.\(id.uuidString)") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        do {
            let (_, response) = try await makeConfiguredSession().data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchSupervisores()
            } else {
                self.errorMsg = "Error al eliminar supervisor: Código de respuesta inesperado."
            }
        } catch {
            self.errorMsg = "Error al eliminar supervisor: \(error.localizedDescription)"
        }
    }

    func updateSupervisor(supervisor: SupervisorRemoto) async {
        guard let url = URL(string: "\(supabaseURL)?id=eq.\(supervisor.id.uuidString)") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let body = ["nombre_y_apellido": supervisor.nombreYApellido]
        do {
            request.httpBody = try JSONEncoder().encode(body)
            let (_, response) = try await makeConfiguredSession().data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchSupervisores()
            } else {
                self.errorMsg = "Error al editar supervisor: Código de respuesta inesperado."
            }
        } catch {
            self.errorMsg = "Error al editar supervisor: \(error.localizedDescription)"
        }
    }
} 