import SwiftUI
import PhotosUI

struct MultiMediaPicker: UIViewControllerRepresentable {
    @Binding var selectedImages: [UIImage]
    @Binding var selectedVideoURLs: [URL]
    @Environment(\.presentationMode) private var presentationMode

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.selectionLimit = 0 // 0 = ilimitado
        config.filter = .any(of: [.images, .videos])
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: MultiMediaPicker
        init(_ parent: MultiMediaPicker) { self.parent = parent }
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.selectedImages = []
            parent.selectedVideoURLs = []
            let group = DispatchGroup()
            for result in results {
                if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                    group.enter()
                    result.itemProvider.loadObject(ofClass: UIImage.self) { object, _ in
                        if let image = object as? UIImage {
                            DispatchQueue.main.async {
                                self.parent.selectedImages.append(image)
                            }
                        }
                        group.leave()
                    }
                } else if result.itemProvider.hasItemConformingToTypeIdentifier("public.movie") {
                    group.enter()
                    result.itemProvider.loadFileRepresentation(forTypeIdentifier: "public.movie") { url, _ in
                        if let url = url {
                            DispatchQueue.main.async {
                                self.parent.selectedVideoURLs.append(url)
                            }
                        }
                        group.leave()
                    }
                }
            }
            group.notify(queue: .main) {
                self.parent.presentationMode.wrappedValue.dismiss()
            }
        }
    }
} 