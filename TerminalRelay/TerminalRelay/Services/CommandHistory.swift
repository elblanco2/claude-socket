import Foundation
import Combine

/// A simple service to manage the history of sent commands.
class CommandHistory: ObservableObject {
    @Published private(set) var history: [String] = []
    private var currentIndex: Int = -1

    /// The maximum number of commands to store in history.
    private let capacity: Int

    init(capacity: Int = 50) {
        self.capacity = capacity
    }

    /// Adds a new command to the history.
    /// If the command is the same as the last one, it's ignored.
    /// - Parameter command: The command string to add.
    func add(_ command: String) {
        let trimmedCommand = command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedCommand.isEmpty, history.last != trimmedCommand else {
            // Reset index so "up" arrow starts from the newest command
            currentIndex = history.count
            return
        }

        history.append(trimmedCommand)

        // Ensure the history doesn't exceed capacity
        if history.count > capacity {
            history.removeFirst()
        }
        
        // Reset the navigation index
        currentIndex = history.count
    }

    /// Moves up in the history, returning the previous command.
    /// - Returns: The previous command string, or nil if at the beginning of the history.
    func previous() -> String? {
        guard !history.isEmpty else { return nil }
        
        if currentIndex > 0 {
            currentIndex -= 1
        }
        
        return history[currentIndex]
    }

    /// Moves down in the history, returning the next command.
    /// - Returns: The next command string, or an empty string if at the end of the history.
    func next() -> String? {
        guard !history.isEmpty else { return nil }

        if currentIndex < history.count - 1 {
            currentIndex += 1
            return history[currentIndex]
        } else {
            // If we are at the end, reset to a "new command" state
            currentIndex = history.count
            return ""
        }
    }
    
    /// Resets the history index to the end, ready for a new command.
    func reset() {
        currentIndex = history.count
    }
}
