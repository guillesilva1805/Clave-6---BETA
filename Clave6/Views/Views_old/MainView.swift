import SwiftUI
import AVKit
import Supabase

// MARK: - Main View
// Esta es la vista principal de la aplicación que maneja el formulario de reportes
// Incluye la lógica para todos los pasos del formulario y la gestión de datos

struct PasoFormulario {
    let id: Int
    let titulo: String
    let placeholder: String
    let carpeta: String
}

let pasos: [PasoFormulario] = [
    PasoFormulario(id: 1, titulo: "SELECCIONA SUPERVISOR", placeholder: "Selecciona un supervisor", carpeta: "01_nombre_supervisor"),
    PasoFormulario(id: 2, titulo: "INGRESA FRENTE DE TRABAJO", placeholder: "Selecciona un frente de trabajo", carpeta: "02_frente_trabajo"),
    PasoFormulario(id: 3, titulo: "Escribe la Ubicación Específica del Trabajo", placeholder: "Selecciona una ubicación", carpeta: "03_ubicacion"),
    PasoFormulario(id: 4, titulo: "Cargar datos de la cuadrilla", placeholder: "Cargar datos de la cuadrilla", carpeta: "04_nombre_frente"),
    PasoFormulario(id: 5, titulo: "Disciplina y Actividad", placeholder: "Selecciona disciplina y actividad", carpeta: "05_disciplina"),
    PasoFormulario(id: 6, titulo: "Cargar Metrado", placeholder: "Cargar Metrado", carpeta: "06_metrado"),
    PasoFormulario(id: 7, titulo: "Horario", placeholder: "Horario", carpeta: "07_horario"),
    PasoFormulario(id: 8, titulo: "Cargar foto/video", placeholder: "Cargar foto/video", carpeta: "08_cuadrilla"),
    PasoFormulario(id: 9, titulo: "Ingresa Equipos Utilizados", placeholder: "Equipos", carpeta: "09_equipos"),
    PasoFormulario(id: 10, titulo: "Ingresa Materiales Utilizados", placeholder: "Materiales", carpeta: "10_materiales"),
    PasoFormulario(id: 11, titulo: "Restricciones de Clima", placeholder: "Restricciones de clima", carpeta: "11_clima"),
    PasoFormulario(id: 12, titulo: "Restricciones de Recursos", placeholder: "Restricciones de recursos", carpeta: "12_recursos"),
    PasoFormulario(id: 13, titulo: "Restricciones de EPP", placeholder: "Restricciones de EPP", carpeta: "13_epp")
]

let totalPasos = 14

struct MainView: View {
    let dni: String
    let nombre: String
    @EnvironmentObject var vm: DisciplinaViewModel
    @State private var pasoActual: Int = 1
    @State private var input: String = ""
    @State private var errorAlGuardar: String? = nil
    @State private var mostrandoExito = false
    @State private var mensajeExito = ""
    @State private var showProfile = false
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSupervisor: String = ""
    @State private var selectedFrente: UUID? = nil
    @State private var selectedUbicacion: String = ""
    @State private var customUbicacion: String = ""
    @State private var customFrente: String = ""
    @State private var customMetrado: String = ""
    @State private var customHora: String = ""
    @State private var horaInicio: Date = Date()
    @State private var horaFin: Date = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
    @State private var customEquipos: String = ""
    @State private var customMateriales: String = ""
    @State private var customClima: String = ""
    @State private var customRecursos: String = ""
    @State private var customEPP: String = ""
    @State private var customObservaciones: String = ""
    private let opcionesUbicacion = [
        "Zona A", "Zona B", "Zona C", "Zona D", "Zona E", "Otra…"
    ]
    
    @State private var fotosCuadrilla: [UIImage] = []
    @State private var videosCuadrilla: [URL] = []
    @State private var mediaTypeCuadrilla: ImagePicker.MediaType? = nil
    @State private var mostrarPicker = false
    @State private var mostrarCamara = false
    @State private var mostrarResumen = false
    @State private var toggleVerificado = false
    @State private var enviando = false
    @State private var mostrarAlerta = false
    @State private var mensajeAlerta = ""
    @State private var exitoEnvio = false
    @State private var datosUsuario: [String: String] = [:]
    @State private var mostrarAlertaCerrarSesion = false
    @State private var navegarALogin = false
    @State private var selectedDisciplina: Disciplina? = nil
    @State private var selectedActividad: Actividad? = nil
    @State private var isEnviando = false
    @State private var tareasEnCurso: [URLSessionDataTask] = []
    @State private var mostrarResumenFinal = false
    @State private var mostrandoResumenSummaryView = false
    private let requiredFields = ["01_nombre_supervisor", "02_frente_trabajo", "03_ubicacion", "04_nombre_frente", "05_disciplina", "06_metrado", "07_horario"]
    
    var body: some View {
        print("Renderizando MainView, pasoActual:", pasoActual)
        return NavigationStack {
            VStack(alignment: .leading) {
                headerBar
                HStack(alignment: .top) {
                    stepSidebar
                    mainContent
                }
            }
            .navigationBarBackButtonHidden(true)
            .sheet(isPresented: $mostrarPicker) {
                MultiMediaPicker(selectedImages: $fotosCuadrilla, selectedVideoURLs: $videosCuadrilla)
            }
            .onChange(of: pasoActual) { _, newValue in
                sincronizarEstadosConLocal()
                Task {
                    await vm.fetchFrentes()
                    await vm.fetchSupervisores()
                    await vm.fetchDisciplinas()
                }
            }
            .navigationDestination(isPresented: $navegarALogin) {
                LoginView()
                    .navigationBarBackButtonHidden(true)
            }
        }
    }
    
    private var headerBar: some View {
        HStack {
            Spacer()
            Button(action: {
                mostrarAlertaCerrarSesion = true
            }) {
                Text("CERRAR SESIÓN")
                    .font(.headline)
                    .foregroundColor(.red)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.red, lineWidth: 1)
                    )
            }
            .alert("¿Estás seguro que quieres cerrar sesión?", isPresented: $mostrarAlertaCerrarSesion) {
                Button("Cancelar", role: .cancel) {}
                Button("Cerrar sesión", role: .destructive) {
                    cerrarSesion()
                }
            } message: {
                Text("Perderás el progreso no guardado.")
            }
        }
        .padding(.top)
        .padding(.bottom, 10)
    }
    
    private var stepSidebar: some View {
                VStack(alignment: .center, spacing: 0) {
                    ForEach(1...totalPasos, id: \.self) { i in
                        ZStack {
                            if i != 1 {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.5))
                                    .frame(width: 4, height: 16)
                                    .offset(y: -24)
                            }
                            Text("\(i)")
                                .font(.title2)
                                .bold()
                                .frame(width: 32, height: 32)
                                .background(
                                    Circle()
                                        .stroke(i == pasoActual ? Color.blue : Color.gray, lineWidth: 2)
                                        .background(i == pasoActual ? Circle().fill(Color.blue.opacity(0.2)) : nil)
                                )
                                .foregroundColor(i == pasoActual ? .blue : .primary)
                            if i != totalPasos {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.5))
                                    .frame(width: 4, height: 16)
                                    .offset(y: 24)
                            }
                        }
                        .frame(height: 48)
                    }
        }
                }
    
    private var mainContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            if mostrandoResumenSummaryView {
                SummaryView(dni: dni, pasoActual: $pasoActual, onEditarCampo: { campoId in
                    mostrandoResumenSummaryView = false
                    mostrarResumenFinal = false
                    pasoActual = campoId
                })
            } else if mostrarResumenFinal {
                VStack(spacing: 32) {
                    Image(systemName: "checkmark.seal.fill")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.green)
                    Text("¡Reporte enviado con éxito!")
                        .font(.title)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    Button(action: {
                        // Reiniciar el formulario o volver al inicio
                        pasoActual = 1
                        mostrarResumenFinal = false
                        mostrandoResumenSummaryView = false
                        selectedSupervisor = ""
                        selectedFrente = nil
                        selectedUbicacion = ""
                        customUbicacion = ""
                        customFrente = ""
                        customMetrado = ""
                        customHora = ""
                        horaInicio = Date()
                        horaFin = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
                        customEquipos = ""
                        customMateriales = ""
                        customClima = ""
                        customRecursos = ""
                        customEPP = ""
                        customObservaciones = ""
                        errorAlGuardar = nil
                        fotosCuadrilla = []
                        videosCuadrilla = []
                        selectedDisciplina = nil
                        selectedActividad = nil
                        // ... cualquier otro estado relevante
                    }) {
                        Text("Volver al inicio")
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                Text("Hola, \(nombre)")
                    .font(.system(size: 32, weight: .bold))
                    .padding(.bottom, 8)
                if pasoActual <= pasos.count {
                    let paso = pasos[pasoActual - 1]
                    if pasoActual != 5 && pasoActual != 1 {
                        Text(paso.titulo)
                            .font(.title3)
                            .fontWeight(.medium)
                    }
                    if pasoActual == 1 {
                        Paso1View(
                            selectedSupervisor: $selectedSupervisor,
                            errorAlGuardar: $errorAlGuardar,
                            supervisores: vm.supervisores,
                            onGuardar: { supervisor in
                                do {
                                    try LocalDataService.shared.guardarDato(supervisor, paso: "01_nombre_supervisor", dni: dni)
                                    print("[DEBUG] Guardado en 01_nombre_supervisor para dni \(dni):", supervisor)
                                } catch {
                                    print("[DEBUG] Error al guardar en 01_nombre_supervisor para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            }
                        )
                        .onAppear {
                            Task { await vm.fetchSupervisores() }
                        }
                    } else if pasoActual == 2 {
                        Paso2View(
                            selectedFrente: $selectedFrente,
                            errorAlGuardar: $errorAlGuardar,
                            frentes: vm.frentes,
                            onGuardar: { frente, completion in
                                isEnviando = true
                                DispatchQueue.global().async {
                                    do {
                                        try LocalDataService.shared.guardarDato(frente.frentes, paso: "02_frente_trabajo", dni: dni)
                                        print("[DEBUG] Guardado en 02_frente_trabajo para dni \(dni):", frente.frentes)
                                        DispatchQueue.main.async {
                                            isEnviando = false
                                            completion()
                                        }
                                    } catch {
                                        print("[DEBUG] Error al guardar en 02_frente_trabajo para dni \(dni):", error)
                                        DispatchQueue.main.async {
                                            errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                            isEnviando = false
                                        }
                                    }
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            },
                            isLoading: $isEnviando
                        )
                    } else if pasoActual == 3 {
                        Paso3View(
                            customUbicacion: $customUbicacion,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { ubicacion in
                                do {
                                    try LocalDataService.shared.guardarDato(ubicacion, paso: "03_ubicacion", dni: dni)
                                    print("[DEBUG] Guardado en 03_ubicacion para dni \(dni):", ubicacion)
                                } catch {
                                    print("[DEBUG] Error al guardar en 03_ubicacion para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 4 {
                        Paso4View(
                            customFrente: $customFrente,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { frente in
                                do {
                                    try LocalDataService.shared.guardarDato(frente, paso: "04_nombre_frente", dni: dni)
                                    print("[DEBUG] Guardado en 04_nombre_frente para dni \(dni):", frente)
                                } catch {
                                    print("[DEBUG] Error al guardar en 04_nombre_frente para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 5 {
                        ActivitiesView(
                            reportID: dni,
                            disciplina: "",
                            onGuardar: { disciplina, actividad in
                                // Guarda la selección en el estado principal
                                self.selectedDisciplina = Disciplina(id: UUID(), disciplina: disciplina)
                                self.selectedActividad = Actividad(id: UUID(), disciplinaId: UUID(), nombre: actividad, createdAt: nil, updatedAt: nil)
                                do {
                                    try LocalDataService.shared.guardarDato("\(disciplina) - \(actividad)", paso: "05_disciplina", dni: dni)
                                    print("[DEBUG] Guardado en 05_disciplina para dni \(dni):", "\(disciplina) - \(actividad)")
                                } catch {
                                    print("[DEBUG] Error al guardar en 05_disciplina para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 6 {
                        Paso6View(
                            customMetrado: $customMetrado,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { metrado in
                                do {
                                    try LocalDataService.shared.guardarDato(metrado, paso: "06_metrado", dni: dni)
                                    print("[DEBUG] Guardado en 06_metrado para dni \(dni):", metrado)
                                } catch {
                                    print("[DEBUG] Error al guardar en 06_metrado para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 7 {
                        Paso7View(
                            horaInicio: $horaInicio,
                            horaFin: $horaFin,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { valor in
                                do {
                                    try LocalDataService.shared.guardarDato(valor, paso: "07_horario", dni: dni)
                                    print("[DEBUG] Guardado en 07_horario para dni \(dni):", valor)
                                } catch {
                                    print("[DEBUG] Error al guardar en 07_horario para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                pasoActual += 1
                                input = ""
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 8 {
                        Paso8View(
                            fotosCuadrilla: $fotosCuadrilla,
                            videosCuadrilla: $videosCuadrilla,
                            errorAlGuardar: $errorAlGuardar,
                            mostrarPicker: $mostrarPicker,
                            onGuardar: { archivos in
                                if let jsonData = try? JSONSerialization.data(withJSONObject: archivos), let jsonString = String(data: jsonData, encoding: .utf8) {
                                    try? LocalDataService.shared.guardarDato(jsonString, paso: "08_cuadrilla", dni: dni)
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            },
                            onMostrarPicker: {
                                print("Intentando mostrar picker desde Paso8View")
                            }
                        )
                    } else if pasoActual == 9 {
                        Paso9View(
                            customEquipos: $customEquipos,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { equipos in
                                do {
                                    try LocalDataService.shared.guardarDato(equipos, paso: "09_equipos", dni: dni)
                                    print("[DEBUG] Guardado en 09_equipos para dni \(dni):", equipos)
                                } catch {
                                    print("[DEBUG] Error al guardar en 09_equipos para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 10 {
                        Paso10View(
                            customMateriales: $customMateriales,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { materiales in
                                do {
                                    try LocalDataService.shared.guardarDato(materiales, paso: "10_materiales", dni: dni)
                                    print("[DEBUG] Guardado en 10_materiales para dni \(dni):", materiales)
                                } catch {
                                    print("[DEBUG] Error al guardar en 10_materiales para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 11 {
                        Paso11View(
                            customClima: $customClima,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { clima in
                                do {
                                    try LocalDataService.shared.guardarDato(clima, paso: "11_clima", dni: dni)
                                    print("[DEBUG] Guardado en 11_clima para dni \(dni):", clima)
                                } catch {
                                    print("[DEBUG] Error al guardar en 11_clima para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 12 {
                        Paso12View(
                            customRecursos: $customRecursos,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { recursos in
                                do {
                                    try LocalDataService.shared.guardarDato(recursos, paso: "12_recursos", dni: dni)
                                    print("[DEBUG] Guardado en 12_recursos para dni \(dni):", recursos)
                                } catch {
                                    print("[DEBUG] Error al guardar en 12_recursos para dni \(dni):", error)
                                    errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                }
                            },
                            onAvanzar: {
                                if pasoActual < totalPasos {
                                    pasoActual += 1
                                    input = ""
                                }
                            },
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    } else if pasoActual == 13 {
                        Paso13View(
                            customEPP: $customEPP,
                            errorAlGuardar: $errorAlGuardar,
                            onGuardar: { epp in
                                do {
                                    try LocalDataService.shared.guardarDato(epp, paso: "13_epp", dni: dni)
                                    print("[DEBUG] Guardado en 13_epp para dni \(dni):", epp)
                                    print("Antes de cambiar mostrarResumenFinal:", mostrarResumenFinal)
                                    DispatchQueue.main.async {
                                        mostrarResumenFinal = true
                                        mostrandoResumenSummaryView = true
                                        print("Después de cambiar mostrarResumenFinal:", mostrarResumenFinal)
                                    }
                                } catch {
                                    print("[DEBUG] Error al guardar en 13_epp para dni \(dni):", error)
                                    DispatchQueue.main.async {
                                        errorAlGuardar = "Hubo un error al guardar el dato. Por favor, inténtalo de nuevo."
                                    }
                                }
                            },
                            onAvanzar: {},
                            onRetroceder: {
                                if pasoActual > 1 { pasoActual -= 1 }
                            }
                        )
                    }
                }
            }
        }
        .padding(.leading, 32)
    }
    
    func cerrarSesion() {
        // 1. Borrar credenciales y estado
        UserDefaults.standard.removeObject(forKey: "dniEmpleado")
        UserDefaults.standard.synchronize()
        // 2. Eliminar datos temporales
        do {
            try LocalDataService.shared.eliminarDatosTemporales(dni: dni)
        } catch {
            print("Error al eliminar datos temporales: \(error)")
        }
        // 3. Limpiar estado local
        selectedSupervisor = ""
        pasoActual = 1
        // 4. Navegar a login
        navegarALogin = true
    }
    
    private func sincronizarEstadosConLocal() {
        guard let datos = try? LocalDataService.shared.leerDatosUsuario(dni: dni) else { return }
        selectedSupervisor = datos["01_nombre_supervisor"] ?? ""
        customFrente = datos["04_nombre_frente"] ?? ""
        customUbicacion = datos["03_ubicacion"] ?? ""
        customMetrado = datos["06_metrado"] ?? ""
        customEquipos = datos["09_equipos"] ?? ""
        customMateriales = datos["10_materiales"] ?? ""
        customClima = datos["11_clima"] ?? ""
        customRecursos = datos["12_recursos"] ?? ""
        customEPP = datos["13_epp"] ?? ""
        // Puedes agregar más campos según sea necesario
    }
}

#Preview {
    NavigationStack {
        MainView(dni: "70297350", nombre: "Guillermo Silva")
            .environmentObject(DisciplinaViewModel())
    }
} 

