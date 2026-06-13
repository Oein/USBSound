import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings

    var body: some View {
        Form {
            Toggle("Enable sounds", isOn: $settings.enabled)
            Toggle("Launch at login", isOn: $settings.launchAtLogin)

            Section("Connect") {
                SoundPicker(choice: $settings.connectSound)
            }
            Section("Disconnect") {
                SoundPicker(choice: $settings.disconnectSound)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460, height: 420)
    }
}

private struct SoundPicker: View {
    @Binding var choice: SoundChoice
    @State private var systemSelection: String = ""

    private let systemSounds = AppSettings.systemSounds

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("System sound", selection: $systemSelection) {
                ForEach(systemSounds, id: \.self) { Text($0).tag($0) }
            }
            .onAppear {
                if case .system(let n) = choice { systemSelection = n }
                else if let first = systemSounds.first { systemSelection = first }
            }
            .onChange(of: systemSelection) { new in
                choice = .system(new)
            }

            HStack {
                Text("Current: \(choice.displayName)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button("Preview") { SoundPlayer.shared.play(choice) }
                Button("Choose File…") { pickFile() }
            }
        }
    }

    private func pickFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.audio]
        if panel.runModal() == .OK, let url = panel.url {
            choice = .custom(url)
        }
    }
}
