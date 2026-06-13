import SwiftUI

@main
struct USBSoundApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var settings = AppSettings.shared

    var body: some Scene {
        MenuBarExtra {
            MenuContent()
                .environmentObject(settings)
        } label: {
            Image(systemName: "cable.connector")
        }
        .menuBarExtraStyle(.window)

        Window("USB Sound Settings", id: "settings") {
            SettingsView()
                .environmentObject(settings)
        }
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var monitor: USBMonitor?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menu bar utility — hide from Dock.
        NSApp.setActivationPolicy(.accessory)
        monitor = USBMonitor()
        monitor?.start()
    }
}
