import SwiftUI

struct TerminalOutputView: View {
    let output: [String]
    let fontSize: CGFloat

    @State private var autoScroll: Bool = true
    @State private var isUserScrolling: Bool = false
    @State private var zoomScale: CGFloat = 0.63
    @State private var lastZoomScale: CGFloat = 0.63
    private let bottomID = "bottom"

    // Calculate optimal font size for terminal width
    // Typical terminal is 80 columns, monospace char width ≈ 0.6 * fontSize
    private var effectiveFontSize: CGFloat {
        fontSize * zoomScale
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { proxy in
                ScrollView([.vertical, .horizontal], showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: 2) {
                        ForEach(output.indices, id: \.self) { index in
                            Text(ANSIParser.strip(from: output[index]))
                                .font(.system(size: effectiveFontSize, design: .monospaced))
                                .frame(minWidth: geometry.size.width - 16, alignment: .leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        // Invisible element at the bottom to scroll to
                        Text("").id(bottomID)
                    }
                    .padding(.horizontal, 8)
                    .padding(.top, 8)
                }
                .simultaneousGesture(
                    // Detect when user manually scrolls
                    DragGesture().onChanged { _ in
                        if !isUserScrolling {
                            isUserScrolling = true
                            autoScroll = false
                        }
                    }.onEnded { _ in
                        isUserScrolling = false
                    }
                )
                .simultaneousGesture(
                    // Pinch-to-zoom gesture
                    MagnificationGesture()
                        .onChanged { scale in
                            zoomScale = lastZoomScale * scale
                            // Clamp zoom between 0.5x and 3x
                            zoomScale = min(max(zoomScale, 0.5), 3.0)
                        }
                        .onEnded { scale in
                            lastZoomScale = zoomScale
                        }
                )
                .onTapGesture(count: 2) {
                    // Double-tap to reset zoom to default
                    withAnimation(.spring()) {
                        zoomScale = 0.63
                        lastZoomScale = 0.63
                    }
                }
                .onTapGesture {
                    // Single tap to re-enable auto-scroll and jump to bottom
                    autoScroll = true
                    withAnimation {
                        proxy.scrollTo(bottomID, anchor: .bottom)
                    }
                }
                .onChange(of: output.count) { _, _ in
                    // Always scroll to bottom when new content arrives
                    // (unless user is actively scrolling)
                    if !isUserScrolling {
                        autoScroll = true
                        withAnimation {
                            proxy.scrollTo(bottomID, anchor: .bottom)
                        }
                    }
                }
                .onAppear {
                    // Scroll to bottom on first appearance
                    proxy.scrollTo(bottomID, anchor: .bottom)
                }
            }
            .background(Color(red: 0.1, green: 0.1, blue: 0.1))
            .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.2)) // Classic green terminal text
            .overlay(
                // Zoom indicator (only show when not at default 63%)
                Group {
                    if abs(zoomScale - 0.63) > 0.01 {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Text("\(Int(zoomScale * 100))%")
                                    .font(.caption)
                                    .padding(8)
                                    .background(Color.black.opacity(0.7))
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                                    .padding()
                            }
                        }
                    }
                }
            )
        }
    }
}

// PreferenceKey to track scroll offset
private struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = .zero
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {}
}

struct TerminalOutputView_Previews: PreviewProvider {
    static let sampleOutput = [
        "Last login: Sun Dec 14 10:30:00 on console",
        "user@mac ~ % claude",
        "Connecting to Claude...",
        "Connected.",
        "> Hello, Claude. Please write a SwiftUI view.",
        "Working on your code...",
        "...",
        "Here is a simple SwiftUI view:",
        "struct ContentView: View {",
        "    var body: some View {",
        "        Text(\"Hello, World!\")",
        "    }",
        "}",
        "Ready for next prompt.",
        "█"
    ]
    
    static var previews: some View {
        TerminalOutputView(output: sampleOutput, fontSize: 14)
            .preferredColorScheme(.dark)
    }
}