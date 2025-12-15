import SwiftUI

struct MenuBarView: View {
    @ObservedObject var preferences: Preferences
    @Binding var hasAccessibilityPermission: Bool
    let onToggle: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !hasAccessibilityPermission {
                permissionWarning
            }

            toggleSection

            Divider()

            modeSection

            Divider()

            speedSection

            Divider()

            feedbackSection

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(12)
        .frame(width: 260)
    }

    private var permissionWarning: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                Text("Permission Required")
                    .font(.headline)
            }

            Text("Enable Accessibility in System Settings > Privacy & Security")
                .font(.caption)
                .foregroundColor(.secondary)

            Button("Open System Settings") {
                openAccessibilitySettings()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)

            Divider()
        }
    }

    private var toggleSection: some View {
        Toggle(isOn: Binding(
            get: { preferences.isEnabled },
            set: { newValue in
                preferences.isEnabled = newValue
                onToggle(newValue)
            }
        )) {
            HStack {
                Image(systemName: preferences.isEnabled ? "tortoise.fill" : "hare.fill")
                Text(preferences.isEnabled ? "Enabled" : "Disabled")
            }
        }
        .toggleStyle(.switch)
        .disabled(!hasAccessibilityPermission)
    }

    private var modeSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Mode")
                .font(.headline)

            Picker("", selection: $preferences.mode) {
                ForEach(Mode.allCases, id: \.self) { mode in
                    Text(mode.displayName).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            Text(preferences.mode.description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var speedSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Delay")
                    .font(.headline)
                Spacer()
                Text("\(preferences.delayMs) ms")
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.secondary)
            }

            Slider(
                value: Binding(
                    get: { Double(preferences.delayMs) },
                    set: { preferences.delayMs = Int($0) }
                ),
                in: 30...300,
                step: 10
            )

            HStack(spacing: 8) {
                ForEach(Preferences.delayPresets, id: \.ms) { preset in
                    Button(preset.name) {
                        preferences.delayMs = preset.ms
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .opacity(preferences.delayMs == preset.ms ? 1.0 : 0.6)
                }
            }
        }
    }

    private var feedbackSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Feedback")
                .font(.headline)

            HStack {
                Text("Sound")
                    .font(.subheadline)
                Spacer()
                Picker("", selection: Binding(
                    get: { preferences.soundId },
                    set: { newValue in
                        preferences.soundId = newValue
                        // Preview the sound
                        if newValue != "none" {
                            if let sound = NSSound(named: NSSound.Name(newValue)) {
                                sound.volume = preferences.soundVolume
                                sound.play()
                            }
                        }
                    }
                )) {
                    ForEach(SoundOption.options) { option in
                        Text(option.name).tag(option.id)
                    }
                }
                .frame(width: 120)
            }

            HStack {
                Text("Volume")
                    .font(.subheadline)
                Slider(
                    value: $preferences.soundVolume,
                    in: 0...1,
                    onEditingChanged: { editing in
                        if !editing {
                            // Preview sound when slider stops
                            if preferences.soundId != "none" {
                                if let sound = NSSound(named: NSSound.Name(preferences.soundId)) {
                                    sound.volume = preferences.soundVolume
                                    sound.play()
                                }
                            }
                        }
                    }
                )
            }

            HStack {
                Text("Flash Color")
                    .font(.subheadline)
                Spacer()
                Button(action: {
                    let panel = NSColorPanel.shared
                    panel.color = preferences.flashColor
                    panel.setTarget(nil)
                    panel.setAction(nil)
                    panel.isContinuous = true
                    panel.showsAlpha = true
                    NSApp.orderFrontColorPanel(nil)

                    // Observe color changes
                    NotificationCenter.default.addObserver(
                        forName: NSColorPanel.colorDidChangeNotification,
                        object: panel,
                        queue: .main
                    ) { _ in
                        preferences.flashColor = panel.color
                    }
                }) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(nsColor: preferences.flashColor.withAlphaComponent(1.0)))
                        .frame(width: 24, height: 24)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.secondary.opacity(0.5), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
}
