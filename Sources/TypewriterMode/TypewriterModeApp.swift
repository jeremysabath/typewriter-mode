import SwiftUI
import AppKit

@main
struct TypewriterModeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var preferences: Preferences!
    private var eventTap: EventTap!
    private var rateLimiter: RateLimiter!
    private var feedback: Feedback!
    private var hasAccessibilityPermission = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon - menu bar only
        NSApp.setActivationPolicy(.accessory)

        // Initialize components
        preferences = Preferences()
        rateLimiter = RateLimiter(preferences: preferences)
        feedback = Feedback(preferences: preferences)
        eventTap = EventTap(rateLimiter: rateLimiter, feedback: feedback, preferences: preferences)

        // Check initial permission state (try to create event tap)
        hasAccessibilityPermission = eventTap.checkPermission()

        // Setup menu bar
        setupMenuBar()

        // Start event tap if enabled and permitted
        if preferences.isEnabled && hasAccessibilityPermission {
            _ = eventTap.start()
        }

        // Check permission when app becomes active (user returns from System Settings)
        NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkPermissionState()
        }
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            updateStatusIcon()
            button.action = #selector(togglePopover)
            button.target = self
        }

        popover = NSPopover()
        popover.contentSize = NSSize(width: 280, height: 420)
        popover.behavior = .transient
        updatePopoverContent()
    }

    private func updatePopoverContent() {
        popover.contentViewController = NSHostingController(
            rootView: MenuBarView(
                preferences: preferences,
                hasAccessibilityPermission: Binding(
                    get: { [weak self] in self?.hasAccessibilityPermission ?? false },
                    set: { _ in }
                ),
                onToggle: { [weak self] enabled in
                    self?.handleToggle(enabled)
                }
            )
        )
    }

    private func handleToggle(_ enabled: Bool) {
        if enabled {
            if eventTap.start() {
                hasAccessibilityPermission = true
            } else {
                preferences.isEnabled = false
            }
        } else {
            eventTap.stop()
        }
        updateStatusIcon()
    }

    private func checkPermissionState() {
        let currentState = eventTap.checkPermission()
        if currentState != hasAccessibilityPermission {
            hasAccessibilityPermission = currentState
            updatePopoverContent()

            // Auto-start if permission was just granted and should be enabled
            if currentState && preferences.isEnabled {
                _ = eventTap.start()
            }
        }
    }

    private func updateStatusIcon() {
        if let button = statusItem.button {
            let iconName = preferences.isEnabled ? "tortoise.fill" : "hare"
            button.image = NSImage(systemSymbolName: iconName, accessibilityDescription: "Typewriter Mode")
        }
    }

    @objc private func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
}
