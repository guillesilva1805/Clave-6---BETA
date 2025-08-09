import SwiftUI
import Foundation

struct Frente: Identifiable, Equatable, Codable, Hashable {
    let id: UUID
    var frentes: String
    var createdAt: String?
    var updatedAt: String?
    
    init(id: UUID, frentes: String, createdAt: String? = nil, updatedAt: String? = nil) {
        self.id = id
        self.frentes = frentes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

struct Supervisor: Identifiable, Equatable, Codable, Hashable {
    let id: UUID
    var nombreYApellido: String
    var createdAt: String?
    var updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case nombreYApellido = "nombre_y_apellido"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    init(id: UUID, nombreYApellido: String, createdAt: String? = nil, updatedAt: String? = nil) {
        self.id = id
        self.nombreYApellido = nombreYApellido
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

struct AdminHomeView: View {
    @State private var selectedTab = 0
    @State private var showingAddDisciplina = false
    @State private var showingAddActividad = false
    @State private var showingAddFrente = false
    @State private var showingAddSupervisor = false
    @State private var showLogin = false
    @State private var showLogoutAlert = false
    @State private var newDisciplina = ""
    @State private var newActividad = ""
    @State private var newFrente = ""
    @State private var newSupervisor = ""
    @State private var disciplinas: [Disciplina] = [
        {
            let disciplina = Disciplina(id: UUID(), disciplina: "MDT", createdAt: nil, updatedAt: nil)
            return Disciplina(id: disciplina.id, disciplina: disciplina.disciplina, createdAt: disciplina.createdAt, updatedAt: disciplina.updatedAt)
        }(),
        {
            let disciplina = Disciplina(id: UUID(), disciplina: "Topografía", createdAt: nil, updatedAt: nil)
            return Disciplina(id: disciplina.id, disciplina: disciplina.disciplina, createdAt: disciplina.createdAt, updatedAt: disciplina.updatedAt)
        }(),
        {
            let disciplina = Disciplina(id: UUID(), disciplina: "Civil", createdAt: nil, updatedAt: nil)
            return Disciplina(id: disciplina.id, disciplina: disciplina.disciplina, createdAt: disciplina.createdAt, updatedAt: disciplina.updatedAt)
        }()
    ]
    @State private var actividades: [String] = []
    @State private var frentes: [Frente] = []
    @State private var supervisores: [Supervisor] = []
    @State private var selectedDisciplina: String?
    @State private var selectedActividad: String?
    @State private var selectedFrente: Frente?
    @State private var selectedSupervisor: Supervisor?
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                Spacer()
                Text("Panel de Gerente")
                    .font(.largeTitle)
                    .bold()
                    .padding(.bottom, 32)
                Button(action: { showingAddFrente = true }) {
                    Text("Editar Listas")
                        .font(.title2)
                        .bold()
                        .frame(maxWidth: .infinity)
                        .frame(height: 80)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                        .padding(.horizontal, 32)
                }
                .navigationDestination(isPresented: $showingAddFrente) {
                    EditListsView()
                }
                Button(action: { showingAddSupervisor = true }) {
                    Text("Editar Correos")
                        .font(.title2)
                        .bold()
                        .frame(maxWidth: .infinity)
                        .frame(height: 80)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                        .padding(.horizontal, 32)
                }
                .sheet(isPresented: $showingAddSupervisor) {
                    EditarCorreosView(isPresented: $showingAddSupervisor)
                }
                Spacer()
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showLogoutAlert = true }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Cerrar sesión")
                        }
                    }
                }
            }
            .alert("¿Estás seguro que quieres cerrar sesión?", isPresented: $showLogoutAlert) {
                Button("Sí", role: .destructive) {
                    UserDefaults.standard.removeObject(forKey: "dniGerente")
                    showLogin = true
                }
                Button("No", role: .cancel) { }
            }
            .sheet(isPresented: $showLogin) {
                LoginView()
            }
        }
    }
}

struct EditListsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var vm: DisciplinaViewModel
    @StateObject private var supervisoresVM = SupervisoresViewModel()
    @State private var seleccion: ListaAEditar? = nil
    @State private var nuevoSupervisor = ""
    @State private var nuevoFrente = ""
    @State private var nuevaDisciplina = ""
    @State private var nuevaActividad = ""
    @State private var editandoSupervisor: Int? = nil
    @State private var editandoFrente: Int? = nil
    @State private var editandoDisciplina: UUID? = nil
    @State private var editandoActividad: (disciplinaID: UUID, actividadID: UUID)? = nil
    @State private var textoEdicion = ""
    @State private var selectedDisciplinaID: UUID? = nil
    @State private var nuevasActividades: [UUID: String] = [:]
    @State private var expandedDisciplinaID: UUID? = nil
    @State private var showLogoutAlert = false
    @State private var showLogin = false

    enum ListaAEditar { case supervisores, frentes, disciplinas }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if seleccion == nil {
                    Text("Selecciona la lista que quieres modificar:")
                        .font(.headline)
                        .padding(.top, 32)
                    Button(action: { seleccion = .supervisores }) {
                        Text("Editar Supervisores")
                            .font(.title2).bold()
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .padding(.horizontal, 32)
                    }
                    Button(action: { seleccion = .frentes }) {
                        Text("Editar Frentes de Trabajo")
                            .font(.title2).bold()
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .padding(.horizontal, 32)
                    }
                    Spacer()
                    Button(action: { showLogoutAlert = true }) {
                        Text("Cerrar sesión")
                            .font(.title2).bold()
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .padding(.horizontal, 32)
                    }
                } else {
                    HStack {
                        Button(action: { seleccion = nil }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Volver")
                            }
                        }
                        .padding(.leading)
                        Spacer()
                    }
                    .padding(.top, 8)
                    if seleccion == .supervisores {
                        supervisoresSection
                    } else if seleccion == .frentes {
                        frentesSection
                    }
                }
                Spacer()
            }
            .padding()
            .navigationTitle("Editar Listas")
            .navigationBarBackButtonHidden(true)
            .onAppear {
                Task { await supervisoresVM.fetchSupervisores() }
                Task { await vm.fetchFrentes() }
                Task { await vm.fetchDisciplinas() }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    for disciplina in vm.disciplinas {
                        Task { await vm.fetchActividades(for: disciplina.id) }
                    }
                }
            }
            .onChange(of: vm.disciplinas) { _, _ in
                for disciplina in vm.disciplinas {
                    Task { await vm.fetchActividades(for: disciplina.id) }
                }
            }
            .alert("¿Estás seguro que quieres cerrar sesión?", isPresented: $showLogoutAlert) {
                Button("Sí", role: .destructive) {
                    UserDefaults.standard.removeObject(forKey: "dniGerente")
                    showLogin = true
                }
                Button("No", role: .cancel) { }
            }
            .fullScreenCover(isPresented: $showLogin) {
                LoginView()
            }
        }
    }
    
    private var supervisoresSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("SUPERVISORES")
                .font(.title2)
                .bold()
                .padding(.bottom, 8)
            if supervisoresVM.isLoading {
                ProgressView("Cargando supervisores...")
                    .padding(.vertical)
            }
            if let error = supervisoresVM.errorMsg {
                Text(error)
                    .foregroundColor(.red)
                    .padding(.bottom, 8)
            }
            ForEach(Array(supervisoresVM.supervisores.enumerated()), id: \.0) { (idx, sup) in
                HStack {
                    Text(sup.nombreYApellido)
                    Spacer()
                    Button {
                        editandoSupervisor = idx
                        textoEdicion = sup.nombreYApellido
                    } label: {
                        Image(systemName: "pencil").foregroundColor(.orange)
                    }.buttonStyle(PlainButtonStyle())
                    Button {
                        Task { await supervisoresVM.deleteSupervisor(id: sup.id) }
                        if editandoSupervisor == idx {
                            editandoSupervisor = nil
                            textoEdicion = ""
                        }
                    } label: {
                        Image(systemName: "trash").foregroundColor(.red)
                    }.buttonStyle(PlainButtonStyle())
                }
                .padding(.vertical, 8)
                Divider()
            }
            HStack {
                TextField("Nuevo supervisor", text: $nuevoSupervisor)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        let nombreLimpio = nuevoSupervisor.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !nombreLimpio.isEmpty {
                            let nombreParaEnviar = nuevoSupervisor
                            Task {
                                await supervisoresVM.addSupervisor(nombre: nombreParaEnviar)
                            }
                            nuevoSupervisor = ""
                        }
                    }
                Button {
                    let nombreLimpio = nuevoSupervisor.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !nombreLimpio.isEmpty {
                        let nombreParaEnviar = nuevoSupervisor
                        Task {
                            await supervisoresVM.addSupervisor(nombre: nombreParaEnviar)
                        }
                        nuevoSupervisor = ""
                    }
                } label: {
                    Image(systemName: "plus.circle.fill").foregroundColor(.blue).font(.title2)
                }.buttonStyle(PlainButtonStyle())
                .disabled(nuevoSupervisor.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.vertical, 8)
            if let idx = editandoSupervisor, idx < supervisoresVM.supervisores.count {
                HStack {
                    TextField("Editar supervisor", text: $textoEdicion)
                        .textFieldStyle(.roundedBorder)
                    Button("Guardar") {
                        if idx < supervisoresVM.supervisores.count {
                            var supervisorEditado = supervisoresVM.supervisores[idx]
                            supervisorEditado.nombreYApellido = textoEdicion
                            Task { await supervisoresVM.updateSupervisor(supervisor: supervisorEditado) }
                            editandoSupervisor = nil
                        }
                    }.buttonStyle(PlainButtonStyle())
                    Button("Cancelar") { editandoSupervisor = nil }.buttonStyle(PlainButtonStyle())
                }
                .padding(.vertical, 8)
            }
        }
        .background(Color.white)
        .cornerRadius(12)
    }
    
    private var frentesSection: some View {
        Section(header: Text("Frentes de Trabajo").font(.title2).bold()) {
            ForEach(Array(vm.frentes.enumerated()), id: \.1.id) { (idx, frente) in
                HStack {
                    Text("Frente: \(frente.frentes)")
                    Spacer()
                    Button {
                        editandoFrente = idx
                        textoEdicion = frente.frentes
                    } label: {
                        Image(systemName: "pencil").foregroundColor(.orange)
                    }
                    Button {
                        Task { await vm.deleteFrente(id: frente.id) }
                        if editandoFrente == idx {
                            editandoFrente = nil
                            textoEdicion = ""
                        }
                    } label: {
                        Image(systemName: "trash").foregroundColor(.red)
                    }
                }
            }
            HStack {
                TextField("Nuevo frente", text: $nuevoFrente)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        let nombreLimpio = nuevoFrente.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !nombreLimpio.isEmpty {
                            let nombreParaEnviar = nuevoFrente
                            Task { await vm.addFrente(nombre: nombreParaEnviar) }
                            nuevoFrente = ""
                        }
                    }
                Button {
                    let nombreLimpio = nuevoFrente.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !nombreLimpio.isEmpty {
                        let nombreParaEnviar = nuevoFrente
                        Task { await vm.addFrente(nombre: nombreParaEnviar) }
                        nuevoFrente = ""
                    }
                } label: {
                    Image(systemName: "plus.circle.fill").foregroundColor(.blue).font(.title2)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(nuevoFrente.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            if let idx = editandoFrente, idx < vm.frentes.count {
                HStack {
                    TextField("Editar frente", text: $textoEdicion)
                        .textFieldStyle(.roundedBorder)
                    Button("Guardar") {
                        if idx < vm.frentes.count {
                            var frenteEditado = vm.frentes[idx]
                            frenteEditado.frentes = textoEdicion
                            Task { await vm.updateFrente(frente: frenteEditado) }
                            editandoFrente = nil
                        }
                    }
                    Button("Cancelar") { editandoFrente = nil }
                }
            }
        }
    }
}

struct Actividad: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var disciplinaId: UUID
    var nombre: String
    var createdAt: String?
    var updatedAt: String?
}

struct Disciplina: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var disciplina: String
    var createdAt: String?
    var updatedAt: String?
}

#Preview {
    AdminHomeView()
        .environmentObject(DisciplinaViewModel())
}

#Preview {
    EditListsView()
        .environmentObject(DisciplinaViewModel())
} 
