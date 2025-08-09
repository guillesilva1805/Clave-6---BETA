import Foundation
import Supabase

/// Singleton que expone el cliente de Supabase configurado
final class SupabaseClientManager {
    static let shared = SupabaseClientManager()
    let client: SupabaseClient

    private init() {
        // Configuración real de Supabase:
        let supabaseURL = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co")!
        let supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74"
        print("[DEBUG] Supabase URL:", supabaseURL)
        print("[DEBUG] Supabase Key:", supabaseKey)
        // Configura un URLSession con timeout de 120 segundos
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 120
        config.timeoutIntervalForResource = 120
        config.httpAdditionalHeaders = [
            "Connection": "close",
            "Alt-Svc": "clear"
        ]
        let session = URLSession(configuration: config)
        let options = SupabaseClientOptions(global: .init(session: session))
        print("[DEBUG] Inicializando SupabaseClient con timeout de 120 segundos...")
        client = SupabaseClient(supabaseURL: supabaseURL, supabaseKey: supabaseKey, options: options)
        print("[DEBUG] SupabaseClient inicializado")
    }
} 
