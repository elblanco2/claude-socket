import Foundation

/// Represents the structure of messages sent over the WebSocket.
/// These structures must match the JSON format expected by the server.
struct TerminalMessage: Codable {
    let type: MessageType
    let data: String?
    let cols: Int?
    let rows: Int?

    enum MessageType: String, Codable {
        // Client -> Server
        case input
        case resize

        // Server -> Client
        case output
        case history
        case status
    }
    
    // Convenience initializer for client-to-server messages
    static func input(data: String) -> TerminalMessage {
        return TerminalMessage(type: .input, data: data, cols: nil, rows: nil)
    }
    
    static func resize(cols: Int, rows: Int) -> TerminalMessage {
        return TerminalMessage(type: .resize, data: nil, cols: cols, rows: rows)
    }
}

/// Represents a status message received from the server.
struct StatusPayload: Codable {
    let connected: Bool
    let session: String
}
