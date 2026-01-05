import SwiftUI

struct ContentView: View {
    @StateObject private var webSocketService = WebSocketService()
    @StateObject private var settings = AppSettings()
    @StateObject private var commandHistory = CommandHistory()
    @StateObject private var discovery = BonjourDiscovery()
    @StateObject private var connectionManager = ConnectionManager()

    @State private var inputText: String = ""
    @State private var isSettingsOpen: Bool = false
    @State private var showingSavedConnections: Bool = false
    @State private var showingShareSheet: Bool = false
    @State private var exportedText: String = ""
    @State private var showingEmptyExportAlert: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView

            // Terminal Output
            TerminalOutputView(
                output: webSocketService.terminalOutput,
                fontSize: CGFloat(settings.fontSize)
            )

            // Input Area
            InputAreaView(
                text: $inputText,
                onSend: sendCommand,
                onHistoryPrevious: showPreviousCommand,
                onHistoryNext: showNextCommand,
                onSendCommand: sendSpecialCommand,
                onExportOutput: exportOutput
            )
        }
        .background(Color(red: 0.1, green: 0.1, blue: 0.1).edgesIgnoringSafeArea(.all))
        .onAppear(perform: initialConnect)
        .onChange(of: settings.keepScreenAwake) { _, newValue in
            UIApplication.shared.isIdleTimerDisabled = newValue
        }
        .sheet(isPresented: $isSettingsOpen) {
            SettingsView(
                settings: settings,
                discovery: discovery,
                connectionManager: connectionManager,
                onSave: handleSettingsSave
            )
        }
        .sheet(isPresented: $showingSavedConnections) {
            SavedConnectionsView(
                connectionManager: connectionManager,
                selectedConnection: Binding(
                    get: { nil },
                    set: { connection in
                        if let conn = connection {
                            loadConnection(conn)
                        }
                    }
                )
            )
        }
        .sheet(isPresented: $showingShareSheet) {
            if let url = saveOutputToFile(exportedText) {
                ActivityView(activityItems: [url])
            }
        }
        .alert("No Output to Export", isPresented: $showingEmptyExportAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The terminal output is empty. Try sending a command first, then export the output.")
        }
    }

    // MARK: - Subviews

    private var headerView: some View {
        HStack {
            ConnectionStatusView(state: webSocketService.connectionState)
            Spacer()
            // Line counter for debugging
            Text("\(webSocketService.terminalOutput.count) lines")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Button(action: { showingSavedConnections = true }) {
                Image(systemName: "folder.fill")
                    .font(.title2)
            }
            Button(action: { isSettingsOpen = true }) {
                Image(systemName: "gear")
                    .font(.title2)
            }
        }
        .padding()
        .background(Color(.systemGray5))
    }

    // MARK: - Actions

    private func initialConnect() {
        // Use last connected server if available, otherwise wait for user input
        if !settings.lastConnectedServer.isEmpty {
            settings.serverUrl = settings.lastConnectedServer
        }
        
        if let url = settings.webSocketUrl {
            webSocketService.connect(to: url)
        } else {
            // If no URL is set, open settings automatically for the user
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isSettingsOpen = true
            }
        }
    }

    private func sendCommand() {
        let trimmedInput = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedInput.isEmpty else { return }
        
        webSocketService.send(command: trimmedInput)
        commandHistory.add(trimmedInput)
        inputText = ""
        commandHistory.reset()
    }

    private func showPreviousCommand() {
        if let previous = commandHistory.previous() {
            inputText = previous
        }
    }

    private func showNextCommand() {
        if let next = commandHistory.next() {
            inputText = next
        }
    }

    private func sendSpecialCommand(_ command: String) {
        // Send special commands directly without adding to history
        webSocketService.send(command: command)
    }

    private func exportOutput() {
        // Check if there's any output to export
        guard !webSocketService.terminalOutput.isEmpty else {
            showingEmptyExportAlert = true
            return
        }

        // Join all terminal output into a single text file
        exportedText = webSocketService.terminalOutput.joined(separator: "\n")

        // Add some debug info at the top
        let debugInfo = """
        Terminal Output Export
        Generated: \(Date())
        Lines: \(webSocketService.terminalOutput.count)
        Connection: \(webSocketService.connectionState)

        ═══════════════════════════════════════════════════════════

        """

        exportedText = debugInfo + exportedText
        showingShareSheet = true
    }

    private func saveOutputToFile(_ text: String) -> URL? {
        let fileName = "terminal-output-\(Date().timeIntervalSince1970).txt"
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            try text.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("Error saving file: \(error)")
            return nil
        }
    }

    private func handleSettingsSave() {
        // Disconnect and reconnect with new settings
        webSocketService.disconnect()

        // Save the last successfully used URL
        if let url = settings.webSocketUrl {
            settings.lastConnectedServer = settings.serverUrl
            // A short delay allows the disconnect to complete before reconnecting
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                webSocketService.connect(to: url)
            }
        }
    }

    private func loadConnection(_ connection: SavedConnection) {
        settings.serverUrl = connection.serverUrl
        settings.authToken = connection.authToken
        handleSettingsSave()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .preferredColorScheme(.dark)
    }
}

// MARK: - Activity View for Share Sheet

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
