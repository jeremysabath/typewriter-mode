import Foundation

final class RateLimiter {
    private var lastKeystrokeTime: Date?
    private var fastStrokeCount: Int = 0
    private let preferences: Preferences

    // Number of consecutive fast strokes before triggering warning
    private let triggerThreshold = 3

    init(preferences: Preferences) {
        self.preferences = preferences
    }

    func shouldAllow() -> Bool {
        let minInterval = Double(preferences.delayMs)
        let now = Date()

        guard let last = lastKeystrokeTime else {
            lastKeystrokeTime = now
            fastStrokeCount = 0
            return true
        }

        let elapsed = now.timeIntervalSince(last) * 1000
        lastKeystrokeTime = now

        if elapsed >= minInterval {
            // Slow enough - reset counter
            fastStrokeCount = 0
            return true
        }

        // Too fast - increment counter
        fastStrokeCount += 1

        // Only trigger on 3rd+ consecutive fast stroke
        if fastStrokeCount >= triggerThreshold {
            return false
        }

        // First two fast strokes are forgiven
        return true
    }

    func reset() {
        lastKeystrokeTime = nil
        fastStrokeCount = 0
    }
}
