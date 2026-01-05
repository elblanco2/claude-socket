# Claude Socket

A native iOS app that provides remote terminal access to your Mac through a WebSocket relay server. Perfect for controlling your Mac's terminal and Claude Code sessions from your iPhone.

## Features

- **Real-time Terminal Output**: View your Mac's terminal output with proper formatting
- **Command History**: Navigate through previous commands with up/down arrows
- **Quick Commands Menu**: 80+ common Unix commands organized by category
  - Directory navigation (cd, pwd, pushd/popd)
  - File operations (cp, mv, rm, mkdir)
  - Search & find (grep, find, locate)
  - Network commands (ping, curl, ssh)
  - Git commands (status, commit, push, pull)
  - Tmux session management
  - And many more!
- **Tmux Integration**:
  - Create new terminal windows
  - Switch between terminals
  - Attach to existing tmux sessions
  - Send control sequences (Ctrl+C, Ctrl+D, etc.)
- **Export Output**: Save terminal output to text file and share
- **Pinch-to-Zoom**: Adjust text size with gestures (default 63% for better fit)
- **Horizontal Scrolling**: Preserve terminal line integrity, scroll to see long lines
- **Saved Connections**: Save and manage multiple server connections
- **Filtered Output**: Automatically filters spinner animations and noise
- **Keep Screen Awake**: Optional setting to prevent screen dimming

## Requirements

- iOS 15.0 or later
- Mac running the relay server (see server setup below)
- **Local Access**: Both devices on the same WiFi network
- **Remote Access**: Tailscale VPN (free, see Remote Access section below)

## Installation

### iOS App

1. Clone this repository (no password needed - it's public!):
   ```bash
   git clone https://github.com/elblanco2/claude-socket.git
   cd claude-socket
   ```

2. Open `TerminalRelay/TerminalRelay.xcodeproj` in Xcode
3. Select your iPhone as the target device
4. Build and run (⌘R)

### Server Setup

The iOS app connects to a WebSocket relay server running on your Mac.

**Installation:**
```bash
# Clone the relay server (separate repo - coming soon)
# Or use the server from the main groundcontroltomajortom project

cd mac-relay-server
npm install
node src/index.js --session claudecode --token yourtoken
```

**Server Requirements:**
- Node.js 14.0 or later
- No admin/sudo needed - runs in user space
- Uses port 3030 by default

The server will start on port 3030 by default.

## Configuration

On first launch, the app will open Settings automatically. Configure:

1. **Server URL**: Your Mac's IP address and port (e.g., `192.168.1.100:3030`)
2. **Auth Token**: Must match the token used when starting the server
3. **Font Size**: Adjust terminal text size (or use pinch-to-zoom)
4. **Keep Screen Awake**: Prevent iPhone from sleeping during use

### Finding Your Mac's IP Address

On your Mac, run:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

Or check System Preferences → Network.

## Usage

### Connecting
1. Launch the app
2. If not already configured, enter server URL and token in Settings
3. The app will automatically connect and show terminal output

### Sending Commands
- Type in the text field at the bottom
- Tap the blue arrow button to send
- Use command history arrows to recall previous commands

### Quick Commands Menu
Tap the clock icon to access:
- **Export Output**: Save terminal output to file
- **Command History**: Previous/Next command
- **Terminal Controls**: New window, switch terminals
- **Quick Commands**: 80+ Unix commands in organized categories
- **Session Controls**: Exit, clear, interrupt (Ctrl+C)

### Zoom Control
- **Default**: 63% zoom for better screen fit
- **Pinch out**: Zoom in to see details
- **Pinch in**: Zoom out to see more
- **Double-tap**: Reset to 63% default

### Tmux Integration
The app works great with tmux:
- **New window**: Menu → "New Terminal Window" (Ctrl+B C)
- **Switch windows**: Menu → "Next/Previous Terminal" (Ctrl+B N/P)
- **Attach to session**: Quick Commands → Tmux Sessions → "tmux attach"

## Remote Access (From Anywhere)

Want to control your Mac from anywhere in the world? Use Tailscale!

### What is Tailscale?

Tailscale creates a secure VPN between your devices with:
- ✅ **Free forever** (personal use)
- ✅ **No port forwarding** needed
- ✅ **Military-grade encryption** (WireGuard)
- ✅ **Works through firewalls**
- ✅ **10 minute setup**

### Quick Setup

**On Mac:**
```bash
# Install Tailscale
brew install tailscale
sudo tailscale up

# Get your Mac's permanent IP
tailscale ip -4
# Example: 100.101.102.103
```

**On iPhone:**
1. Install "Tailscale" from App Store
2. Sign in with **same account** as Mac
3. Enable VPN toggle
4. In Claude Socket app, use Mac's Tailscale IP: `100.101.102.103:3030`

**Done!** Now you can:
- Control your Mac from anywhere
- Use cellular data or any WiFi
- No configuration needed
- It just works! 🌍

### How It Works

- **Local WiFi**: Direct connection (fast, no Tailscale needed)
- **Remote (coffee shop, travel, etc.)**: Secure tunnel via Tailscale
- **Security**: End-to-end encrypted, only YOUR devices can connect
- **Cost**: $0/month (Tailscale free tier)

### Use Cases

- 🏖️ Work from anywhere while Mac stays home
- ☕ Control builds/tests from coffee shop
- ✈️ Access your development environment while traveling
- 🏢 Connect to home Mac from work (if allowed)
- 🎯 Run long-running tasks remotely

## Architecture

- **SwiftUI**: Modern declarative UI
- **WebSocket**: Real-time bidirectional communication
- **ANSI Filtering**: Strips terminal control sequences for clean display
- **Horizontal Scrolling**: Preserves terminal line integrity
- **Pinch-to-Zoom**: Gesture-based zoom control

## Privacy & Security

- **No hardcoded credentials**: All settings stored in UserDefaults
- **Token-based auth**: WebSocket connections require auth token
- **Local network**: Designed for trusted local network use
- **No telemetry**: No data sent to third parties

## Troubleshooting

### Blank Screen
- Check that server is running on your Mac
- Verify server URL and port are correct
- Ensure auth token matches
- Check that both devices are on same network

### Connection Refused
- Verify server IP address (may change with DHCP)
- Check firewall settings on Mac
- Ensure port 3030 is not blocked

### Output Not Updating
- Tap the screen to re-enable auto-scroll
- Check WebSocket connection status in header

## License

MIT License - See LICENSE file for details

## Contributing

Contributions welcome! Please open an issue or pull request.

## Acknowledgments

Built for use with [Claude Code](https://claude.com/claude-code) but works with any terminal session.
