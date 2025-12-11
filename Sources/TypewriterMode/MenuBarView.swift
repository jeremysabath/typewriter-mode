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

            speedSection

            Divider()

            presetsSection

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(12)
        .frame(width: 220)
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

            HStack {
                Text("Slower")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("Faster")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }

    private var presetsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Presets")
                .font(.headline)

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

    private func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
}
