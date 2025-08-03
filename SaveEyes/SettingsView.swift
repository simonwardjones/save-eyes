import SwiftUI

struct Settings: Codable {
    var breakInterval: Double // in minutes
    var breakDuration: Double // in seconds
    var strictMode: Bool
    var exitPhrase: String

        static func load() -> Settings {
        let defaults = UserDefaults.standard

        // If any setting exists, load all settings
                if defaults.object(forKey: "breakInterval") != nil {
            return Settings(
                breakInterval: defaults.double(forKey: "breakInterval"),
                breakDuration: defaults.double(forKey: "breakDuration"),
                strictMode: defaults.bool(forKey: "strictMode"),
                exitPhrase: defaults.string(forKey: "exitPhrase") ?? "stop"
            )
        }

        // Default settings if none saved
        let defaultSettings = Settings(
            breakInterval: 20,  // 20 minutes
            breakDuration: 20,  // 20 seconds
            strictMode: true,   // strict mode enabled by default
            exitPhrase: "stop"
        )

        // Save default settings immediately
        defaultSettings.save()
        return defaultSettings
    }

    func save() {
        let defaults = UserDefaults.standard
        defaults.set(breakInterval, forKey: "breakInterval")
        defaults.set(breakDuration, forKey: "breakDuration")
        defaults.set(strictMode, forKey: "strictMode")
        defaults.set(exitPhrase, forKey: "exitPhrase")
        defaults.synchronize()
    }

    static func resetToDefaults() -> Settings {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "breakInterval")
        defaults.removeObject(forKey: "breakDuration")
        defaults.removeObject(forKey: "strictMode")
        defaults.removeObject(forKey: "exitPhrase")
        defaults.synchronize()
        return load()  // This will create and save new default settings
    }
}

struct SettingsView: View {
    @Binding var settings: Settings
    let onClose: () -> Void

    @State private var localBreakInterval: Double
    @State private var localBreakDuration: Double
    @State private var localStrictMode: Bool
    @State private var localExitPhrase: String

    init(settings: Binding<Settings>, onClose: @escaping () -> Void) {
        self._settings = settings
        self.onClose = onClose
        self._localBreakInterval = State(initialValue: settings.wrappedValue.breakInterval)
        self._localBreakDuration = State(initialValue: settings.wrappedValue.breakDuration)
        self._localStrictMode = State(initialValue: settings.wrappedValue.strictMode)
        self._localExitPhrase = State(initialValue: settings.wrappedValue.exitPhrase)
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Text("Settings")
                    .font(.headline)
                Spacer()
                CloseButton(action: onClose)
            }
            .padding(.bottom, 8)

            // Break Interval
            VStack(alignment: .leading, spacing: 8) {
                Text("Break Interval")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack {
                    Slider(value: $localBreakInterval, in: 1...60, step: 1)
                        .onChange(of: localBreakInterval, initial: false) { _, newValue in
                            settings.breakInterval = newValue
                        }
                    Text(String(format: "%2dm", Int(localBreakInterval)))
                        .font(.system(.body, design: .monospaced))
                        .frame(width: 40, alignment: .trailing)
                }
            }

            // Break Duration
            VStack(alignment: .leading, spacing: 8) {
                Text("Break Duration")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack {
                    Slider(value: $localBreakDuration, in: 5...60, step: 5)
                        .onChange(of: localBreakDuration, initial: false) { _, newValue in
                            settings.breakDuration = newValue
                        }
                    Text(String(format: "%2ds", Int(localBreakDuration)))
                        .font(.system(.body, design: .monospaced))
                        .frame(width: 40, alignment: .trailing)
                }
            }

            // Strict Mode
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Strict Mode", isOn: $localStrictMode)
                    .onChange(of: localStrictMode, initial: false) { _, newValue in
                        settings.strictMode = newValue
                    }

                if localStrictMode {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Exit phrase")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        TextField("", text: $localExitPhrase)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .onChange(of: localExitPhrase, initial: false) { _, newValue in
                                settings.exitPhrase = newValue.lowercased()
                            }
                    }
                }
            }

            Spacer()

            // Buttons
            HStack(spacing: 12) {
                // Reset Button
                Button(action: {
                    let newSettings = Settings.resetToDefaults()
                    settings = newSettings
                    localBreakInterval = newSettings.breakInterval
                    localBreakDuration = newSettings.breakDuration
                    localStrictMode = newSettings.strictMode
                    localExitPhrase = newSettings.exitPhrase
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(red: 0.2, green: 0.7, blue: 0.3))
                            .frame(height: 36)

                        Text("Reset")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
                .help("Reset all settings to their default values")

                // OK Button
                Button(action: onClose) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(red: 0.0, green: 0.5, blue: 1.0))
                            .frame(height: 36)

                        Text("OK")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .padding()
        .frame(width: 300)
    }
}
