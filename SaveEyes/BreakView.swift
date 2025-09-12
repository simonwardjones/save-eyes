import SwiftUI
import AppKit

class KeyMonitor: ObservableObject {
    @Published var typedText = ""
    private let targetWord: String
    var onComplete: () -> Void
    private var monitor: Any?

    init(targetWord: String, onComplete: @escaping () -> Void) {
        self.targetWord = targetWord.lowercased()
        self.onComplete = onComplete
        startMonitoring()
    }

    func startMonitoring() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self = self else { return event }

            if let character = event.characters?.lowercased() {
                if character == String(targetWord[targetWord.index(targetWord.startIndex, offsetBy: typedText.count)]) {
                    typedText += character
                    if typedText == targetWord {
                        DispatchQueue.main.async {
                            self.onComplete()
                        }
                    }
                }
            }
            return nil // Consume the event
        }
    }

    func stopMonitoring() {
        if let monitor = monitor {
            NSEvent.removeMonitor(monitor)
        }
    }

    deinit {
        stopMonitoring()
    }
}

struct BreakView: View {
    let onDismiss: (Bool) -> Void
    let strictMode: Bool
    let exitPhrase: String
    let breakDuration: Double
    @StateObject private var keyMonitor: KeyMonitor
    @State private var timeRemaining: Int

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(onDismiss: @escaping (Bool) -> Void, strictMode: Bool, exitPhrase: String, breakDuration: Double) {
        self.onDismiss = onDismiss
        self.strictMode = strictMode
        self.exitPhrase = exitPhrase
        self.breakDuration = breakDuration
        self._timeRemaining = State(initialValue: Int(breakDuration))
        self._keyMonitor = StateObject(wrappedValue: KeyMonitor(targetWord: exitPhrase, onComplete: { onDismiss(false) }))
    }

    private func formatTime(_ seconds: Int) -> String {
        if seconds >= 60 {
            return "\(seconds / 60):\(String(format: "%02d", seconds % 60))"
        } else {
            return "\(seconds)"
        }
    }

    var body: some View {
        ZStack {
            Color.black
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 30) {
                Text("Time to rest your eyes!")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 40)

                VStack(spacing: 15) {
                    Text(formatTime(timeRemaining))
                        .font(.system(size: 160, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(Color(red: 0.9, green: 0.5, blue: 0.1))
                        .monospacedDigit()
                        .onReceive(timer) { _ in
                            if timeRemaining > 0 {
                                timeRemaining -= 1
                            }
                            if timeRemaining == 0 {
                                onDismiss(true)
                            }
                        }

                                                                // Progress bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Background track
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 8)

                            // Progress bar
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(red: 0.9, green: 0.5, blue: 0.1))
                                .frame(width: geometry.size.width * (CGFloat(timeRemaining) / CGFloat(Int(breakDuration))), height: 8)
                                .animation(.linear(duration: 1), value: timeRemaining)
                        }
                    }
                    .frame(width: 400, height: 8)
                }

                Text("Look at something 20 feet away")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(.bottom, 20)

                if strictMode {
                    // Show typed letters in red
                    Text(keyMonitor.typedText)
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.red)
                        .frame(height: 60)
                } else {
                    Button(action: { onDismiss(false) }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(red: 0.0, green: 0.5, blue: 1.0))
                                .frame(width: 120, height: 36)

                            Text("Skip Break")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .ignoresSafeArea()
    }
}
