import Foundation

class LocalDataService {
    static let shared = LocalDataService()
    private init() {}
    
    // Ruta raíz: .../datos_del_reporte/<dni>/
    private func userRootFolder(dni: String) -> URL {
        let root = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return root.appendingPathComponent("datos_del_reporte/")
            .appendingPathComponent(dni)
    }
    
    // Guardar dato en un paso
    func guardarDato(_ dato: String, paso: String, dni: String) throws {
        let pasoFolder = userRootFolder(dni: dni).appendingPathComponent(paso)
        // Limpia la carpeta antes de guardar
        if FileManager.default.fileExists(atPath: pasoFolder.path) {
            let contents = try FileManager.default.contentsOfDirectory(atPath: pasoFolder.path)
            for item in contents {
                let itemURL = pasoFolder.appendingPathComponent(item)
                // Elimina todo excepto dato.txt (si quieres siempre reemplazar, elimina todo)
                try FileManager.default.removeItem(at: itemURL)
            }
        } else {
            try FileManager.default.createDirectory(at: pasoFolder, withIntermediateDirectories: true)
        }
        let fileURL = pasoFolder.appendingPathComponent("dato.txt")
        try dato.write(to: fileURL, atomically: true, encoding: .utf8)
    }
    
    // Leer todos los datos del usuario
    func leerDatosUsuario(dni: String) throws -> [String: String] {
        let root = userRootFolder(dni: dni)
        var datos: [String: String] = [:]
        let pasos = try FileManager.default.contentsOfDirectory(atPath: root.path)
        for paso in pasos {
            let pasoFolder = root.appendingPathComponent(paso)
            let fileURL = pasoFolder.appendingPathComponent("dato.txt")
            if let contenido = try? String(contentsOf: fileURL, encoding: .utf8) {
                datos[paso] = contenido
            }
        }
        return datos
    }
    
    // Eliminar todos los datos temporales del usuario
    func eliminarDatosTemporales(dni: String) throws {
        // Protección 1: DNI no vacío y numérico
        let dniTrimmed = dni.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !dniTrimmed.isEmpty else {
            print("[PROTECCIÓN] No se borra nada: DNI vacío.")
            return
        }
        guard dniTrimmed.range(of: "^\\d{6,12}$", options: .regularExpression) != nil else {
            print("[PROTECCIÓN] No se borra nada: DNI con formato inválido (", dniTrimmed, ")")
            return
        }
        // Protección 2: Ruta dentro del sandbox
        let root = userRootFolder(dni: dniTrimmed)
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        guard root.path.hasPrefix(docs.appendingPathComponent("datos_del_reporte").path) else {
            print("[PROTECCIÓN] No se borra nada: ruta fuera del sandbox (", root.path, ")")
            return
        }
        if FileManager.default.fileExists(atPath: root.path) {
            try FileManager.default.removeItem(at: root)
            print("[INFO] Carpeta de datos temporales eliminada para DNI: \(dniTrimmed)")
        } else {
            print("[INFO] No existe carpeta de datos temporales para DNI: \(dniTrimmed)")
        }
    }
    
    // Verificar si hay datos pendientes de sincronizar
    func hayDatosPendientes(dni: String) -> Bool {
        let root = userRootFolder(dni: dni)
        return FileManager.default.fileExists(atPath: root.path)
    }
    
    // Ruta al archivo de supervisores en Documents
    private var supervisoresFileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("supervisores.json")
    }

    // Copiar supervisores.json desde el bundle si no existe en Documents
    func copiarSupervisoresSiNecesario() {
        let url = supervisoresFileURL
        print("[DEBUG] Ruta destino supervisores.json:", url.path)
        print("[DEBUG] ¿Existe el archivo en destino?:", FileManager.default.fileExists(atPath: url.path))
        
        guard !FileManager.default.fileExists(atPath: url.path) else {
            print("[DEBUG] El archivo ya existe en Documents, no es necesario copiarlo")
            return
        }
        
        if let bundleURL = Bundle.main.url(forResource: "supervisores", withExtension: "json") {
            print("[DEBUG] Ruta del archivo en bundle:", bundleURL.path)
            do {
                try FileManager.default.copyItem(at: bundleURL, to: url)
                print("[DEBUG] Archivo copiado exitosamente a:", url.path)
            } catch {
                print("[DEBUG] Error copiando supervisores.json:", error)
            }
        } else {
            print("[DEBUG] No se encontró supervisores.json en el bundle")
            print("[DEBUG] Bundle paths:", Bundle.main.paths(forResourcesOfType: "json", inDirectory: nil))
        }
    }

    // Leer la lista de supervisores desde Documents
    func leerSupervisores() throws -> [String] {
        copiarSupervisoresSiNecesario()
        let url = supervisoresFileURL
        print("[DEBUG] Intentando leer supervisores desde:", url.path)
        
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("[DEBUG] El archivo no existe en Documents")
            return []
        }
        
        do {
            let data = try Data(contentsOf: url)
            print("[DEBUG] Datos leídos del archivo:", String(data: data, encoding: .utf8) ?? "No se pudo convertir a string")
            let supervisores = try JSONDecoder().decode([String].self, from: data)
            print("[DEBUG] Supervisores decodificados:", supervisores)
            return supervisores
        } catch {
            print("[DEBUG] Error leyendo supervisores:", error)
            throw error
        }
    }

    // Guardar la lista de supervisores en Documents
    func guardarSupervisores(_ supervisores: [String]) throws {
        let url = supervisoresFileURL
        let data = try JSONEncoder().encode(supervisores)
        try data.write(to: url, options: .atomic)
    }

    // Ruta al archivo de frentes en Documents
    private var frentesFileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("frentes.json")
    }

    // Copiar frentes.json desde el bundle si no existe en Documents
    func copiarFrentesSiNecesario() {
        let url = frentesFileURL
        guard !FileManager.default.fileExists(atPath: url.path) else { return }
        if let bundleURL = Bundle.main.url(forResource: "frentes", withExtension: "json") {
            do {
                try FileManager.default.copyItem(at: bundleURL, to: url)
            } catch {
                print("Error copiando frentes.json: \(error)")
            }
        } else {
            print("No se encontró frentes.json en el bundle")
        }
    }

    // Leer la lista de frentes desde Documents
    func leerFrentes() throws -> [String] {
        copiarFrentesSiNecesario()
        let url = frentesFileURL
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([String].self, from: data)
    }

    // Guardar la lista de frentes en Documents
    func guardarFrentes(_ frentes: [String]) throws {
        let url = frentesFileURL
        let data = try JSONEncoder().encode(frentes)
        try data.write(to: url, options: .atomic)
    }

    // Ruta al archivo de disciplinas en Documents
    private var disciplinasFileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("disciplinas.json")
    }

    // Copiar disciplinas.json desde el bundle si no existe en Documents
    func copiarDisciplinasSiNecesario() {
        let url = disciplinasFileURL
        print("[DEBUG] Ruta destino disciplinas.json:", url.path)
        print("[DEBUG] ¿Existe el archivo en destino?:", FileManager.default.fileExists(atPath: url.path))
        guard !FileManager.default.fileExists(atPath: url.path) else {
            print("[DEBUG] El archivo ya existe en Documents, no es necesario copiarlo")
            return
        }
        if let bundleURL = Bundle.main.url(forResource: "disciplinas", withExtension: "json") {
            print("[DEBUG] Ruta del archivo en bundle:", bundleURL.path)
            do {
                try FileManager.default.copyItem(at: bundleURL, to: url)
                print("[DEBUG] Archivo copiado exitosamente a:", url.path)
            } catch {
                print("[DEBUG] Error copiando disciplinas.json:", error)
            }
        } else {
            print("[DEBUG] No se encontró disciplinas.json en el bundle")
            print("[DEBUG] Bundle paths:", Bundle.main.paths(forResourcesOfType: "json", inDirectory: nil))
        }
    }

    // Leer la lista de disciplinas desde Documents
    func leerDisciplinas() throws -> [Disciplina] {
        copiarDisciplinasSiNecesario()
        let url = disciplinasFileURL
        print("[DEBUG] Intentando leer disciplinas desde:", url.path)
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("[DEBUG] El archivo no existe en Documents")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            print("[DEBUG] Datos leídos del archivo:", String(data: data, encoding: .utf8) ?? "No se pudo convertir a string")
            let disciplinas = try JSONDecoder().decode([Disciplina].self, from: data)
            print("[DEBUG] Disciplinas decodificadas:", disciplinas)
            return disciplinas
        } catch {
            print("[DEBUG] Error leyendo disciplinas:", error)
            throw error
        }
    }

    // Guardar la lista de disciplinas en Documents
    func guardarDisciplinas(_ disciplinas: [Disciplina]) throws {
        let url = disciplinasFileURL
        let data = try JSONEncoder().encode(disciplinas)
        try data.write(to: url, options: .atomic)
    }

    // Ruta al archivo de actividades en Documents
    private var actividadesFileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("actividades.json")
    }

    // Copiar actividades.json desde el bundle, siempre sobrescribiendo
    func copiarActividadesSiNecesario() {
        let url = actividadesFileURL
        if let bundleURL = Bundle.main.url(forResource: "actividades", withExtension: "json") {
            print("[DEBUG] Ruta del archivo en bundle:", bundleURL.path)
            do {
                if FileManager.default.fileExists(atPath: url.path) {
                    try FileManager.default.removeItem(at: url)
                    print("[DEBUG] Archivo existente eliminado en:", url.path)
                }
                try FileManager.default.copyItem(at: bundleURL, to: url)
                print("[DEBUG] Archivo copiado exitosamente a:", url.path)
            } catch {
                print("[DEBUG] Error copiando actividades.json:", error)
            }
        } else {
            print("[DEBUG] No se encontró actividades.json en el bundle")
            print("[DEBUG] Bundle paths:", Bundle.main.paths(forResourcesOfType: "json", inDirectory: nil))
        }
    }

    // Leer el diccionario de actividades desde Documents
    func leerActividades() throws -> [String: [String]] {
        copiarActividadesSiNecesario()
        let url = actividadesFileURL
        print("[DEBUG] Intentando leer actividades desde:", url.path)
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("[DEBUG] El archivo no existe en Documents")
            return [:]
        }
        do {
            let data = try Data(contentsOf: url)
            print("[DEBUG] Datos leídos del archivo:", String(data: data, encoding: .utf8) ?? "No se pudo convertir a string")
            let actividades = try JSONDecoder().decode([String: [String]].self, from: data)
            print("[DEBUG] Actividades decodificadas:", actividades)
            return actividades
        } catch {
            print("[DEBUG] Error leyendo actividades:", error)
            throw error
        }
    }

    // Guardar el diccionario de actividades en Documents
    func guardarActividades(_ actividades: [String: [String]]) throws {
        let url = actividadesFileURL
        let data = try JSONEncoder().encode(actividades)
        try data.write(to: url, options: .atomic)
    }
} 