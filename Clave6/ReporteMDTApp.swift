import SwiftUI

//@main
struct ReporteMDTApp: App {
    @StateObject private var vm = DisciplinaViewModel()

    var body: some Scene {
        WindowGroup {
            ReportesListView()
                .environmentObject(vm)
                .onAppear {
                    Task {
                        await vm.fetchFrentes()
                        await vm.fetchSupervisores()
                        await vm.fetchDisciplinas()
                        await vm.fetchReportes()
                    }
                }
        }
    }
} 
