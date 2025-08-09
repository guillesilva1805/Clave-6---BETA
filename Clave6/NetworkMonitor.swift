import Foundation
import Network
import Combine

extension Notification.Name {
    static let didBecomeOnline = Notification.Name("didBecomeOnline")
}

final class NetworkMonitor: ObservableObject {
    @Published var isConnected = false
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")

    init() {
        monitor.pathUpdateHandler = { path in
            DispatchQueue.main.async {
                self.isConnected = path.status == .satisfied
                if path.status == .satisfied {
                    NotificationCenter.default.post(name: .didBecomeOnline, object: nil)
                }
            }
        }
        monitor.start(queue: queue)
    }
} 