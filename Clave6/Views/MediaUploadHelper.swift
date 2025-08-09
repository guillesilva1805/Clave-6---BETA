import Foundation
import UIKit
import Supabase

func makeSupabaseClient() -> SupabaseClient {
    let config = URLSessionConfiguration.default
    config.timeoutIntervalForRequest = 60
    config.timeoutIntervalForResource = 60
    config.httpAdditionalHeaders = ["Alt-Svc": "clear"]
    let session = URLSession(configuration: config)
    let options = SupabaseClientOptions(global: .init(session: session))
    return SupabaseClient(
        supabaseURL: URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co")!,
        supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74",
        options: options
    )
}

let supabaseClient = makeSupabaseClient()

public func subirFotoASupabase(image: UIImage, reportID: String, completion: @escaping (Result<String, Error>) -> Void) {
    print("=== SUBIDA DE IMAGEN ===")
    print("Entorno: \(ProcessInfo.processInfo.environment)")
    print("Supabase URL: https://uppdkjfjxtjnukftgwhz.supabase.co")
    print("Bucket: imagenes-reporte")
    print("ReportID: \(reportID)")
    print("Tamaño de imagen: \(image.jpegData(compressionQuality: 0.6)?.count ?? 0) bytes")
    // Validar tamaño de imagen
    let maxSize = 10 * 1024 * 1024 // 10MB
    guard let imageData = image.jpegData(compressionQuality: 0.6) else {
        print("[ERROR] No se pudo convertir UIImage a JPEG")
        completion(.failure(NSError(domain: "No se pudo convertir UIImage a JPEG", code: 0)))
        return
    }
    
    if imageData.count > maxSize {
        print("[ERROR] Imagen demasiado grande: \(imageData.count) bytes")
        completion(.failure(NSError(domain: "Imagen demasiado grande", code: 1)))
        return
    }
    
    let uuid = UUID().uuidString
    let fileName = "\(reportID)_\(uuid).jpg"
    print("[DEBUG] Iniciando subida de imagen: \(fileName)")
    print("[DEBUG] Tamaño de imagen: \(imageData.count) bytes")
    
    Task {
        do {
            print("[DEBUG] Intentando subir a Supabase...")
            try await supabaseClient.storage.from("imagenes-reporte").upload(fileName, data: imageData, options: FileOptions(cacheControl: "3600", contentType: "image/jpeg", upsert: true))
            let publicUrl = "https://uppdkjfjxtjnukftgwhz.supabase.co/storage/v1/object/public/imagenes-reporte/\(fileName)"
            print("[DEBUG] Imagen subida exitosamente: \(publicUrl)")
            completion(.success(publicUrl))
        } catch {
            print("[ERROR] Error al subir imagen: \(error)")
            completion(.failure(error))
        }
    }
} 