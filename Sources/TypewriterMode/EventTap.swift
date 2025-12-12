import CoreGraphics
import AppKit

final class EventTap {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private let rateLimiter: RateLimiter
    private let feedback: Feedback
    private let preferences: Preferences

    init(rateLimiter: RateLimiter, feedback: Feedback, preferences: Preferences) {
        self.rateLimiter = rateLimiter
        self.feedback = feedback
        self.preferences = preferences
    }

    func start() -> Bool {
        guard eventTap == nil else { return true }

        // Try to create the event tap - this is the real permission check
        let eventMask = (1 << CGEventType.keyDown.rawValue)

        // Create a mutable pointer to self for the callback
        let selfPtr = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                guard let refcon = refcon else {
                    return Unmanaged.passUnretained(event)
                }

                let eventTap = Unmanaged<EventTap>.fromOpaque(refcon).takeUnretainedValue()
                return eventTap.handleEvent(proxy: proxy, type: type, event: event)
            },
            userInfo: selfPtr
        ) else {
            print("Failed to create event tap. Make sure accessibility permissions are granted.")
            return false
        }

        self.eventTap = tap

        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        self.runLoopSource = runLoopSource
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        return true
    }

    func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }

        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
        }

        eventTap = nil
        runLoopSource = nil
        rateLimiter.reset()
    }

    private func handleEvent(
        proxy: CGEventTapProxy,
        type: CGEventType,
        event: CGEvent
    ) -> Unmanaged<CGEvent>? {
        // Handle tap disabled by timeout - re-enable it
        if type == .tapDisabledByTimeout {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }

        // Only process if enabled
        guard preferences.isEnabled else {
            return Unmanaged.passUnretained(event)
        }

        // Let modifier key combinations pass through (Cmd, Ctrl, Option)
        let flags = event.flags
        let hasModifier = flags.contains(.maskCommand) ||
                         flags.contains(.maskControl) ||
                         flags.contains(.maskAlternate)

        if hasModifier {
            return Unmanaged.passUnretained(event)
        }

        // Rate limit check
        if rateLimiter.shouldAllow() {
            return Unmanaged.passUnretained(event)
        } else {
            // Keystroke was too fast - trigger feedback
            DispatchQueue.main.async { [weak self] in
                self?.feedback.trigger()
            }
            // In soft mode, let the keystroke through anyway
            // In hard mode, block it
            if preferences.mode == .soft {
                return Unmanaged.passUnretained(event)
            }
            return nil
        }
    }

    func checkPermission() -> Bool {
        // Try creating a tap to test permission
        let testMask = (1 << CGEventType.keyDown.rawValue)
        if let testTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(testMask),
            callback: { _, _, event, _ in Unmanaged.passUnretained(event) },
            userInfo: nil
        ) {
            CGEvent.tapEnable(tap: testTap, enable: false)
            return true
        }
        return false
    }
}
