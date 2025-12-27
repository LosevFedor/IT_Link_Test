import Foundation
import Network
import Combine

final class NetworkMonitor: ObservableObject {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    @Published var isConnected = true

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            print("📡 NetworkMonitor: isConnected = \(isConnected)") // ← ОБЯЗАТЕЛЬНО
            DispatchQueue.main.async {
                self?.isConnected = isConnected
            }
        }
        monitor.start(queue: queue)
    }
    
    deinit { monitor.cancel() }
}
