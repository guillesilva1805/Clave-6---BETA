import Foundation
import UIKit

class ReporteService {
    static let shared = ReporteService()
    private init() {}

    // Enviar el reporte principal (sin medios)
    func enviarReportePrincipal(datos: [String: String], completion: @escaping (Result<Void, Error>) -> Void) {
        let urlString = "https://guillesilva04business.app.n8n.cloud/webhook/1"
        guard let url = URL(string: urlString) else {
            completion(.failure(ReporteError.urlInvalida))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: datos)
        } catch {
            completion(.failure(error))
            return
        }
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            completion(.success(()))
        }.resume()
    }

    // Enviar medios (fotos/videos) SOLO URLs
    func enviarMedios(medios: [[String: String]], dni: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let mediaUrl = "https://guillesilva04business.app.n8n.cloud/webhook/1"
        guard let url = URL(string: mediaUrl) else {
            completion(.failure(ReporteError.urlInvalida))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "dni_usuario": dni,
            "medios": medios
        ]
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            completion(.failure(error))
            return
        }
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            completion(.success(()))
        }.resume()
    }

    // Enviar el reporte completo (datos + medios)
    func enviarReporteCompleto(datos: [String: String], medios: [[String: String]], completion: @escaping (Result<Void, Error>) -> Void) {
        let urlString = "https://guillesilva04business.app.n8n.cloud/webhook/1"
        guard let url = URL(string: urlString) else {
            completion(.failure(ReporteError.urlInvalida))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        var body: [String: Any] = datos
        body["medios"] = medios
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            completion(.failure(error))
            return
        }
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            completion(.success(()))
        }.resume()
    }

    // Limpiar datos temporales
    func limpiarDatosTemporales(dni: String) {
        // Llama a tu LocalDataService.shared.eliminarDatosTemporales(dni: dni)
    }

    // Validar campos requeridos
    func validarCampos(datos: [String: String], requiredFields: [String]) -> [String] {
        return requiredFields.filter { datos[$0] == nil || datos[$0]?.isEmpty == true }
    }

    enum ReporteError: Error {
        case urlInvalida
        case camposFaltantes([String])
        case errorEnMedios
    }
} 