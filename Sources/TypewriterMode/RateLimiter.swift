import Foundation

final class RateLimiter {
    private var lastKeystrokeTime: Date?
    private let preferences: Preferences

    init(preferences: Preferences) {
        self.preferences = preferences
    }

    func shouldAllow() -> Bool {
        let minInterval = Double(preferences.delayMs)
        let now = Date()

        guard let last = lastKeystrokeTime else {
            lastKeystrokeTime = now
            return true
        }

        let elapsed = now.timeIntervalSince(last) * 1000

        // Reset timer on every keystroke (debounce)
        lastKeystrokeTime = now

        // Only allow if enough time has passed since last keystroke
        return elapsed >= minInterval
    }

    func reset() {
        lastKeystrokeTime = nil
    }
}
