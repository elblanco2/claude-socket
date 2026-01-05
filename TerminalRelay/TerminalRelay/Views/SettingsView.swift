import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var discovery: BonjourDiscovery
    @ObservedObject var connectionManager: ConnectionManager

    @Environment(\.dismiss) var dismiss

    @State private var connectionName: String = ""
    @State private var showingSavePrompt: Bool = false

    let onSave: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Connection") {
                    // TODO: Bonjour discovery disabled - needs proper NWEndpoint resolution
                    // For now, use manual IP entry only

                    TextField("Server URL (e.g., 192.168.1.100:8765)", text: $settings.serverUrl)
                        .keyboardType(.URL)
                        .autocapitalization(.none)

                    SecureField("Auth Token", text: $settings.authToken)

                    Button {
                        showingSavePrompt = true
                    } label: {
                        Label("Save Connection", systemImage: "folder.badge.plus")
                    }
                    .disabled(settings.serverUrl.isEmpty)
                }

                Section("Appearance") {
                    HStack {
                        Text("Font Size")
                        Slider(value: $settings.fontSize, in: 8...20, step: 1)
                        Text("\(Int(settings.fontSize))")
                    }
                    Text("Use pinch-to-zoom gesture on the terminal for quick adjustments")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Section("General") {
                    Toggle("Keep Screen Awake", isOn: $settings.keepScreenAwake)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                }
            }
            .onAppear {
                discovery.startDiscovery()
            }
            .onDisappear {
                discovery.stopDiscovery()
            }
            .alert("Save Connection", isPresented: $showingSavePrompt) {
                TextField("Connection Name", text: $connectionName)
                Button("Save") {
                    connectionManager.saveConnection(
                        name: connectionName.isEmpty ? "Unnamed" : connectionName,
                        serverUrl: settings.serverUrl,
                        authToken: settings.authToken
                    )
                    connectionName = ""
                }
                Button("Cancel", role: .cancel) {
                    connectionName = ""
                }
            } message: {
                Text("Enter a name for this connection")
            }
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView(
            settings: AppSettings(),
            discovery: BonjourDiscovery(),
            connectionManager: ConnectionManager(),
            onSave: { print("Settings saved") }
        )
    }
}
