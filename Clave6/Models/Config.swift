// Models/Config.swift

import Foundation

enum Entorno {
    case desarrollo
    case produccion

    private var dominioN8N: String {
        switch self {
        case .desarrollo:
            return "guillesilva04.app.n8n.cloud"
        case .produccion:
            return "guillesilva04.app.n8n.cloud"
        }
    }

    var baseURL: String {
        "https://\(dominioN8N)/webhook-test"
    }
}

struct Config {
    static let entorno: Entorno = .desarrollo

    struct Webhooks {
        static let base = Config.entorno.baseURL + "/produccion"

        static let iniciar      = "https://guillesilva04business.app.n8n.cloud/webhook/login"
        static let iniciarOTP   = "\(base)/iniciar-otp"
        static let nuevoReporte = "\(base)/nuevo-reporte"
        static let disciplinas  = "\(base)/disciplinas"
        static let actividad    = "\(base)/actividad"
        static let ubicacion    = "\(base)/ubicacion"
        static let cuadrilla    = "\(base)/cuadrilla"
        static let metrado      = "\(base)/metrado"
        static let horas        = "\(base)/horas"
        static let media        = "\(base)/media"
        static let equipos      = "\(base)/equipos"
        static let materiales   = "\(base)/materiales"
        static let registrar    = "\(base)/registrar"
        static let registro     = "https://guillesilva04.app.n8n.cloud/webhook/recursos-humanos/registro"
        static let confirmarOTP = "https://guillesilva04.app.n8n.cloud/webhook/recursos-humanos/validar"
        static let validarOTP   = "https://guillesilva04.app.n8n.cloud/webhook/recursos-humanos/validar"
    }

    struct API {
        static let timeout: TimeInterval = 30
        static let maxRetries = 3
    }
} 