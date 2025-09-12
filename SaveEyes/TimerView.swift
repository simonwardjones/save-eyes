import SwiftUI

struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 16))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.borderless)
        .padding(4)
        .contentShape(Circle())
        .help("Close")
    }
}

struct TimerView: View {
    let timeRemaining: Int
    let isPaused: Bool
    let onPreviewBreak: () -> Void
    let onTogglePause: () -> Void
    let onSettings: () -> Void
    let onHistory: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            // Header with close button
            HStack {
                Spacer()
                CloseButton {
                    NSApp.sendAction(#selector(NSPopover.performClose(_:)), to: nil, from: nil)
                }
            }
            .padding(.horizontal)

            // Timer display
            VStack(spacing: 4) {
                Text(formatTime(timeRemaining))
                    .font(.system(size: 32, design: .monospaced))
                    .foregroundColor(.primary)

                Text(isPaused ? "Timer Paused" : "Timer Running")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 8)

            Divider()

            // Control buttons
            VStack(spacing: 12) {
                // Preview Break button
                Button(action: onPreviewBreak) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(red: 0.0, green: 0.5, blue: 1.0))
                            .frame(height: 36)

                        HStack(spacing: 8) {
                            Image(systemName: "eye")
                            Text("Preview Break")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)

                // Pause/Resume button
                Button(action: onTogglePause) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(isPaused ? Color(red: 0.1, green: 0.5, blue: 0.2) : Color(red: 0.9, green: 0.5, blue: 0.1))
                            .frame(height: 36)

                        HStack(spacing: 8) {
                            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                            Text(isPaused ? "Resume Timer" : "Pause Timer")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)

            Divider()

            // Settings and Quit buttons
            HStack {
                HStack(spacing: 8) {
                    Button(action: onSettings) {
                        Image(systemName: "gear")
                    }
                    .buttonStyle(.plain)
                    .padding(6)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(6)
                    .contentShape(Rectangle())

                    Button(action: onHistory) {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                    .buttonStyle(.plain)
                    .padding(6)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(6)
                    .contentShape(Rectangle())
                }

                Spacer()

                Button(action: {
                    NSApp.terminate(nil)
                }) {
                    Text("Quit")
                        .foregroundColor(.red)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 8)
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(6)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .frame(width: 200)
        .padding(.vertical, 4)
    }

    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}
