import Foundation
import SwiftUI
import Combine

class AppSettings: ObservableObject {
    @AppStorage("serverUrl") var serverUrl: String = ""
    @AppStorage("authToken") var authToken: String = ""
    @AppStorage("fontSize") var fontSize: Double = 14.0
    @AppStorage("autoFitFontSize") var autoFitFontSize: Bool = false
    @AppStorage("targetColumns") var targetColumns: Double = 80.0  // Terminal width in columns
    @AppStorage("keepScreenAwake") var keepScreenAwake: Bool = false
    @AppStorage("lastConnectedServer") var lastConnectedServer: String = ""

    // Calculate optimal font size to fit target columns on screen
    func calculateOptimalFontSize(screenWidth: CGFloat) -> CGFloat {
        // If auto-fit is disabled, use manual font size
        guard autoFitFontSize else { return CGFloat(fontSize) }

        // Monospace character width is approximately 0.6 * fontSize
        // Account for padding (16pt horizontal padding)
        let availableWidth = screenWidth - 32
        let charWidth = 0.6

        // fontSize = availableWidth / (targetColumns * charWidth)
        let calculated = availableWidth / (CGFloat(targetColumns) * charWidth)

        // Clamp between reasonable bounds (8pt - 20pt)
        let clamped = min(max(calculated, 8), 20)

        // Safety check - return manual font size if calculation fails
        return clamped.isNaN || clamped.isInfinite ? CGFloat(fontSize) : clamped
    }

    // A computed property to easily construct the WebSocket URL
    var webSocketUrl: URL? {
        guard !serverUrl.isEmpty else { return nil }

        // Add ws:// prefix if no scheme is present
        var urlString = serverUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        if !urlString.contains("://") {
            urlString = "ws://" + urlString
        }

        var components = URLComponents(string: urlString)

        // Force WebSocket scheme
        if components?.scheme == "http" {
            components?.scheme = "ws"
        } else if components?.scheme == "https" {
            components?.scheme = "wss"
        }

        // Add auth token as a query parameter
        if !authToken.isEmpty {
            components?.queryItems = [
                URLQueryItem(name: "token", value: authToken)
            ]
        }

        return components?.url
    }
}
