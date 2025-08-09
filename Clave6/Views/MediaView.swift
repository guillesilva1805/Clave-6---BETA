import SwiftUI

struct MediaURLsView: View {
    let reportID: String
    
    @State private var mediaUrl = ""
    @State private var mediaUrls: [String] = []
    @State private var mediaType = "foto" // "foto" o "video"
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var navigateToEquipment = false
    
    var body: some View {
        Form {
            Section(header: Text("Tipo de Multimedia")) {
                Picker("Tipo", selection: $mediaType) {
                    Text("Foto").tag("foto")
                    Text("Video").tag("video")
                }
                .pickerStyle(.segmented)
            }
            
            Section(header: Text("Agregar URL")) {
                HStack {
                    TextField("https://...", text: $mediaUrl)
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                    Button("Agregar") {
                        mediaUrls.append(mediaUrl.trimmingCharacters(in: .whitespacesAndNewlines))
                        mediaUrl = ""
                    }
                    .disabled(mediaUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            
            if !mediaUrls.isEmpty {
                Section(header: Text("URLs añadidas")) {
                    ForEach(mediaUrls, id: \.self) { url in
                        Text(url)
                    }
                }
            }
            
            if let err = errorMsg {
                Section {
                    Text(err)
                        .foregroundColor(.red)
                }
            }
            
            Section {
                Button(action: enviarMedia) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Enviar Multimedia")
                    }
                }
                .disabled(isLoading || mediaUrls.isEmpty)
            }
        }
        .navigationTitle("Multimedia")
        .navigationDestination(isPresented: $navigateToEquipment) {
            EquipmentView(reportID: reportID)
        }
    }
    
    private func enviarMedia() {
        isLoading = true
        errorMsg = nil
        APIService.shared.enviarMediaURLs(reportID: reportID, mediaUrls: mediaUrls, mediaType: mediaType) { result in
            Task { @MainActor in
                isLoading = false
                switch result {
                case .success(let resp) where resp.éxito:
                    navigateToEquipment = true
                case .success(let resp):
                    errorMsg = resp.mensaje
                case .failure(let err):
                    errorMsg = err.localizedDescription
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        MediaURLsView(reportID: "123")
    }
} 