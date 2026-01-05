import SwiftUI

struct InputAreaView: View {
    @Binding var text: String
    let onSend: () -> Void
    let onHistoryPrevious: () -> Void
    let onHistoryNext: () -> Void
    let onSendCommand: (String) -> Void  // New: for sending special commands
    let onExportOutput: () -> Void  // New: for exporting terminal output

    @FocusState private var isInputFocused: Bool
    @State private var showHistoryMenu: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(alignment: .bottom, spacing: 12) {
                // History Menu Button (replaces two arrows)
                Menu {
                    // Export Output
                    Button {
                        onExportOutput()
                    } label: {
                        Label("Export Output", systemImage: "square.and.arrow.up")
                    }

                    Divider()

                    Button {
                        onHistoryPrevious()
                    } label: {
                        Label("Previous Command", systemImage: "arrow.up")
                    }

                    Button {
                        onHistoryNext()
                    } label: {
                        Label("Next Command", systemImage: "arrow.down")
                    }

                    Divider()

                    // Terminal Switching (tmux)
                    Button {
                        onSendCommand("\u{0002}c")  // Ctrl+B C (create window)
                    } label: {
                        Label("New Terminal Window", systemImage: "plus.square")
                    }

                    Button {
                        onSendCommand("\u{0002}n")  // Ctrl+B N (next window)
                    } label: {
                        Label("Next Terminal", systemImage: "arrow.right.square")
                    }

                    Button {
                        onSendCommand("\u{0002}p")  // Ctrl+B P (previous window)
                    } label: {
                        Label("Previous Terminal", systemImage: "arrow.left.square")
                    }

                    Divider()

                    // Quick Commands Menu
                    Menu {
                        // Directory Navigation
                        Section(header: Text("Directory Navigation")) {
                            Button("cd .. (up one level)") { onSendCommand("cd ..") }
                            Button("cd ../.. (up two levels)") { onSendCommand("cd ../..") }
                            Button("cd ~ (home)") { onSendCommand("cd ~") }
                            Button("cd - (previous dir)") { onSendCommand("cd -") }
                            Button("cd / (root)") { onSendCommand("cd /") }
                            Button("cd [path]") { text = "cd " }
                            Button("pwd (show path)") { onSendCommand("pwd") }
                            Button("pushd [dir]") { text = "pushd " }
                            Button("popd (return)") { onSendCommand("popd") }
                        }

                        // File Listing & Info
                        Section(header: Text("List & View Files")) {
                            Button("ls (list files)") { onSendCommand("ls") }
                            Button("ls -la (detailed)") { onSendCommand("ls -la") }
                            Button("ls -lh (human sizes)") { onSendCommand("ls -lh") }
                            Button("ls -lt (by time)") { onSendCommand("ls -lt") }
                            Button("tree (tree view)") { onSendCommand("tree") }
                            Button("du -sh * (folder sizes)") { onSendCommand("du -sh *") }
                            Button("df -h (disk space)") { onSendCommand("df -h") }
                            Button("file [name]") { text = "file " }
                            Button("stat [file]") { text = "stat " }
                        }

                        // File Operations
                        Section(header: Text("File Operations")) {
                            Button("cp [src] [dest]") { text = "cp " }
                            Button("mv [src] [dest]") { text = "mv " }
                            Button("rm [file]") { text = "rm " }
                            Button("rm -rf [dir]") { text = "rm -rf " }
                            Button("mkdir [name]") { text = "mkdir " }
                            Button("mkdir -p [path]") { text = "mkdir -p " }
                            Button("touch [file]") { text = "touch " }
                            Button("ln -s [src] [link]") { text = "ln -s " }
                        }

                        // File Viewing
                        Section(header: Text("View File Contents")) {
                            Button("cat [file]") { text = "cat " }
                            Button("less [file]") { text = "less " }
                            Button("head [file]") { text = "head " }
                            Button("tail [file]") { text = "tail " }
                            Button("tail -f [file]") { text = "tail -f " }
                            Button("wc -l [file] (count)") { text = "wc -l " }
                        }

                        // Search & Find
                        Section(header: Text("Search & Find")) {
                            Button("find . -name [name]") { text = "find . -name " }
                            Button("grep [pattern] [file]") { text = "grep " }
                            Button("grep -r [pattern] .") { text = "grep -r " }
                            Button("locate [name]") { text = "locate " }
                            Button("which [command]") { text = "which " }
                            Button("whereis [command]") { text = "whereis " }
                        }

                        // System Info
                        Section(header: Text("System Info")) {
                            Button("uname -a (system)") { onSendCommand("uname -a") }
                            Button("whoami (user)") { onSendCommand("whoami") }
                            Button("hostname") { onSendCommand("hostname") }
                            Button("uptime") { onSendCommand("uptime") }
                            Button("date") { onSendCommand("date") }
                            Button("cal (calendar)") { onSendCommand("cal") }
                            Button("env (variables)") { onSendCommand("env") }
                            Button("echo $PATH") { onSendCommand("echo $PATH") }
                        }

                        // Processes
                        Section(header: Text("Process Management")) {
                            Button("ps aux (all processes)") { onSendCommand("ps aux") }
                            Button("top (monitor)") { onSendCommand("top") }
                            Button("htop") { onSendCommand("htop") }
                            Button("kill [pid]") { text = "kill " }
                            Button("killall [name]") { text = "killall " }
                            Button("jobs (list jobs)") { onSendCommand("jobs") }
                            Button("bg (background)") { onSendCommand("bg") }
                            Button("fg (foreground)") { onSendCommand("fg") }
                        }

                        // Network
                        Section(header: Text("Network Commands")) {
                            Button("ping [host]") { text = "ping " }
                            Button("curl [url]") { text = "curl " }
                            Button("wget [url]") { text = "wget " }
                            Button("ssh [user@host]") { text = "ssh " }
                            Button("scp [src] [dest]") { text = "scp " }
                            Button("ifconfig (interfaces)") { onSendCommand("ifconfig") }
                            Button("netstat -an") { onSendCommand("netstat -an") }
                            Button("lsof -i (ports)") { onSendCommand("lsof -i") }
                        }

                        // Permissions
                        Section(header: Text("Permissions")) {
                            Button("chmod +x [file]") { text = "chmod +x " }
                            Button("chmod 755 [file]") { text = "chmod 755 " }
                            Button("chmod 644 [file]") { text = "chmod 644 " }
                            Button("chown [user] [file]") { text = "chown " }
                            Button("sudo [command]") { text = "sudo " }
                        }

                        // Compression
                        Section(header: Text("Archive & Compress")) {
                            Button("tar -czf [out.tgz] [dir]") { text = "tar -czf " }
                            Button("tar -xzf [file.tgz]") { text = "tar -xzf " }
                            Button("zip -r [out.zip] [dir]") { text = "zip -r " }
                            Button("unzip [file.zip]") { text = "unzip " }
                            Button("gzip [file]") { text = "gzip " }
                            Button("gunzip [file.gz]") { text = "gunzip " }
                        }

                        // Tmux Sessions
                        Section(header: Text("Tmux Sessions")) {
                            Button("tmux ls (list sessions)") { onSendCommand("tmux ls") }
                            Button("tmux attach (last session)") { onSendCommand("tmux attach") }
                            Button("tmux attach -t [name]") { text = "tmux attach -t " }
                            Button("tmux new -s [name]") { text = "tmux new -s " }
                            Button("tmux detach (Ctrl+B D)") { onSendCommand("\u{0002}d") }
                            Button("tmux kill-session -t [name]") { text = "tmux kill-session -t " }
                        }

                        // Git
                        Section(header: Text("Git Commands")) {
                            Button("git status") { onSendCommand("git status") }
                            Button("git log") { onSendCommand("git log") }
                            Button("git diff") { onSendCommand("git diff") }
                            Button("git branch") { onSendCommand("git branch") }
                            Button("git pull") { onSendCommand("git pull") }
                            Button("git push") { onSendCommand("git push") }
                            Button("git add .") { onSendCommand("git add .") }
                            Button("git commit -m [msg]") { text = "git commit -m \"\"" }
                            Button("git checkout [branch]") { text = "git checkout " }
                        }
                    } label: {
                        Label("Quick Commands", systemImage: "terminal")
                    }

                    Divider()

                    // Session Control Actions
                    Button {
                        onSendCommand("exit")
                    } label: {
                        Label("Exit Claude Code", systemImage: "power")
                    }

                    Button {
                        onSendCommand("clear")
                    } label: {
                        Label("Clear Screen", systemImage: "eraser")
                    }

                    Button {
                        onSendCommand("\u{0003}")  // Ctrl+C
                    } label: {
                        Label("Interrupt", systemImage: "stop.circle")
                    }

                    Divider()

                    Button(role: .destructive) {
                        text = ""
                    } label: {
                        Label("Clear Input", systemImage: "xmark.circle")
                    }
                } label: {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 22))
                        .foregroundColor(.blue)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Command History and Actions")

                // Text Input
                TextEditor(text: $text)
                    .font(.system(.body, design: .monospaced))
                    .frame(minHeight: 38, maxHeight: 150)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .focused($isInputFocused)
                    .overlay(
                        // Placeholder
                        Group {
                            if text.isEmpty {
                                Text("Enter command...")
                                    .foregroundColor(.gray)
                                    .font(.system(.body, design: .monospaced))
                                    .padding(.leading, 12)
                                    .padding(.top, 16)
                                    .allowsHitTesting(false)
                            }
                        },
                        alignment: .topLeading
                    )

                // Send Button
                Button(action: onSend) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 34))
                        .foregroundColor(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : .blue)
                }
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("Send Command")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .background(Color(.systemBackground))
        .onAppear {
            // Automatically focus the input field when the view appears
            isInputFocused = true
        }
    }
}

struct InputAreaView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            Spacer()
            InputAreaView(
                text: .constant(""),
                onSend: { print("Send tapped") },
                onHistoryPrevious: { print("History up") },
                onHistoryNext: { print("History down") },
                onSendCommand: { cmd in print("Send command: \(cmd)") },
                onExportOutput: { print("Export output") }
            )
        }
        .background(Color(.systemGray5))
        .previewLayout(.sizeThatFits)
        .preferredColorScheme(.dark)
    }
}
