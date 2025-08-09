import SwiftUI

struct CampoResumen: Identifiable {
    let id: Int
    let clave: String
    let titulo: String
}

let camposResumen: [CampoResumen] = [
    .init(id: 1,  clave: "01_nombre_supervisor",    titulo: "Supervisor"),
    .init(id: 2,  clave: "02_frente_trabajo",       titulo: "Frente de trabajo"),
    .init(id: 3,  clave: "03_ubicacion",            titulo: "Ubicación"),
    .init(id: 4,  clave: "04_nombre_frente",        titulo: "Cuadrilla"),
    .init(id: 5,  clave: "05_disciplina",           titulo: "Disciplina y Actividad"),
    .init(id: 6,  clave: "06_metrado",              titulo: "Metrado"),
    .init(id: 7,  clave: "07_horario",              titulo: "Horario"),
    .init(id: 8,  clave: "08_cuadrilla",            titulo: "Fotos/Videos"),
    .init(id: 9,  clave: "09_equipos",              titulo: "Equipos"),
    .init(id: 10, clave: "10_materiales",           titulo: "Materiales"),
    .init(id: 11, clave: "11_clima",                titulo: "Restricciones de clima"),
    .init(id: 12, clave: "12_recursos",             titulo: "Restricciones de recursos"),
    .init(id: 13, clave: "13_epp",                  titulo: "Restricciones de EPP"),
]

struct SummaryView: View {
    let dni: String
    @Binding var pasoActual: Int
    let onEditarCampo: (Int) -> Void

    @State private var datosUsuario: [String:String] = [:]
    @State private var toggleVerificado = false
    @State private var isEnviando = false
    @State private var alertaError: String?
    @State private var mostrarImagenGrande = false
    @State private var imagenGrande: UIImage? = nil
    @State private var mostrarAlerta = false
    @State private var mensajeAlerta = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Resumen del Reporte")
                .font(.title2).bold()
                .padding(.top)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(camposResumen, id: \ .clave) { campo in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(campo.titulo)
                                    .font(.headline)
                                if campo.clave == "08_cuadrilla" {
                                    if let valor = datosUsuario[campo.clave], !valor.isEmpty {
                                        // Intenta decodificar como JSON de archivos múltiples
                                        if let data = valor.data(using: .utf8),
                                           let archivos = try? JSONSerialization.jsonObject(with: data) as? [[String: String]] {
                                            HStack(spacing: 8) {
                                                ForEach(Array(archivos.enumerated()), id: \.offset) { idx, archivo in
                                                    if archivo["tipo"] == "foto", let base64 = archivo["base64"], let imageData = Data(base64Encoded: base64), let uiImage = UIImage(data: imageData) {
                                                        Image(uiImage: uiImage)
                                                            .resizable()
                                                            .aspectRatio(contentMode: .fill)
                                                            .frame(width: 80, height: 80)
                                                            .clipped()
                                                            .cornerRadius(8)
                                                            .onTapGesture {
                                                                imagenGrande = uiImage
                                                                mostrarImagenGrande = true
                                                            }
                                                    } else if archivo["tipo"] == "video", let urlStr = archivo["url"], let url = URL(string: urlStr) {
                                                        VStack {
                                                            Image(systemName: "video.fill")
                                                                .resizable()
                                                                .frame(width: 48, height: 36)
                                                                .foregroundColor(.blue)
                                                            Button("Ver video") {
                                                                UIApplication.shared.open(url)
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        } else {
                                            Text("Foto cargada")
                                                .foregroundColor(.secondary)
                                        }
                                        // Ahora los else if van aquí, fuera del if de archivos múltiples
                                        if valor.hasPrefix("http") {
                                            HStack {
                                                Image(systemName: "video.fill")
                                                    .resizable()
                                                    .frame(width: 32, height: 24)
                                                    .foregroundColor(.blue)
                                                Button("Ver video") {
                                                    if let url = URL(string: valor) {
                                                        UIApplication.shared.open(url)
                                                    }
                                                }
                                            }
                                        } else if let imageData = Data(base64Encoded: valor), let uiImage = UIImage(data: imageData) {
                                            Image(uiImage: uiImage)
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: 80, height: 80)
                                                .clipped()
                                                .cornerRadius(8)
                                                .onTapGesture {
                                                    imagenGrande = uiImage
                                                    mostrarImagenGrande = true
                                                }
                                        }
                                    } else {
                                        Text("Sin foto/video")
                                            .foregroundColor(.secondary)
                                    }
                                } else {
                                    Text(datosUsuario[campo.clave]?.isEmpty == false ? datosUsuario[campo.clave]! : "Sin dato")
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            Button {
                                print("Cambiando pasoActual a", campo.id)
                                onEditarCampo(campo.id)
                            } label: {
                                Image(systemName: "pencil")
                            }
                        }
                        Divider()
                    }
                }
                .padding(.horizontal)
            }

            Toggle("He verificado que todos los datos son correctos", isOn: $toggleVerificado)
                .padding(.horizontal)

            if let err = alertaError {
                Text(err)
                    .foregroundColor(.red)
                    .padding(.horizontal)
            }

            Button {
                enviarReporte()
            } label: {
                if isEnviando {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    Text("Enviar Reporte")
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .disabled(!toggleVerificado || isEnviando)
            .background(toggleVerificado ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(8)
            .padding()
            .alert(isPresented: $mostrarAlerta) {
                Alert(title: Text("Estado de Envío"), message: Text(mensajeAlerta), dismissButton: .default(Text("OK")))
            }
        }
        .onAppear {
            do {
                datosUsuario = try LocalDataService.shared.leerDatosUsuario(dni: dni)
            } catch {
                alertaError = "No se pudieron cargar los datos."
            }
        }
        .sheet(isPresented: $mostrarImagenGrande) {
            if let imagen = imagenGrande {
                VStack {
                    Image(uiImage: imagen)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding()
                    Button("Cerrar") {
                        mostrarImagenGrande = false
                    }
                    .padding()
                }
            }
        }
    }

    func enviarReporte() {
        isEnviando = true
        alertaError = nil
        var datos = datosUsuario
        datos["dni_usuario"] = dni
        // Agregar nombre y apellido separados
        let nombreCompleto = datos["nombre_usuario"] ?? ""
        let partes = nombreCompleto.split(separator: " ")
        let nombreSolo = partes.first.map(String.init) ?? ""
        let apellidoSolo = partes.dropFirst().joined(separator: " ")
        datos["nombre"] = nombreSolo
        datos["apellido"] = apellidoSolo

        // --- NUEVO: Subir fotos a Supabase antes de enviar el reporte ---
        var medios: [[String: String]] = []
        var fotos: [UIImage] = []
        var videos: [URL] = []

        if let mediosData = datos["08_cuadrilla"] {
            do {
                let archivos = try JSONSerialization.jsonObject(with: Data(mediosData.utf8)) as? [[String: String]] ?? []
                for archivo in archivos {
                    if archivo["tipo"] == "foto", let base64 = archivo["base64"], let data = Data(base64Encoded: base64), let image = UIImage(data: data) {
                        fotos.append(image)
                    } else if archivo["tipo"] == "video", let urlString = archivo["url"], let url = URL(string: urlString) {
                        videos.append(url)
                    }
                }
                datos.removeValue(forKey: "08_cuadrilla")
            } catch {
                isEnviando = false
                mensajeAlerta = "Error al procesar los medios: \(error.localizedDescription)"
                mostrarAlerta = true
                return
            }
        }

        let reportID = UUID().uuidString
        datos["reportID"] = reportID
        let group = DispatchGroup()
        var uploadError: Error? = nil
        var uploadedUrls: [String] = []
        let maxRetries = 3

        func uploadPhoto(_ photo: UIImage, retryCount: Int = 0) {
            group.enter()
            subirFotoASupabase(image: photo, reportID: reportID) { result in
                switch result {
                case .success(let url):
                    uploadedUrls.append(url)
                    medios.append(["tipo": "foto", "url": url])
                case .failure(let error):
                    if retryCount < maxRetries {
                        print("[DEBUG] Reintentando subida de foto (intento \(retryCount + 1))")
                        uploadPhoto(photo, retryCount: retryCount + 1)
                    } else {
                        print("[ERROR] Error final al subir foto después de \(maxRetries) intentos: \(error)")
                        uploadError = error
                    }
                }
                group.leave()
            }
        }

        // Subir fotos con retry
        for foto in fotos {
            uploadPhoto(foto)
        }

        // Agregar videos
        for videoUrl in videos {
            medios.append(["tipo": "video", "url": videoUrl.absoluteString])
        }

        group.notify(queue: .main) {
            if let error = uploadError {
                isEnviando = false
                mensajeAlerta = "Error al subir una foto: \(error.localizedDescription)"
                mostrarAlerta = true
                return
            }

            // Verificar que todas las fotos se subieron correctamente
            if uploadedUrls.count != fotos.count {
                isEnviando = false
                mensajeAlerta = "No se pudieron subir todas las fotos correctamente"
                mostrarAlerta = true
                return
            }

            // Ahora sí, envía el reporte y los medios juntos
            ReporteService.shared.enviarReporteCompleto(datos: datos, medios: medios) { result in
                DispatchQueue.main.async {
                    isEnviando = false
                    switch result {
                    case .success:
                        mensajeAlerta = "¡Reporte enviado correctamente!"
                        mostrarAlerta = true
                        do { try LocalDataService.shared.eliminarDatosTemporales(dni: dni) } catch {}
                    case .failure(let error):
                        mensajeAlerta = "Error al enviar el reporte: \(error.localizedDescription)"
                        mostrarAlerta = true
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SummaryView(dni: "123", pasoActual: .constant(1)) { _ in }
    }
} 