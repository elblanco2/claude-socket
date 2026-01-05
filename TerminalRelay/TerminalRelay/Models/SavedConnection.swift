import Foundation
import SwiftUI
import Combine

struct SavedConnection: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var serverUrl: String
    var authToken: String
    var lastUsed: Date

    init(id: UUID = UUID(), name: String, serverUrl: String, authToken: String, lastUsed: Date = Date()) {
        self.id = id
        self.name = name
        self.serverUrl = serverUrl
        self.authToken = authToken
        self.lastUsed = lastUsed
    }
}

class ConnectionManager: ObservableObject {
    @Published var savedConnections: [SavedConnection] = []

    private let saveKey = "SavedConnections"

    init() {
        loadConnections()
    }

    func saveConnection(name: String, serverUrl: String, authToken: String) {
        // Check if connection already exists (by URL)
        if let index = savedConnections.firstIndex(where: { $0.serverUrl == serverUrl }) {
            // Update existing connection
            savedConnections[index].name = name
            savedConnections[index].authToken = authToken
            savedConnections[index].lastUsed = Date()
        } else {
            // Add new connection
            let connection = SavedConnection(name: name, serverUrl: serverUrl, authToken: authToken)
            savedConnections.append(connection)
        }

        // Sort by last used (most recent first)
        savedConnections.sort { $0.lastUsed > $1.lastUsed }

        persistConnections()
    }

    func updateLastUsed(for connection: SavedConnection) {
        if let index = savedConnections.firstIndex(where: { $0.id == connection.id }) {
            savedConnections[index].lastUsed = Date()
            savedConnections.sort { $0.lastUsed > $1.lastUsed }
            persistConnections()
        }
    }

    func deleteConnection(_ connection: SavedConnection) {
        savedConnections.removeAll { $0.id == connection.id }
        persistConnections()
    }

    func deleteConnection(at offsets: IndexSet) {
        savedConnections.remove(atOffsets: offsets)
        persistConnections()
    }

    private func persistConnections() {
        if let encoded = try? JSONEncoder().encode(savedConnections) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func loadConnections() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([SavedConnection].self, from: data) {
            savedConnections = decoded.sorted { $0.lastUsed > $1.lastUsed }
        }
    }
}
