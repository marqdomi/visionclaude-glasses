import Foundation
import Combine

enum FrameSourceType: String, CaseIterable, Identifiable {
    case iPhone = "iPhone Camera"
    case rayBan = "Meta Ray-Ban"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .iPhone: return "camera.fill"
        case .rayBan: return "eyeglasses"
        }
    }
}

@MainActor
protocol FrameSource: AnyObject {
    var latestFrame: Data? { get }
    var isRunning: Bool { get }
    var sourceType: FrameSourceType { get }
    var connectionStatus: FrameSourceStatus { get }
    func start() throws
    func stop()
    func consumeFrame() -> Data?
}

enum FrameSourceStatus {
    case disconnected
    case connecting
    case connected
    case error(String)

    var label: String {
        switch self {
        case .disconnected: return String(localized: "Disconnected")
        case .connecting: return String(localized: "Connecting...")
        case .connected: return String(localized: "Connected")
        case .error(let msg): return String(localized: "Error: \(msg)")
        }
    }

    var isConnected: Bool {
        if case .connected = self { return true }
        return false
    }
}
