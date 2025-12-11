import AppKit

final class Feedback {
    private var shakeWindow: NSWindow?
    private let sound: NSSound?

    init() {
        self.sound = NSSound(named: "Tink")
        setupShakeWindow()
    }

    private func setupShakeWindow() {
        guard let screen = NSScreen.main else { return }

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

        // Create a semi-transparent view for the shake effect
        let shakeView = NSView(frame: screen.frame)
        shakeView.wantsLayer = true
        shakeView.layer?.backgroundColor = NSColor.red.withAlphaComponent(0.03).cgColor
        window.contentView = shakeView

        self.shakeWindow = window
    }

    func trigger() {
        playSound()
        shakeScreen()
    }

    private func playSound() {
        sound?.stop()
        sound?.play()
    }

    private func shakeScreen() {
        guard let window = shakeWindow, let screen = NSScreen.main else { return }

        window.setFrame(screen.frame, display: false)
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

        // Hide window after shake completes
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.05) { [weak self] in
            self?.shakeWindow?.orderOut(nil)
        }
    }
}
