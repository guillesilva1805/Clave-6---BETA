// Services/APIService.swift

import Foundation

class APIService {
    static let shared = APIService()
    private init() {}
    
    // MARK: - Métodos de Autenticación
    
    func iniciar(dni: String, clave: String, correo: String, codigoInvitacion: String = "", completion: @escaping (Result<InicioResponse, Error>) -> Void) {
        let registroURL = Config.Webhooks.iniciar
        let registroRequest = [
            "dni": dni,
            "contraseña": clave,
            "correo": correo,
            "codigoInvitacion": codigoInvitacion
        ]
        
        guard let url = URL(string: registroURL) else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try? JSONSerialization.data(withJSONObject: registroRequest)
        
        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }
            
            print("JSON crudo recibido para login empleado:", String(data: data, encoding: .utf8) ?? "No es texto")
            
            // Puedes personalizar el manejo de la respuesta aquí según lo que devuelva tu webhook
            do {
                let decodedResponse = try JSONDecoder().decode(InicioResponse.self, from: data)
                completion(.success(decodedResponse))
            } catch {
                completion(.failure(APIError.decodingError))
            }
        }.resume()
    }
    
    func confirmarOTP(dni: String, otp: String, completion: @escaping (Result<ConfirmarOTPResponse, Error>) -> Void) {
        let req = ConfirmarOTPRequest(dni: dni, otp: otp)
        performRequest(to: Config.Webhooks.confirmarOTP, with: req, completion: completion)
    }
    
    func validarOTP(
        dni: String,
        otp: String,
        completion: @escaping (Result<ValidarOTPResponse, Error>) -> Void
    ) {
        let req = ValidarOTPRequest(dni: dni, otp: otp)
        performRequest(to: Config.Webhooks.validarOTP, with: req, completion: completion)
    }
    
    // MARK: - Métodos de Reporte
    
    func nuevoReporte(reportID: String, supervisor: String, frente: String, completion: @escaping (Result<ReporteResponse, Error>) -> Void) {
        let request = ReporteRequest(reportID: reportID, supervisor: supervisor, frente: frente)
        performRequest(to: Config.Webhooks.nuevoReporte, with: request, completion: completion)
    }
    
    func enviarUbicacion(reportID: String, latitud: Double, longitud: Double, direccion: String, completion: @escaping (Result<UbicacionResponse, Error>) -> Void) {
        let request = UbicacionRequest(reportID: reportID, latitud: latitud, longitud: longitud, direccion: direccion)
        performRequest(to: Config.Webhooks.ubicacion, with: request, completion: completion)
    }
    
    func obtenerDisciplinas(reportID: String, completion: @escaping (Result<DisciplinasResponse, Error>) -> Void) {
        let request = DisciplinasRequest(reportID: reportID)
        performRequest(to: Config.Webhooks.disciplinas, with: request, completion: completion)
    }
    
    func enviarActividad(reportID: String, actividad: String, completion: @escaping (Result<ActividadResponse, Error>) -> Void) {
        let request = ActividadRequest(reportID: reportID, actividad: actividad)
        performRequest(to: Config.Webhooks.actividad, with: request, completion: completion)
    }
    
    func enviarCuadrilla(reportID: String, cuadrilla: [String], completion: @escaping (Result<CuadrillaResponse, Error>) -> Void) {
        let request = CuadrillaRequest(reportID: reportID, cuadrilla: cuadrilla)
        performRequest(to: Config.Webhooks.cuadrilla, with: request, completion: completion)
    }
    
    func enviarMetrado(reportID: String, metrado: Double, completion: @escaping (Result<MetradoResponse, Error>) -> Void) {
        let request = MetradoRequest(reportID: reportID, metrado: metrado)
        performRequest(to: Config.Webhooks.metrado, with: request, completion: completion)
    }
    
    func enviarHoras(reportID: String, horas: Double, completion: @escaping (Result<HorasResponse, Error>) -> Void) {
        let request = HorasRequest(reportID: reportID, horas: horas)
        performRequest(to: Config.Webhooks.horas, with: request, completion: completion)
    }
    
    func enviarMedia(reportID: String, media: Data, completion: @escaping (Result<MediaResponse, Error>) -> Void) {
        let request = MediaRequest(reportID: reportID, media: media)
        performRequest(to: Config.Webhooks.media, with: request, completion: completion)
    }
    
    func enviarEquipos(reportID: String, equipos: [String], completion: @escaping (Result<EquiposResponse, Error>) -> Void) {
        let request = EquiposRequest(reportID: reportID, equipos: equipos)
        performRequest(to: Config.Webhooks.equipos, with: request, completion: completion)
    }
    
    func enviarMateriales(reportID: String, materiales: [String: Int], completion: @escaping (Result<MaterialesResponse, Error>) -> Void) {
        let request = MaterialesRequest(reportID: reportID, materiales: materiales)
        performRequest(to: Config.Webhooks.materiales, with: request, completion: completion)
    }
    
    /// Envía un array de URLs de fotos/videos
    func enviarMediaURLs(
        reportID: String,
        mediaUrls: [String],
        mediaType: String,
        completion: @escaping (Result<MediaResponse, Error>) -> Void
    ) {
        let request = MediaURLsRequest(
            reportID: reportID,
            mediaUrls: mediaUrls,
            mediaType: mediaType
        )
        performRequest(
            to: Config.Webhooks.media,
            with: request,
            completion: completion
        )
    }
    
    /// Obtiene el resumen completo de un reporte
    func obtenerResumen(
        reportID: String,
        completion: @escaping (Result<SummaryResponse, Error>) -> Void
    ) {
        let urlString = Config.Webhooks.base + "/resumen?reportID=\(reportID)"
        guard let url = URL(string: urlString) else {
            completion(.failure(APIError.invalidURL))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        performRequest(to: urlString, with: EmptyRequest(), completion: completion)
    }
    
    // MARK: - Registro de Usuario
    
    /// Registro de usuario usando el endpoint directo proporcionado
    func registerUser(dni: String, nombre: String, apellido: String, cargo: String, clave: String, correo: String, completion: @escaping (Result<RegistroResponse, Error>) -> Void) {
        let req: [String: String] = [
            "dni": dni,
            "nombre": nombre,
            "apellido": apellido,
            "cargo": cargo,
            "contraseña": clave,
            "correo": correo
        ]
        let url = "https://guillesilva04.app.n8n.cloud/webhook/recursos-humanos/registro"
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: req)
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }
            do {
                let decodedResponse = try JSONDecoder().decode(RegistroResponse.self, from: data)
                completion(.success(decodedResponse))
            } catch {
                print("Error decode RegistroResponse:", error)
                print("Respuesta cruda:", String(data: data, encoding: .utf8) ?? "nil")
                let httpResponse = response as? HTTPURLResponse
                if httpResponse?.statusCode == 200 {
                    let fakeResponse = RegistroResponse(éxito: true, mensaje: "Registro exitoso (respuesta no decodificable)")
                    completion(.success(fakeResponse))
                } else {
                    completion(.failure(APIError.decodingError))
                }
            }
        }.resume()
    }
    
    /// Registro de usuario usando un endpoint personalizado
    func registerUserCustomURL(dni: String, nombre: String, apellido: String, cargo: String, clave: String, correo: String, url: String, completion: @escaping (Result<RegistroResponse, Error>) -> Void) {
        let req: [String: String] = [
            "dni": dni,
            "nombre": nombre,
            "apellido": apellido,
            "cargo": cargo,
            "contraseña": clave,
            "correo": correo
        ]
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: req)
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }
            do {
                let decodedResponse = try JSONDecoder().decode(RegistroResponse.self, from: data)
                completion(.success(decodedResponse))
            } catch {
                print("Error decode RegistroResponse:", error)
                print("Respuesta cruda:", String(data: data, encoding: .utf8) ?? "nil")
                let httpResponse = response as? HTTPURLResponse
                if httpResponse?.statusCode == 200 {
                    let fakeResponse = RegistroResponse(éxito: true, mensaje: "Registro exitoso (respuesta no decodificable)")
                    completion(.success(fakeResponse))
                } else {
                    completion(.failure(APIError.decodingError))
                }
            }
        }.resume()
    }
    
    // MARK: - NUEVO FLUJO DE REGISTRO DE EMPLEADO
    func registerEmployeeNew(email: String, dni: String, nombre: String, apellido: String, password: String, codigoInvitacion: String = "", completion: @escaping (Result<String, Error>) -> Void) {
        let url = URL(string: "https://guillesilva04business.app.n8n.cloud/webhook/register")!
        let body: [String: String] = [
            "email": email,
            "dni": dni,
            "nombre": nombre,
            "apellido": apellido,
            "password": password,
            "codigoInvitacion": codigoInvitacion
        ]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }
            // DEBUG: Imprime la respuesta cruda del servidor
            print("RESPUESTA REGISTRO:", String(data: data, encoding: .utf8) ?? "nil")
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let status = json["status"] as? String, status == "ok",
                  let pendingId = json["pending_id"] as? String else {
                completion(.failure(APIError.decodingError))
                return
            }
            completion(.success(pendingId))
        }.resume()
    }

    func verifyEmployeeOTP(pendingId: String, code: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        let url = URL(string: "https://guillesilva04business.app.n8n.cloud/webhook/verify")!
        let body: [String: String] = [
            "pending_id": pendingId,
            "code": code
        ]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let status = json["status"] as? String else {
                completion(.failure(APIError.decodingError))
                return
            }
            if status == "registered" {
                completion(.success(true))
            } else {
                let message = json["message"] as? String ?? "Código inválido o expirado"
                completion(.failure(NSError(domain: "OTP", code: 1, userInfo: [NSLocalizedDescriptionKey: message])))
            }
        }.resume()
    }
    
    // MARK: - Método Genérico de Red
    
    private func performRequest<T: Encodable, U: Decodable>(to urlString: String, with body: T, completion: @escaping (Result<U, Error>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = Config.API.timeout
        
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(body)
        } catch {
            completion(.failure(APIError.encodingError))
            return
        }
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }
            
            do {
                let decodedResponse = try JSONDecoder().decode(U.self, from: data)
                completion(.success(decodedResponse))
            } catch {
                completion(.failure(APIError.decodingError))
            }
        }
        
        task.resume()
    }
}

// MARK: - Errores

enum APIError: Error {
    case invalidURL
    case encodingError
    case decodingError
    case noData
    case serverError(String)
}

// Un request vacío para poder usar performRequest en GET
private struct EmptyRequest: Encodable {} 