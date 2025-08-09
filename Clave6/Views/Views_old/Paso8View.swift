import SwiftUI

struct Paso8View: View {
    @Binding var fotosCuadrilla: [UIImage]
    @Binding var videosCuadrilla: [URL]
    @Binding var errorAlGuardar: String?
    @Binding var mostrarPicker: Bool
    let onGuardar: ([[String: String]]) -> Void
    let onAvanzar: () -> Void
    let onRetroceder: () -> Void
    let onMostrarPicker: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            if !fotosCuadrilla.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(fotosCuadrilla.enumerated()), id: \.offset) { idx, foto in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: foto)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 80, height: 80)
                                    .clipped()
                                    .cornerRadius(8)
                                Button(action: {
                                    fotosCuadrilla.remove(at: idx)
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.red)
                                        .background(Color.white)
                                        .clipShape(Circle())
                                }
                                .offset(x: 8, y: -8)
                            }
                        }
                    }
                }
            }
            if !videosCuadrilla.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(videosCuadrilla.enumerated()), id: \.offset) { idx, url in
                            VStack {
                                Image(systemName: "video.fill")
                                    .resizable()
                                    .frame(width: 48, height: 36)
                                    .foregroundColor(.blue)
                                Text("Video \(idx+1)")
                                    .font(.caption)
                            }
                        }
                    }
                }
            }
            Button("Seleccionar fotos/videos") {
                onMostrarPicker()
                mostrarPicker = true
            }
            .buttonStyle(.borderedProminent)
            if let error = errorAlGuardar {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text(error)
                        .foregroundColor(.red)
                        .font(.body)
                }
                .padding(.top, 8)
            }
            Button(action: {
                if fotosCuadrilla.isEmpty && videosCuadrilla.isEmpty {
                    errorAlGuardar = "Por favor, sube al menos una foto o video."
                    return
                }
                var archivos: [[String: String]] = []
                for foto in fotosCuadrilla {
                    if let data = foto.jpegData(compressionQuality: 0.3) {
                        archivos.append(["tipo": "foto", "base64": data.base64EncodedString()])
                    }
                }
                for url in videosCuadrilla {
                    archivos.append(["tipo": "video", "url": url.absoluteString])
                }
                onGuardar(archivos)
                errorAlGuardar = nil
                onAvanzar()
            }) {
                Text("Continuar")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            .disabled(fotosCuadrilla.isEmpty && videosCuadrilla.isEmpty)

            Button(action: {
                onRetroceder()
            }) {
                Text("Retroceder")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.blue)
                    .cornerRadius(8)
                    .contentShape(Rectangle())
            }
        }
        .padding()
    }
}

#Preview {
    Paso8View(
        fotosCuadrilla: .constant([]),
        videosCuadrilla: .constant([]),
        errorAlGuardar: .constant(nil),
        mostrarPicker: .constant(false),
        onGuardar: { _ in },
        onAvanzar: { },
        onRetroceder: { },
        onMostrarPicker: { }
    )
} 