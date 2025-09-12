import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var timer: Timer?
    private var breakWindow: NSWindow?

    // Settings
    private var settings = Settings.load()
    private var timeRemaining: Int
    private var isPaused = false
    private var breakHistory = BreakHistory()
    private var historyPopover: NSPopover!

    override init() {
        self.timeRemaining = Int(settings.breakInterval * 60)
        super.init()
        setupStatusItem()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        startTimer()

        // Add app to login items using AppleScript
        let source = """
        tell application "System Events"
            make login item at end with properties {path:"/Applications/SaveEyes.app", hidden:false}
        end tell
        """

        var error: NSDictionary?
        if let script = NSAppleScript(source: source) {
            script.executeAndReturnError(&error)
            if let error = error {
                print("Failed to add login item:", error)
            }
        }
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        return .terminateNow
    }

    private func setupStatusItem() {
        // Create status item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "eye", accessibilityDescription: "SaveEyes")
            button.target = self
            button.action = #selector(togglePopover)
        }

        // Create popover
        let popover = NSPopover()
        popover.contentSize = NSSize(width: 200, height: 200)
        popover.behavior = .transient

        // Create and configure the timer view
        let timerView = TimerView(
            timeRemaining: timeRemaining,
            isPaused: isPaused,
            onPreviewBreak: { [weak self] in
                self?.showBreak()
            },
            onTogglePause: { [weak self] in
                self?.togglePause()
            },
            onSettings: { [weak self] in
                self?.showSettings()
            },
            onHistory: { [weak self] in
                self?.showHistory()
            }
        )

        // Create hosting view controller
        let hostingController = NSHostingController(rootView: timerView)
        popover.contentViewController = hostingController

        // Store popover
        self.popover = popover

        // Create history popover
        let historyPopover = NSPopover()
        historyPopover.contentSize = NSSize(width: 300, height: 400)
        historyPopover.behavior = .semitransient

        let historyView = HistoryView(
            history: breakHistory,
            onClose: { [weak self] in
                guard let self = self else { return }
                historyPopover.performClose(nil)

                // Show the timer popover again
                if let button = self.statusItem.button {
                    self.popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                }
            }
        )

        historyPopover.contentViewController = NSHostingController(rootView: historyView)
        self.historyPopover = historyPopover

        // Create settings popover
        let settingsPopover = NSPopover()
        settingsPopover.contentSize = NSSize(width: 300, height: 250)
        settingsPopover.behavior = .semitransient

        let settingsView = SettingsView(
            settings: Binding(
                get: { self.settings },
                set: { newSettings in
                    self.settings = newSettings
                    self.settings.save()
                    self.timeRemaining = Int(self.settings.breakInterval * 60)
                }
            ),
            onClose: { [weak self] in
                guard let self = self else { return }
                settingsPopover.performClose(nil)

                // Show the timer popover again
                if let button = self.statusItem.button {
                    self.popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                }
            }
        )

        settingsPopover.contentViewController = NSHostingController(rootView: settingsView)
        self.settingsPopover = settingsPopover

        // Start update timer for the view
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }

            let updatedView = TimerView(
                timeRemaining: self.timeRemaining,
                isPaused: self.isPaused,
                onPreviewBreak: { [weak self] in
                    self?.showBreak()
                },
                onTogglePause: { [weak self] in
                    self?.togglePause()
                },
                onSettings: { [weak self] in
                    self?.showSettings()
                },
                onHistory: { [weak self] in
                    self?.showHistory()
                }
            )

            hostingController.rootView = updatedView
        }
    }

    private func showSettings() {
        // Close the timer popover if shown
        if popover.isShown {
            popover.performClose(nil)
        }
        // Show settings immediately
        presentSettings()
    }

    private var settingsPopover: NSPopover!

    private func presentSettings() {
        if let button = statusItem.button {
            settingsPopover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }

    @objc private func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self, !self.isPaused else { return }

            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.showBreak()
            }
        }
    }

    @objc private func togglePause() {
        isPaused.toggle()
        if !isPaused {
            startTimer()
        }
    }

    private func showBreak() {
        // Close the popover if it's open
        if popover.isShown {
            popover.performClose(nil)
        }

        guard breakWindow == nil else { return }

        // Get the main screen and its frame
        guard let screen = NSScreen.main else { return }
        let frame = screen.frame

        let window = NSWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        let breakView = NSHostingView(rootView: BreakView(
            onDismiss: { [weak self] completed in
                self?.endBreak(completed: completed)
            },
            strictMode: settings.strictMode,
            exitPhrase: settings.exitPhrase,
            breakDuration: settings.breakDuration
        ))

        window.contentView = breakView
        window.backgroundColor = .black
        window.level = .screenSaver
        window.delegate = self
        window.isReleasedWhenClosed = false
        window.styleMask = [.borderless, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.acceptsMouseMovedEvents = true
        window.isMovableByWindowBackground = false

        // Center the window on the main screen
        window.setFrameOrigin(NSPoint(x: frame.minX, y: frame.minY))
        window.setFrame(frame, display: true)

        // Make sure the window covers the entire screen
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenPrimary]

        // Ensure the window is key and active
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(breakView)

        breakWindow = window

        // Start break timer
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: TimeInterval(settings.breakDuration), repeats: false) { [weak self] _ in
            self?.endBreak()
        }
    }

    private func showHistory() {
        // Close the timer popover if shown
        if popover.isShown {
            popover.performClose(nil)
        }
        // Show history immediately
        if let button = statusItem.button {
            historyPopover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }

    private func endBreak(completed: Bool = true) {
        // Record the break completion
        breakHistory.addRecord(duration: settings.breakDuration, completed: completed)

        // Ensure we're on the main thread
        // The use of [weak self] in the closure captures a weak reference to self,
        // which prevents a strong reference cycle (retain cycle) between the closure and the AppDelegate instance.
        // This means that if the AppDelegate is deallocated before the closure executes,
        // self will be nil and the closure will safely do nothing.
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            // Close the window if it exists
            if let window = self.breakWindow {
                window.orderOut(nil)
                window.close()
                self.breakWindow = nil
            }

            // Reset timer
            self.timeRemaining = Int(self.settings.breakInterval * 60)
            self.startTimer()
        }
    }
}
