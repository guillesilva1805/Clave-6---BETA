//
//  InteractflowApp.swift
//  Interactflow
//
//  Created by Guillermo Silva on 2025-05-01.
//

import SwiftUI
import Foundation

// @main
struct InteractflowApp: App {
    @StateObject var disciplinaVM = DisciplinaViewModel()
    var body: some Scene {
        WindowGroup {
            LoginView()
                .environmentObject(disciplinaVM)
        }
    }
}
