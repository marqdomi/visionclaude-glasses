import Foundation

/// Connection settings from the dashboard's setup QR code.
///
/// The Mac's dashboard (http://localhost:18790) shows a QR of
/// `claudevision://setup?host=<LAN IP>&port=<port>&token=<token>`. Scanning it with
/// the iPhone Camera app opens this app, which fills Host, Port and Token.
struct SetupLink: Equatable {
    let host: String
    let port: Int
    let token: String

    init?(url: URL) {
        guard url.scheme?.lowercased() == "claudevision",
              url.host?.lowercased() == "setup",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        else { return nil }

        func value(_ name: String) -> String? {
            items.first(where: { $0.name == name })?.value?
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        guard let host = value("host"), Self.isValidHost(host),
              let portText = value("port"), let port = Int(portText), (1...65535).contains(port),
              let token = value("token"), Self.isValidToken(token)
        else { return nil }

        self.host = host
        self.port = port
        self.token = token
    }

    /// An IP address or host name: letters, digits, ".", "-", ":" (IPv6), at most 253 characters.
    private static func isValidHost(_ host: String) -> Bool {
        guard !host.isEmpty, host.count <= 253 else { return false }
        return host.unicodeScalars.allSatisfy { scalar in
            scalar.isASCII && (CharacterSet.alphanumerics.contains(scalar) || ".-:".unicodeScalars.contains(scalar))
        }
    }

    /// 16 to 128 characters of A-Z, a-z, 0-9, "_" and "-".
    private static func isValidToken(_ token: String) -> Bool {
        guard (16...128).contains(token.count) else { return false }
        return token.unicodeScalars.allSatisfy { scalar in
            scalar.isASCII && (CharacterSet.alphanumerics.contains(scalar) || scalar == "_" || scalar == "-")
        }
    }
}

extension Notification.Name {
    /// Posted with a `SetupLink` as the notification's `object` when the app is
    /// opened from the dashboard's setup QR code.
    static let visionClaudeSetupLink = Notification.Name("visionClaudeSetupLink")
}
