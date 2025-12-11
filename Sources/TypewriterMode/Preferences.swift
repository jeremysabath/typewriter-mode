import Foundation
import Combine

final class Preferences: ObservableObject {
    private enum Keys {
        static let isEnabled = "isEnabled"
        static let delayMs = "delayMs"
    }

    @Published var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: Keys.isEnabled)
        }
    }

    // Delay in milliseconds between keystrokes
    @Published var delayMs: Int {
        didSet {
            UserDefaults.standard.set(delayMs, forKey: Keys.delayMs)
        }
    }

    init() {
        self.isEnabled = UserDefaults.standard.object(forKey: Keys.isEnabled) as? Bool ?? false
        // Default 100ms (equivalent to old 120 WPM)
        self.delayMs = UserDefaults.standard.object(forKey: Keys.delayMs) as? Int ?? 100
    }

    // Presets: 100ms in middle, range from 50ms (fast) to 200ms (slow)
    static let delayPresets: [(name: String, ms: Int)] = [
        ("50ms", 50),
        ("100ms", 100),
        ("150ms", 150),
        ("200ms", 200)
    ]
}
