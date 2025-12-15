import AppKit
import Combine

final class Feedback {
    private var shakeWindow: NSWindow?
    private var shakeView: NSView?
    private let preferences: Preferences
    private var cancellables = Set<AnyCancellable>()

    init(preferences: Preferences) {
        self.preferences = preferences
        setupShakeWindow()

        // Update flash color when preference changes
        preferences.$flashColor
            .sink { [weak self] color in
                self?.updateFlashColor(color)
            }
            .store(in: &cancellables)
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

        let shakeView = NSView(frame: screen.frame)
        shakeView.wantsLayer = true
        shakeView.layer?.backgroundColor = preferences.flashColor.cgColor
        window.contentView = shakeView

        self.shakeView = shakeView
        self.shakeWindow = window
    }

    private func updateFlashColor(_ color: NSColor) {
        shakeView?.layer?.backgroundColor = color.cgColor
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
        guard let window = shakeWindow, let screen = NSScreen.main else { return }

        // Update color before showing
        shakeView?.layer?.backgroundColor = preferences.flashColor.cgColor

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
