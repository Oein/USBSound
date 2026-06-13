import SwiftUI

struct MenuContent: View {
    @EnvironmentObject var settings: AppSettings
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("USB Sound").font(.headline)
            Toggle("Enabled", isOn: $settings.enabled)

            Divider()

            Text("Connect: \(settings.connectSound.displayName)").font(.caption)
            Text("Disconnect: \(settings.disconnectSound.displayName)").font(.caption)

            if !settings.lastEvent.isEmpty {
                Divider()
                Text(settings.lastEvent).font(.caption).foregroundColor(.secondary)
            }

            Divider()

            Button("Settings…") {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "settings")
            }
            Button("Quit") { NSApp.terminate(nil) }
        }
        .padding(12)
        .frame(width: 240)
    }
}
