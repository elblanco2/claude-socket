import SwiftUI

struct SavedConnectionsView: View {
    @ObservedObject var connectionManager: ConnectionManager
    @Binding var selectedConnection: SavedConnection?
    @Environment(\.dismiss) var dismiss

    @State private var showingAddConnection = false

    var body: some View {
        NavigationStack {
            List {
                if connectionManager.savedConnections.isEmpty {
                    VStack(alignment: .center, spacing: 16) {
                        Image(systemName: "network.slash")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("No Saved Connections")
                            .font(.headline)
                        Text("Add a connection to get started")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(connectionManager.savedConnections) { connection in
                        ConnectionRow(connection: connection)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedConnection = connection
                                connectionManager.updateLastUsed(for: connection)
                                dismiss()
                            }
                    }
                    .onDelete { offsets in
                        connectionManager.deleteConnection(at: offsets)
                    }
                }
            }
            .navigationTitle("Saved Connections")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddConnection = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddConnection) {
                AddConnectionView(connectionManager: connectionManager)
            }
        }
    }
}

struct ConnectionRow: View {
    let connection: SavedConnection

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "network")
                    .foregroundColor(.blue)
                Text(connection.name)
                    .font(.headline)
                Spacer()
                if Calendar.current.isDateInToday(connection.lastUsed) {
                    Text("Today")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else if Calendar.current.isDateInYesterday(connection.lastUsed) {
                    Text("Yesterday")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Text(connection.lastUsed, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Text(connection.serverUrl)
                .font(.subheadline)
                .foregroundColor(.secondary)
            if !connection.authToken.isEmpty {
                HStack {
                    Image(systemName: "key.fill")
                        .font(.caption)
                    Text("Token: \(String(connection.authToken.prefix(8)))...")
                        .font(.caption)
                }
                .foregroundColor(.green)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddConnectionView: View {
    @ObservedObject var connectionManager: ConnectionManager
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var serverUrl = ""
    @State private var authToken = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Connection Details") {
                    TextField("Name", text: $name)
                        .autocapitalization(.words)
                    TextField("Server URL", text: $serverUrl)
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                    TextField("Auth Token", text: $authToken)
                        .autocapitalization(.none)
                }

                Section {
                    Text("Examples:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Name: Home Mac")
                            .font(.caption)
                        Text("URL: 192.168.1.100:8765")
                            .font(.caption)
                        Text("  or: 100.72.94.20:8765")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Add Connection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveConnection()
                    }
                    .disabled(name.isEmpty || serverUrl.isEmpty)
                }
            }
        }
    }

    private func saveConnection() {
        connectionManager.saveConnection(
            name: name,
            serverUrl: serverUrl,
            authToken: authToken
        )
        dismiss()
    }
}
