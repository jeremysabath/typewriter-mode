import Foundation
import Combine
import AppKit

enum Mode: String, CaseIterable {
    case soft = "soft"
    case hard = "hard"

    var displayName: String {
        switch self {
        case .soft: return "Soft"
        case .hard: return "Hard"
        }
    }

    var description: String {
        switch self {
        case .soft: return "Feedback only, keystrokes pass through"
        case .hard: return "Blocks keystrokes that exceed limit"
        }
    }
}

struct SoundOption: Identifiable, Hashable {
    let id: String
    let name: String
    let systemName: String?

    static let options: [SoundOption] = [
        SoundOption(id: "Tink", name: "Tink", systemName: "Tink"),
        SoundOption(id: "Pop", name: "Pop", systemName: "Pop"),
        SoundOption(id: "Blow", name: "Blow", systemName: "Blow"),
        SoundOption(id: "Bottle", name: "Bottle", systemName: "Bottle"),
        SoundOption(id: "Frog", name: "Frog", systemName: "Frog"),
        SoundOption(id: "Funk", name: "Funk", systemName: "Funk"),
        SoundOption(id: "Glass", name: "Glass", systemName: "Glass"),
        SoundOption(id: "Morse", name: "Morse", systemName: "Morse"),
        SoundOption(id: "Ping", name: "Ping", systemName: "Ping"),
        SoundOption(id: "Purr", name: "Purr", systemName: "Purr"),
        SoundOption(id: "Sosumi", name: "Sosumi", systemName: "Sosumi"),
        SoundOption(id: "Submarine", name: "Submarine", systemName: "Submarine"),
        SoundOption(id: "none", name: "None", systemName: nil),
    ]
}

final class Preferences: ObservableObject {
    private enum Keys {
        static let isEnabled = "isEnabled"
        static let delayMs = "delayMs"
        static let mode = "mode"
        static let soundId = "soundId"
        static let soundVolume = "soundVolume"
        static let flashColorRed = "flashColorRed"
        static let flashColorGreen = "flashColorGreen"
        static let flashColorBlue = "flashColorBlue"
        static let flashColorAlpha = "flashColorAlpha"
    }

    @Published var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: Keys.isEnabled)
        }
    }

    @Published var delayMs: Int {
        didSet {
            UserDefaults.standard.set(delayMs, forKey: Keys.delayMs)
        }
    }

    @Published var mode: Mode {
        didSet {
            UserDefaults.standard.set(mode.rawValue, forKey: Keys.mode)
        }
    }

    @Published var soundId: String {
        didSet {
            UserDefaults.standard.set(soundId, forKey: Keys.soundId)
        }
    }

    @Published var soundVolume: Float {
        didSet {
            UserDefaults.standard.set(soundVolume, forKey: Keys.soundVolume)
        }
    }

    @Published var flashColor: NSColor {
        didSet {
            UserDefaults.standard.set(Double(flashColor.redComponent), forKey: Keys.flashColorRed)
            UserDefaults.standard.set(Double(flashColor.greenComponent), forKey: Keys.flashColorGreen)
            UserDefaults.standard.set(Double(flashColor.blueComponent), forKey: Keys.flashColorBlue)
            UserDefaults.standard.set(Double(flashColor.alphaComponent), forKey: Keys.flashColorAlpha)
        }
    }

    init() {
        self.isEnabled = UserDefaults.standard.object(forKey: Keys.isEnabled) as? Bool ?? false
        self.delayMs = UserDefaults.standard.object(forKey: Keys.delayMs) as? Int ?? 100

        let modeRaw = UserDefaults.standard.string(forKey: Keys.mode) ?? "hard"
        self.mode = Mode(rawValue: modeRaw) ?? .hard

        self.soundId = UserDefaults.standard.string(forKey: Keys.soundId) ?? "Tink"
        self.soundVolume = UserDefaults.standard.object(forKey: Keys.soundVolume) as? Float ?? 0.5

        let red = UserDefaults.standard.object(forKey: Keys.flashColorRed) as? Double ?? 1.0
        let green = UserDefaults.standard.object(forKey: Keys.flashColorGreen) as? Double ?? 0.0
        let blue = UserDefaults.standard.object(forKey: Keys.flashColorBlue) as? Double ?? 0.0
        let alpha = UserDefaults.standard.object(forKey: Keys.flashColorAlpha) as? Double ?? 0.03
        self.flashColor = NSColor(red: red, green: green, blue: blue, alpha: alpha)
    }

    static let delayPresets: [(name: String, ms: Int)] = [
        ("50ms", 50),
        ("100ms", 100),
        ("150ms", 150),
        ("200ms", 200)
    ]
}
