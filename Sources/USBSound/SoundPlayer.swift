import AppKit

final class SoundPlayer {
    static let shared = SoundPlayer()
    private var current: NSSound?

    func play(connected: Bool) {
        let settings = AppSettings.shared
        guard settings.enabled else { return }
        let choice = connected ? settings.connectSound : settings.disconnectSound
        play(choice)
    }

    func play(_ choice: SoundChoice) {
        let sound: NSSound?
        switch choice {
        case .system(let name):
            sound = NSSound(named: NSSound.Name(name))
                ?? NSSound(contentsOfFile: "/System/Library/Sounds/\(name).aiff", byReference: true)
        case .custom(let url):
            let didStart = url.startAccessingSecurityScopedResource()
            defer { if didStart { url.stopAccessingSecurityScopedResource() } }
            sound = NSSound(contentsOf: url, byReference: true)
        }
        sound?.play()
        current = sound
    }
}
