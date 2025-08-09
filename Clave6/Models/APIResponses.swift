// Models/APIResponses.swift

import Foundation

// MARK: - Modelos de Request

struct InicioRequest: Codable {
    let dni: String
    let clave: String
    let correo: String
}

struct OTPRequest: Codable {
    let reportID: String
    let clave: String
}

struct ReporteRequest: Codable {
    let reportID: String
    let supervisor: String
    let frente: String
}

struct UbicacionRequest: Codable {
    let reportID: String
    let latitud: Double
    let longitud: Double
    let direccion: String
}

struct CuadrillaRequest: Codable {
    let reportID: String
    let cuadrilla: [String]
}

struct MetradoRequest: Codable {
    let reportID: String
    let metrado: Double
}

struct HorasRequest: Codable {
    let reportID: String
    let horas: Double
}

struct MediaRequest: Codable {
    let reportID: String
    let media: Data
}

struct EquiposRequest: Codable {
    let reportID: String
    let equipos: [String]
}

struct MaterialesRequest: Codable {
    let reportID: String
    let materiales: [String: Int]
}

// MARK: - Media URLs Request

struct MediaURLsRequest: Codable {
    let reportID: String
    let mediaUrls: [String]
    let mediaType: String
}

// MARK: - Registro

struct RegistroRequest: Codable {
    let dni: String
    let nombre: String
    let apellido: String
    let clave: String
    let correo: String
}

struct ConfirmarOTPRequest: Codable {
    let dni: String
    let otp: String
}

struct ConfirmarOTPResponse: Decodable {
    let exito: Bool
    let mensaje: String
    enum CodingKeys: String, CodingKey {
        case exito = "éxito"
        case mensaje
        case success
    }
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let exito = try? container.decode(Bool.self, forKey: .exito) {
            self.exito = exito
        } else if let success = try? container.decode(Bool.self, forKey: .success) {
            self.exito = success
        } else {
            self.exito = false
        }
        self.mensaje = (try? container.decode(String.self, forKey: .mensaje)) ?? ""
    }
}

// MARK: - Modelos de Response

struct InicioResponse: Decodable {
    let exito: Bool
    let mensaje: String
    let reportID: String?
    let supervisores: [String]?
    let frentes: [String]?
    let nombre: String?

    enum CodingKeys: String, CodingKey {
        case exito = "éxito"
        case mensaje
        case reportID
        case supervisores
        case frentes
        case success
        case message
        case nombre
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // Intenta decodificar 'éxito', si no existe, decodifica 'success'
        if let exito = try? container.decode(Bool.self, forKey: .exito) {
            self.exito = exito
        } else if let success = try? container.decode(Bool.self, forKey: .success) {
            self.exito = success
        } else {
            self.exito = false
        }
        // Intenta decodificar 'mensaje', si no existe, decodifica 'message'
        if let mensaje = try? container.decode(String.self, forKey: .mensaje) {
            self.mensaje = mensaje
        } else if let message = try? container.decode(String.self, forKey: .message) {
            self.mensaje = message
        } else {
            self.mensaje = ""
        }
        self.reportID = try? container.decodeIfPresent(String.self, forKey: .reportID)
        self.supervisores = try? container.decodeIfPresent([String].self, forKey: .supervisores)
        self.frentes = try? container.decodeIfPresent([String].self, forKey: .frentes)
        self.nombre = try? container.decodeIfPresent(String.self, forKey: .nombre)
    }
}

struct OTPResponse: Codable {
    let éxito: Bool
    let mensaje: String
}

struct ReporteResponse: Decodable {
    let exito: Bool
    let mensaje: String
    enum CodingKeys: String, CodingKey {
        case exito = "éxito"
        case mensaje
        case success
    }
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let exito = try? container.decode(Bool.self, forKey: .exito) {
            self.exito = exito
        } else if let success = try? container.decode(Bool.self, forKey: .success) {
            self.exito = success
        } else {
            self.exito = false
        }
        self.mensaje = (try? container.decode(String.self, forKey: .mensaje)) ?? ""
    }
}

struct UbicacionResponse: Codable {
    let éxito: Bool
    let mensaje: String
}

struct CuadrillaResponse: Codable {
    let éxito: Bool
    let mensaje: String
    let nombres: [String]
}

struct MetradoResponse: Codable {
    let éxito: Bool
    let mensaje: String
}

struct HorasResponse: Codable {
    let éxito: Bool
    let mensaje: String
}

struct MediaResponse: Codable {
    let éxito: Bool
    let mensaje: String
    let url: String?
}

struct EquiposResponse: Codable {
    let éxito: Bool
    let mensaje: String
}

struct MaterialesResponse: Codable {
    let éxito: Bool
    let mensaje: String
}

// MARK: – SummaryResponse

struct SummaryResponse: Codable {
    let éxito: Bool
    let mensaje: String
    let reportID: String
    let supervisor: String
    let frente: String
    let latitud: Double
    let longitud: Double
    let direccion: String
    let cuadrilla: [String]
    let disciplina: String
    let actividad: String
    let metrado: Double
    let horas: Double
    let mediaUrls: [String]
    let mediaType: String
    let equipos: [String]
    let materiales: [String: Int]
}

struct ValidarOTPRequest: Codable {
    let dni: String
    let otp: String
}

struct ValidarOTPResponse: Codable {
    let éxito: Bool
    let mensaje: String
}

// MARK: - Disciplinas Response
struct DisciplinasResponse: Codable {
    let éxito: Bool
    let mensaje: String
    let disciplinas: [String]
}

// MARK: - Actividad Response
struct ActividadResponse: Codable {
    let éxito: Bool
    let mensaje: String
    let actividades: [String]
}

// MARK: - Registro Response
struct RegistroResponse: Codable {
    let éxito: Bool
    let mensaje: String
}

struct DisciplinasRequest: Codable {
    let reportID: String
}

struct ActividadRequest: Codable {
    let reportID: String
    let actividad: String
} 