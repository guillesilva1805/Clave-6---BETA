import Foundation
import Supabase

struct CorreoNotificacion: Identifiable, Codable, Equatable {
    var id: UUID
    var email: String

    enum CodingKeys: String, CodingKey {
        case id
        case email
    }

    init(id: UUID, email: String) {
        self.id = id
        self.email = email
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let idString = try container.decode(String.self, forKey: .id)
        guard let uuid = UUID(uuidString: idString) else {
            throw DecodingError.dataCorruptedError(forKey: .id, in: container, debugDescription: "ID no es un UUID válido")
        }
        self.id = uuid
        self.email = try container.decode(String.self, forKey: .email)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(email, forKey: .email)
    }
}

@MainActor
class CorreosViewModel: ObservableObject {
    @Published var correos: [CorreoNotificacion] = []
    @Published var isLoading = false
    @Published var errorMsg: String?

    let supabaseURL = "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/correos_notificacion"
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

    func fetchCorreos() async {
        isLoading = true
        defer { isLoading = false }
        guard let url = URL(string: supabaseURL) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        do {
            let (data, _) = try await makeConfiguredSession().data(for: request)
            if let jsonString = String(data: data, encoding: .utf8) {
                print("[DEBUG] JSON recibido de Supabase (correos):\n\(jsonString)")
            }
            let lista = try JSONDecoder().decode([CorreoNotificacion].self, from: data)
            self.correos = lista
            self.errorMsg = nil
        } catch {
            print("[DEBUG] Error al cargar correos: \(error)")
            self.errorMsg = "Error al cargar correos: \(error.localizedDescription)"
        }
    }

    func addCorreo(email: String) async {
        guard let url = URL(string: supabaseURL) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let nuevo = CorreoNotificacion(id: UUID(), email: email)
        do {
            request.httpBody = try JSONEncoder().encode([nuevo])
            let (_, response) = try await makeConfiguredSession().data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 || httpResponse.statusCode == 200 {
                await fetchCorreos()
            } else {
                self.errorMsg = "Error al agregar correo: Código de respuesta inesperado."
            }
        } catch {
            self.errorMsg = "Error al agregar correo: \(error.localizedDescription)"
        }
    }

    func deleteCorreo(id: UUID) async {
        guard let url = URL(string: "\(supabaseURL)?id=eq.\(id.uuidString)") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        do {
            let (_, response) = try await makeConfiguredSession().data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchCorreos()
            } else {
                self.errorMsg = "Error al eliminar correo: Código de respuesta inesperado."
            }
        } catch {
            self.errorMsg = "Error al eliminar correo: \(error.localizedDescription)"
        }
    }

    func updateCorreo(correo: CorreoNotificacion) async {
        guard let url = URL(string: "\(supabaseURL)?id=eq.\(correo.id.uuidString)") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let body = ["email": correo.email]
        do {
            request.httpBody = try JSONEncoder().encode(body)
            let (_, response) = try await makeConfiguredSession().data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchCorreos()
            } else {
                self.errorMsg = "Error al editar correo: Código de respuesta inesperado."
            }
        } catch {
            self.errorMsg = "Error al editar correo: \(error.localizedDescription)"
        }
    }
} 