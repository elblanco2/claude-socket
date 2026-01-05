import Foundation
import Combine

/// Manages the WebSocket connection, message handling, and reconnection logic.
class WebSocketService: ObservableObject {
    // MARK: - Published Properties
    @Published var connectionState: ConnectionState = .disconnected
    @Published var terminalOutput: [String] = []
    
    // MARK: - Private Properties
    private var webSocketTask: URLSessionWebSocketTask?
    private var url: URL?
    private var reconnectTimer: Timer?
    private var reconnectAttempts = 0
    
    private let jsonDecoder = JSONDecoder()
    private let jsonEncoder = JSONEncoder()

    // MARK: - Public Interface

    /// Connects to a WebSocket server with the given URL.
    /// - Parameter url: The full WebSocket URL, including the auth token.
    func connect(to url: URL) {
        // Prevent multiple connections
        guard connectionState != .connected, connectionState != .connecting else {
            return
        }
        
        self.url = url
        print("Connecting to \(url.absoluteString)...")
        
        // Invalidate any existing reconnect timer
        reconnectTimer?.invalidate()
        
        connectionState = .connecting
        
        let request = URLRequest(url: url)
        webSocketTask = URLSession.shared.webSocketTask(with: request)
        webSocketTask?.resume()
        
        listenForMessages()
    }

    /// Disconnects from the server.
    func disconnect() {
        print("Disconnecting from server.")
        reconnectTimer?.invalidate()
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        connectionState = .disconnected
    }

    /// Sends a command to the server.
    /// - Parameter command: The command string to send.
    func send(command: String) {
        // For Claude Code's multi-line prompt, we need to:
        // 1. Send the text
        // 2. Send Enter (Ctrl+M) to submit

        // Try Ctrl+M (carriage return) which is the actual Enter key
        // This should submit the prompt in Claude Code
        let lineEnding = "\r"

        let message = TerminalMessage.input(data: command + lineEnding)
        sendMessage(message)

        // Debug: print what we're sending with hex
        let hex = command.data(using: .utf8)?.map { String(format: "%02x", $0) }.joined() ?? ""
        print("📤 Sending: '\(command)' + line ending | Hex: \(hex)")
    }
    
    /// Clears the terminal output buffer.
    func clearOutput() {
        terminalOutput = []
    }

    // MARK: - Private Methods

    private func listenForMessages() {
        webSocketTask?.receive { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success(let message):
                // Set connected state on first successful message
                if self.connectionState != .connected {
                    DispatchQueue.main.async {
                        self.connectionState = .connected
                    }
                }
                self.handle(message: message)
                self.listenForMessages() // Continue listening for the next message
            case .failure(let error):
                print("WebSocket receive error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.connectionState = .error("Receive failed. \(error.localizedDescription)")
                    self.scheduleReconnect()
                }
            }
        }
    }

    private func handle(message: URLSessionWebSocketTask.Message) {
        let data: Data
        switch message {
        case .string(let string):
            data = Data(string.utf8)
        case .data(let d):
            data = d
        @unknown default:
            return
        }
        
        DispatchQueue.main.async {
            do {
                let decodedMessage = try self.jsonDecoder.decode(TerminalMessage.self, from: data)
                switch decodedMessage.type {
                case .output:
                    if let outputData = decodedMessage.data {
                        self.appendOutput(outputData)
                    }
                case .history:
                    if let historyData = decodedMessage.data {
                        self.terminalOutput = historyData.components(separatedBy: "\n")
                    }
                case .status:
                     // Handle status if needed, e.g., update UI
                     print("Received status message.")
                     self.connectionState = .connected
                     self.reconnectAttempts = 0 // Reset on successful connection
                default:
                    break // Ignore client-bound message types
                }
            } catch {
                // If JSON decoding fails, treat it as raw output
                self.appendOutput(String(data: data, encoding: .utf8) ?? "Invalid data")
            }
        }
    }
    
    private func appendOutput(_ text: String) {
        // Check if this is a full screen redraw from Claude Code or terminal
        // These patterns indicate the terminal is clearing and redrawing
        if text.contains("\u{001B}[H\u{001B}[2J") ||  // Clear screen + home
           text.contains("\u{001B}[?1049h") ||        // Alternate screen buffer (Claude Code uses this)
           text.contains("\u{001B}[H\u{001B}[K") {    // Home + clear line (common redraw pattern)
            terminalOutput = []  // Clear accumulated history
        }

        // Remove carriage returns first (PTY sends \r\n, we only want \n)
        var cleanedText = text.replacingOccurrences(of: "\r", with: "")

        // Strip ANSI escape codes early to prevent them from interfering with filtering
        // Pattern: ESC [ followed by any characters and ending with a letter
        cleanedText = cleanedText.replacingOccurrences(
            of: "\u{001B}\\[[0-9;?]*[A-Za-z]",
            with: "",
            options: .regularExpression
        )

        // Also strip other common ANSI patterns
        cleanedText = cleanedText.replacingOccurrences(
            of: "\u{001B}\\([A-Z0-9]",
            with: "",
            options: .regularExpression
        )

        // Split on newlines
        let lines = cleanedText.components(separatedBy: "\n")

        // Filter out empty lines and Claude Code internal thinking lines
        let filteredLines = lines.filter { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            // Skip empty lines
            guard !trimmed.isEmpty else { return false }

            // 1. Filter Claude Code thinking process
            if trimmed.hasPrefix("∴ Thinking") { return false }
            if trimmed.hasPrefix("∴ Thought for") { return false }
            if trimmed.contains("(ctrl+o to show thinking)") { return false }

            // Filter thinking spinner messages (multiple variants)
            if trimmed.contains("Flibbertigibbeting") { return false }
            if trimmed.contains("Wandering") { return false }
            if trimmed.contains("(esc to interrupt)") { return false }
            if trimmed.contains("(test to interr") { return false }  // Truncated version

            // 2. Filter verbose tool execution logs
            if trimmed.hasPrefix("[Tool:") { return false }
            if trimmed.hasPrefix("[Exit Code:") { return false }

            // 3. Filter progress spinners (Unicode Braille patterns)
            let spinnerChars = ["⣾", "⣽", "⣻", "⢿", "⡿", "⣟", "⣯", "⣷"]
            if spinnerChars.contains(where: { trimmed.contains($0) }) { return false }

            // 4. Filter collapsed output markers
            if trimmed.contains("(ctrl+o to expand)") { return false }
            if trimmed.contains("lines collapsed") { return false }
            if trimmed.range(of: #"\[\.\.\. \d+ more lines \.\.\.\]"#, options: .regularExpression) != nil {
                return false
            }

            // 5. Filter tmux status bar
            if trimmed.hasPrefix("[claudecode") && trimmed.contains(".lan\"") { return false }

            // 6. Filter time-stamped session names (tmux status updates)
            // Patterns: "* Family Estate App" 06:46 17-Dec-25
            //           "* sessionname" HH:MM DD-Mon-YY
            //           * sessionname HH:MM DD-Mon-YY (without quotes)
            let timestampPattern = #"\d{1,2}:\d{2}\s+\d{1,2}-(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)-\d{2}"#
            if trimmed.range(of: timestampPattern, options: .regularExpression) != nil {
                // Check if line also contains an asterisk (session marker)
                if trimmed.contains("*") {
                    return false
                }
            }

            // Also filter bare tmux status format: [session-name] HH:MM DD-Mon-YY
            if trimmed.hasPrefix("[") && trimmed.range(of: timestampPattern, options: .regularExpression) != nil {
                return false
            }

            // 7. Filter generic working messages
            if trimmed == "Working..." || trimmed == "Processing..." { return false }

            // 8. Filter repeated horizontal separator lines
            if trimmed.allSatisfy({ $0 == "─" || $0 == "━" || $0 == "═" || $0 == "-" || $0 == "=" }) && trimmed.count > 5 { return false }

            // 9. Filter UI help text
            if trimmed == "? for shortcuts" { return false }
            if trimmed.hasPrefix("? for") { return false }

            // 10. Filter empty prompt lines (just ">" with optional spaces)
            if trimmed == ">" { return false }
            if trimmed.hasPrefix(">") && trimmed.count <= 2 { return false }

            // 11. Filter lines that are only ANSI escape codes (no visible content)
            // Pattern: lines starting with escape sequences but no actual text
            if trimmed.hasPrefix("\u{001B}[") && !trimmed.contains(where: { $0.isLetter || $0.isNumber }) {
                return false
            }

            return true
        }

        terminalOutput.append(contentsOf: filteredLines)

        // Limit buffer size to prevent performance issues
        if terminalOutput.count > 2000 {
            terminalOutput.removeFirst(terminalOutput.count - 2000)
        }
    }

    private func sendMessage(_ message: TerminalMessage) {
        guard let task = webSocketTask, task.state == .running else {
            print("Cannot send message, WebSocket is not connected.")
            return
        }
        
        do {
            let data = try jsonEncoder.encode(message)
            task.send(.data(data)) { error in
                if let error = error {
                    print("Failed to send message: \(error.localizedDescription)")
                }
            }
        }
        catch {
            print("Failed to encode message: \(error.localizedDescription)")
        }
    }
    
    private func scheduleReconnect() {
        guard reconnectTimer == nil else { return }
        
        reconnectAttempts += 1
        let delay = min(pow(2.0, Double(reconnectAttempts)), 30.0) // Exponential backoff up to 30s
        
        DispatchQueue.main.async {
            self.connectionState = .error("Disconnected. Retrying in \(Int(delay))s...")
            self.reconnectTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
                guard let self = self, let url = self.url else { return }
                self.connect(to: url)
            }
        }
    }
    
    deinit {
        disconnect()
    }
}
