import AppKit

final class Feedback {
    private var shakeWindow: NSWindow?
    private let preferences: Preferences

    init(preferences: Preferences) {
        self.preferences = preferences
        // Window is now created lazily in shakeScreen(), not here
    }

    func trigger() {
        playSound()
        shakeScreen()
    }

    private func playSound() {
        guard preferences.soundId != "none" else { return }
        if let sound = NSSound(named: NSSound.Name(preferences.soundId)) {
            sound.stop()
            sound.volume = preferences.soundVolume
            sound.play()
        }
    }

    private func shakeScreen() {
        guard let screen = NSScreen.main else { return }

        // Create window lazily - this is the key fix
        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        window.level = .screenSaver
        window.backgroundColor = .clear
        window.isOpaque = false
        window.ignoresMouseEvents = true
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let shakeView = NSView(frame: screen.frame)
        shakeView.wantsLayer = true
        shakeView.layer?.backgroundColor = preferences.flashColor.cgColor
        window.contentView = shakeView

        self.shakeWindow = window
        window.orderFront(nil)

        let originalFrame = screen.frame
        let shakeOffsets: [CGFloat] = [-8, 8, -6, 6, -4, 4, -2, 2, 0]
        let shakeDuration: TimeInterval = 0.03

        var delay: TimeInterval = 0
        for offset in shakeOffsets {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                var frame = originalFrame
                frame.origin.x += offset
                self?.shakeWindow?.setFrame(frame, display: true)
            }
            delay += shakeDuration
        }

        // Destroy window after shake completes - don't keep it around
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.05) { [weak self] in
            self?.shakeWindow?.orderOut(nil)
            self?.shakeWindow = nil  // Release the window
        }
    }
}
