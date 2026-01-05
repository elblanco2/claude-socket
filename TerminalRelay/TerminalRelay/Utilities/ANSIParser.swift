import Foundation
import SwiftUI

/// A utility for handling ANSI escape codes in terminal output.
struct ANSIParser {

    /**
     Strips all ANSI escape codes and control characters from a string.

     This is useful for cleaning up terminal output for display in a simple
     Text view that doesn't support colored text.

     Removes:
     - CSI sequences: ESC[ ... letter
     - OSC sequences: ESC] ... BEL or ESC\
     - Other ESC sequences: ESC( , ESC) , etc.
     - Control characters: carriage return, backspace, etc.

     - Parameter text: The input string containing potential ANSI codes.
     - Returns: A new string with all ANSI codes removed.
    */
    static func strip(from text: String) -> String {
        var cleaned = text

        // Remove all ESC sequences with comprehensive pattern matching
        // Pattern 1: CSI sequences - ESC[ followed by any chars, ending with a letter
        cleaned = cleaned.replacingOccurrences(
            of: "\u{001B}\\[[0-9;?]*[a-zA-Z]",
            with: "",
            options: .regularExpression
        )

        // Pattern 2: OSC sequences - ESC] ... (terminated by BEL or ESC\)
        cleaned = cleaned.replacingOccurrences(
            of: "\u{001B}\\].*?(\u{0007}|\u{001B}\\\\)",
            with: "",
            options: .regularExpression
        )

        // Pattern 3: Other ESC sequences - ESC followed by single character
        cleaned = cleaned.replacingOccurrences(
            of: "\u{001B}[()><#].",
            with: "",
            options: .regularExpression
        )

        // Pattern 4: ESC followed by any single non-bracket character
        cleaned = cleaned.replacingOccurrences(
            of: "\u{001B}[^\\[]",
            with: "",
            options: .regularExpression
        )

        // Remove control characters (except newline and tab)
        cleaned = cleaned.replacingOccurrences(
            of: "[\u{0000}-\u{0008}\u{000B}-\u{000C}\u{000E}-\u{001F}\u{007F}]",
            with: "",
            options: .regularExpression
        )

        // Remove carriage returns (keep newlines)
        cleaned = cleaned.replacingOccurrences(of: "\r", with: "")

        return cleaned
    }
    
    /**
     (V2 Enhancement) Parses a string with ANSI codes into an array of styled text fragments.
     
     This is a placeholder for a more advanced implementation. A full implementation
     would parse codes for foreground color, background color, and text styles (bold, underline)
     and convert them into a series of `Text` views with different modifiers.
     
     For example, `\u{001B}[31mHello\u{001B}[0m World` would become:
     `[Text("Hello").foregroundColor(.red), Text(" World")]`
     
     - Parameter text: The input string containing potential ANSI codes.
     - Returns: An array of `Text` views. For now, it returns a single, stripped `Text` view.
    */
    static func parse(from text: String) -> Text {
        // For V1, we just strip the codes.
        // A future implementation would handle the colors.
        return Text(strip(from: text))
    }
}
