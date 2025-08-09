import Foundation
import Combine
import Supabase
import SwiftUI

@MainActor
final class DisciplinaViewModel: ObservableObject {
    // 🎯 Catálogos en memoria
    @Published var disciplinas: [Disciplina] = []
    @Published var actividadesPorDisciplina: [UUID: [Actividad]] = [:]
    @Published var frentes: [Frente] = []
    @Published var supervisores: [Supervisor] = []
    
    // 🎯 Reportes en memoria
    @Published var reportes: [ReporteMDT] = []
    
    // Network Monitor
    let networkMonitor: NetworkMonitor
    
    init(networkMonitor: NetworkMonitor = NetworkMonitor()) {
        self.networkMonitor = networkMonitor
        // Cargar disciplinas automáticamente al iniciar
        Task {
            await fetchDisciplinas()
        }
    }
    
    // MARK: - Fetch Disciplinas
    func fetchDisciplinas() async {
        print("[DEBUG] fetchDisciplinas llamada")
        if networkMonitor.isConnected {
            print("[DEBUG] Con internet, intentando cargar disciplinas desde Supabase...")
            let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/disciplinas?select=*")!
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
            request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
            request.setValue("close", forHTTPHeaderField: "Connection")
            request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData

            let config = URLSessionConfiguration.ephemeral
            config.timeoutIntervalForRequest = 30
            let session = URLSession(configuration: config)

            do {
                let (data, response) = try await session.data(for: request)
                if let httpResponse = response as? HTTPURLResponse {
                    print("[DEBUG] Status code (disciplinas):", httpResponse.statusCode)
                    print("[DEBUG] Headers (disciplinas):", httpResponse.allHeaderFields)
                }
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let lista = try decoder.decode([Disciplina].self, from: data)
                print("[DEBUG] Disciplinas cargadas:", lista)
                print("[DEBUG] Cantidad de disciplinas:", lista.count)
                DispatchQueue.main.async {
                    self.disciplinas = lista
                    // Imprimir los IDs y nombres de las disciplinas
                    for disciplina in self.disciplinas {
                        print("Disciplina: \(disciplina.disciplina) - ID: \(disciplina.id.uuidString)")
                    }
                    // Guardar localmente la lista completa de disciplinas
                    try? LocalDataService.shared.guardarDisciplinas(lista)
                }
            } catch {
                print("[DEBUG] Error fetchDisciplinas:", error)
                // Reintento automático en caso de fallo
                print("[DEBUG] Reintentando fetchDisciplinas...")
                try? await Task.sleep(nanoseconds: 2_000_000_000) // Esperar 2 segundos
                await fetchDisciplinas()
            }
        } else {
            print("[DEBUG] Sin internet, intentando leer disciplinas locales...")
            do {
                let disciplinasLocales = try LocalDataService.shared.leerDisciplinas()
                print("[DEBUG] Disciplinas locales leídas:", disciplinasLocales)
                DispatchQueue.main.async {
                    self.disciplinas = disciplinasLocales
                }
            } catch {
                print("[DEBUG] Error leyendo disciplinas locales:", error)
                DispatchQueue.main.async {
                    self.disciplinas = []
                }
            }
        }
    }
    
    // MARK: - Fetch Actividades para una Disciplina
    func fetchActividades(for disciplinaId: UUID) async {
        print("[DEBUG] fetchActividades(for:) llamada para disciplinaId:", disciplinaId.uuidString)
        if networkMonitor.isConnected {
            let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/actividades?select=*")!
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
            request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
            request.setValue("close", forHTTPHeaderField: "Connection")
            request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData

            let config = URLSessionConfiguration.ephemeral
            config.timeoutIntervalForRequest = 30
            let session = URLSession(configuration: config)

            do {
                let (data, response) = try await session.data(for: request)
                if let httpResponse = response as? HTTPURLResponse {
                    print("[DEBUG] Status code (actividades):", httpResponse.statusCode)
                    print("[DEBUG] Headers (actividades):", httpResponse.allHeaderFields)
                }
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let lista = try decoder.decode([Actividad].self, from: data)
                print("[DEBUG] Actividades cargadas:", lista)
                print("[DEBUG] Cantidad de actividades:", lista.count)
                // Agrupar por disciplina
                var actividadesDict: [String: [String]] = [:]
                for actividad in lista {
                    let clave = actividad.disciplinaId.uuidString
                    actividadesDict[clave, default: []].append(actividad.nombre)
                }
                print("[DEBUG] Diccionario de actividades agrupadas:", actividadesDict)
                // Guardar localmente
                try? LocalDataService.shared.guardarActividades(actividadesDict)
                // Actualizar en memoria solo la disciplina solicitada
                let nombres = actividadesDict[disciplinaId.uuidString] ?? []
                let modelos = nombres.map { nombre in
                    Actividad(id: UUID(), disciplinaId: disciplinaId, nombre: nombre, createdAt: nil, updatedAt: nil)
                }
                DispatchQueue.main.async {
                    self.actividadesPorDisciplina[disciplinaId] = modelos
                }
            } catch {
                print("[DEBUG] Error fetchActividades:", error)
                // Reintento automático en caso de fallo
                print("[DEBUG] Reintentando fetchActividades...")
                try? await Task.sleep(nanoseconds: 2_000_000_000) // Esperar 2 segundos
                await fetchActividades(for: disciplinaId)
            }
        } else {
            print("[DEBUG] Sin internet, intentando leer actividades locales...")
            do {
                let actividadesLocales = try LocalDataService.shared.leerActividades()
                print("[DEBUG] Actividades locales leídas:", actividadesLocales)
                print("[DEBUG] Buscando actividades para disciplinaId:", disciplinaId.uuidString)
                let nombres = actividadesLocales[disciplinaId.uuidString] ?? []
                print("[DEBUG] Actividades encontradas:", nombres)
                let modelos = nombres.map { nombre in
                    Actividad(id: UUID(), disciplinaId: disciplinaId, nombre: nombre, createdAt: nil, updatedAt: nil)
                }
                DispatchQueue.main.async {
                    self.actividadesPorDisciplina[disciplinaId] = modelos
                }
            } catch {
                print("[DEBUG] Error leyendo actividades locales:", error)
                DispatchQueue.main.async {
                    self.actividadesPorDisciplina[disciplinaId] = []
                }
            }
        }
    }
    
    // MARK: - Fetch Frentes (usando URLSession directa con capa extra de robustez)
    func fetchFrentes() async {
        print("[DEBUG] fetchFrentes llamada")
        if networkMonitor.isConnected {
            let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/frentes?select=*")!
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
            request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
            request.setValue("close", forHTTPHeaderField: "Connection")
            request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData

            let config = URLSessionConfiguration.ephemeral
            config.timeoutIntervalForRequest = 30
            let session = URLSession(configuration: config)

            do {
                let (data, response) = try await session.data(for: request)
                if let httpResponse = response as? HTTPURLResponse {
                    print("[DEBUG] Status code (frentes):", httpResponse.statusCode)
                    print("[DEBUG] Headers (frentes):", httpResponse.allHeaderFields)
                }
                let frentes = try JSONDecoder().decode([Frente].self, from: data)
                print("[DEBUG] Frentes cargados:", frentes)
                print("[DEBUG] Cantidad de frentes:", frentes.count)
                DispatchQueue.main.async {
                    self.frentes = frentes
                    // Guardar localmente solo los nombres
                    let nombres = frentes.map { $0.frentes }
                    try? LocalDataService.shared.guardarFrentes(nombres)
                }
            } catch {
                print("[DEBUG] Error fetchFrentes:", error)
                // Reintento automático en caso de fallo
                print("[DEBUG] Reintentando fetchFrentes...")
                try? await Task.sleep(nanoseconds: 2_000_000_000) // Esperar 2 segundos
                await fetchFrentes()
            }
        } else {
            print("[DEBUG] Sin internet, intentando leer frentes locales...")
            do {
                let frentesLocales = try LocalDataService.shared.leerFrentes()
                print("[DEBUG] Frentes locales leídos:", frentesLocales)
                DispatchQueue.main.async {
                    self.frentes = frentesLocales.map { nombre in
                        Frente(id: UUID(), frentes: nombre, createdAt: nil, updatedAt: nil)
                    }
                }
            } catch {
                print("[DEBUG] Error leyendo frentes locales:", error)
                DispatchQueue.main.async {
                    self.frentes = []
                }
            }
        }
    }
    
    // MARK: - Fetch Supervisores (usando URLSession directa con capa extra de robustez)
    func fetchSupervisores() async {
        print("[DEBUG] fetchSupervisores llamada")
        if networkMonitor.isConnected {
            let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/supervisores?select=*")!
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
            request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
            request.setValue("close", forHTTPHeaderField: "Connection")
            request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData

            let config = URLSessionConfiguration.ephemeral
            config.timeoutIntervalForRequest = 30
            let session = URLSession(configuration: config)

            do {
                let (data, response) = try await session.data(for: request)
                if let httpResponse = response as? HTTPURLResponse {
                    print("[DEBUG] Status code:", httpResponse.statusCode)
                    print("[DEBUG] Headers:", httpResponse.allHeaderFields)
                }
                let supervisores = try JSONDecoder().decode([Supervisor].self, from: data)
                print("[DEBUG] Supervisores cargados:", supervisores)
                print("[DEBUG] Cantidad de supervisores:", supervisores.count)
                DispatchQueue.main.async {
                    self.supervisores = supervisores
                    // Guardar localmente
                    let nombres = supervisores.map { $0.nombreYApellido }
                    try? LocalDataService.shared.guardarSupervisores(nombres)
                }
            } catch {
                print("[DEBUG] Error fetchSupervisores:", error)
                // Reintento automático en caso de fallo
                print("[DEBUG] Reintentando fetchSupervisores...")
                try? await Task.sleep(nanoseconds: 2_000_000_000) // Esperar 2 segundos
                await fetchSupervisores()
            }
        } else {
            print("[DEBUG] Sin internet, intentando leer supervisores locales...")
            do {
                let supervisoresLocales = try LocalDataService.shared.leerSupervisores()
                print("[DEBUG] Supervisores locales leídos:", supervisoresLocales)
                DispatchQueue.main.async {
                    self.supervisores = supervisoresLocales.map { nombre in
                        Supervisor(id: UUID(), nombreYApellido: nombre, createdAt: nil, updatedAt: nil)
                    }
                }
            } catch {
                print("[DEBUG] Error leyendo supervisores locales:", error)
                DispatchQueue.main.async {
                    self.supervisores = []
                }
            }
        }
    }
    
    // MARK: - Fetch Reportes
    func fetchReportes() async {
        do {
            let response = try await SupabaseClientManager.shared.client
                .from("reportes_mdt")
                .select()
                .execute()
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let lista = try decoder.decode([ReporteMDT].self, from: response.data)
            self.reportes = lista
        } catch {
            print("Error fetchReportes:", error)
        }
    }
    
    // MARK: - Soporte Offline con UserDefaults
    private let pendientesKey = "reportes_pendientes"

    func saveReportePendiente(_ reporte: ReporteMDT) {
        print("saveReportePendiente llamado")
        var pendientes = (UserDefaults.standard.data(forKey: pendientesKey)
            .flatMap { try? JSONDecoder().decode([ReporteMDT].self, from: $0) }) ?? []
        pendientes.append(reporte)
        if let data = try? JSONEncoder().encode(pendientes) {
            UserDefaults.standard.set(data, forKey: pendientesKey)
            print("Reporte \(reporte) guardado localmente")
        } else {
            print("Error al guardar pendiente localmente")
        }
    }

    func syncPendientes() async {
        print("syncPendientes llamado")
        guard let data = UserDefaults.standard.data(forKey: pendientesKey),
              let pendientes = try? JSONDecoder().decode([ReporteMDT].self, from: data),
              !pendientes.isEmpty else {
            print("No hay pendientes para sincronizar")
            return
        }
        print("Iniciando sync de \(pendientes.count) pendientes")
        var pendientesRestantes: [ReporteMDT] = []
        for reporte in pendientes {
            do {
                let insertObj = [
                    "frente_id": reporte.frenteId.uuidString,
                    "supervisor_id": reporte.supervisorId.uuidString,
                    "disciplinaId": reporte.disciplinaId.uuidString,
                    "actividad_id": reporte.actividadId.uuidString,
                    "notas": reporte.notas ?? ""
                ]
                _ = try await SupabaseClientManager.shared.client
                    .from("reportes_mdt")
                    .insert(insertObj)
                    .execute()
                print("Sync pendiente exitoso:", reporte)
            } catch {
                print("Error en sync de reporte:", reporte, error)
                pendientesRestantes.append(reporte)
            }
        }
        if pendientesRestantes.isEmpty {
            UserDefaults.standard.removeObject(forKey: pendientesKey)
            print("Todos los pendientes sincronizados y limpiados")
        } else {
            if let data = try? JSONEncoder().encode(pendientesRestantes) {
                UserDefaults.standard.set(data, forKey: pendientesKey)
            }
            print("Quedaron \(pendientesRestantes.count) pendientes sin sincronizar")
        }
    }

    // MARK: - Flujo de prueba para simular offline y sync
    func testOfflineSyncFlow() async {
        print("--- INICIO FLUJO DE PRUEBA OFFLINE ---")
        // Simula guardar un reporte pendiente
        let dummyReporte = ReporteMDT(
            id: UUID(),
            frenteId: UUID(),
            supervisorId: UUID(),
            disciplinaId: UUID(),
            actividadId: UUID(),
            notas: "Prueba offline"
        )
        saveReportePendiente(dummyReporte)
        // Simula reconexión y sincronización
        await syncPendientes()
        print("--- FIN FLUJO DE PRUEBA OFFLINE ---")
    }

    // MARK: - Frentes: Agregar, Eliminar y Actualizar en Supabase
    func addFrente(nombre: String) async {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nombreLimpio.isEmpty else {
            print("[ERROR] El nombre del frente no puede estar vacío.")
            return
        }
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/frentes")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let nuevo = Frente(id: UUID(), frentes: nombreLimpio, createdAt: nil, updatedAt: nil)
        do {
            let jsonData = try JSONEncoder().encode([nuevo])
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("[DEBUG] JSON enviado a Supabase (frente):\n\(jsonString)")
            }
            request.httpBody = jsonData
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 || httpResponse.statusCode == 200 {
                await fetchFrentes()
            } else {
                print("[ERROR] Error al agregar frente: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al agregar frente: \(error.localizedDescription)")
        }
    }

    func deleteFrente(id: UUID) async {
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/frentes?id=eq.\(id.uuidString)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchFrentes()
            } else {
                print("[ERROR] Error al eliminar frente: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al eliminar frente: \(error.localizedDescription)")
        }
    }

    func updateFrente(frente: Frente) async {
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/frentes?id=eq.\(frente.id.uuidString)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let body = ["frentes": frente.frentes]
        do {
            request.httpBody = try JSONEncoder().encode(body)
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchFrentes()
            } else {
                print("[ERROR] Error al editar frente: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al editar frente: \(error.localizedDescription)")
        }
    }

    // MARK: - Disciplinas: Agregar, Eliminar y Actualizar en Supabase
    func addDisciplina(nombre: String) async {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nombreLimpio.isEmpty else {
            print("[ERROR] El nombre de la disciplina no puede estar vacío.")
            return
        }
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/disciplinas")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let nueva = Disciplina(id: UUID(), disciplina: nombreLimpio, createdAt: nil, updatedAt: nil)
        do {
            let jsonData = try JSONEncoder().encode([nueva])
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("[DEBUG] JSON enviado a Supabase (disciplina):\n\(jsonString)")
            }
            request.httpBody = jsonData
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 || httpResponse.statusCode == 200 {
                await fetchDisciplinas()
            } else {
                print("[ERROR] Error al agregar disciplina: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al agregar disciplina: \(error.localizedDescription)")
        }
    }

    func deleteDisciplina(id: UUID) async {
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/disciplinas?id=eq.\(id.uuidString)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchDisciplinas()
            } else {
                print("[ERROR] Error al eliminar disciplina: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al eliminar disciplina: \(error.localizedDescription)")
        }
    }

    func updateDisciplina(disciplina: Disciplina) async {
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/disciplinas?id=eq.\(disciplina.id.uuidString)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let body = ["disciplina": disciplina.disciplina]
        do {
            request.httpBody = try JSONEncoder().encode(body)
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchDisciplinas()
            } else {
                print("[ERROR] Error al editar disciplina: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al editar disciplina: \(error.localizedDescription)")
        }
    }

    // MARK: - Actividades: Agregar, Eliminar y Actualizar en Supabase
    func addActividad(nombre: String, disciplinaId: UUID) async {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nombreLimpio.isEmpty else {
            print("[ERROR] El nombre de la actividad no puede estar vacío.")
            return
        }
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/actividades")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let nueva = Actividad(id: UUID(), disciplinaId: disciplinaId, nombre: nombreLimpio, createdAt: nil, updatedAt: nil)
        do {
            let jsonData = try JSONEncoder().encode([nueva])
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("[DEBUG] JSON enviado a Supabase (actividad):\n\(jsonString)")
            }
            request.httpBody = jsonData
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 || httpResponse.statusCode == 200 {
                await fetchActividades(for: disciplinaId)
            } else {
                print("[ERROR] Error al agregar actividad: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al agregar actividad: \(error.localizedDescription)")
        }
    }

    func deleteActividad(id: UUID, disciplinaId: UUID) async {
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/actividades?id=eq.\(id.uuidString)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchActividades(for: disciplinaId)
            } else {
                print("[ERROR] Error al eliminar actividad: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al eliminar actividad: \(error.localizedDescription)")
        }
    }

    func updateActividad(actividad: Actividad) async {
        let url = URL(string: "https://uppdkjfjxtjnukftgwhz.supabase.co/rest/v1/actividades?id=eq.\(actividad.id.uuidString)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "apikey")
        request.setValue("Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVwcGRramZqeHRqbnVrZnRnd2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc3MDE3NjMsImV4cCI6MjA2MzI3Nzc2M30._bPFFm4NqghiVPmytaGkiD40QFc1Ct-oIQx1gOK0g74", forHTTPHeaderField: "Authorization")
        request.setValue("close", forHTTPHeaderField: "Connection")
        let body = ["nombre": actividad.nombre]
        do {
            request.httpBody = try JSONEncoder().encode(body)
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 || httpResponse.statusCode == 200 {
                await fetchActividades(for: actividad.disciplinaId)
            } else {
                print("[ERROR] Error al editar actividad: Código de respuesta inesperado.")
            }
        } catch {
            print("[ERROR] Error al editar actividad: \(error.localizedDescription)")
        }
    }
} 
