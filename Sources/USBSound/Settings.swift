import Foundation
import AppKit
import Combine

enum SoundChoice: Equatable {
    case system(String)      // name without extension, in /System/Library/Sounds
    case custom(URL)         // user-picked file (security-scoped bookmark stored separately)

    var displayName: String {
        switch self {
        case .system(let n): return n
        case .custom(let u): return u.lastPathComponent
        }
    }
}

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var enabled: Bool {
        didSet { defaults.set(enabled, forKey: "enabled") }
    }
    @Published var connectSound: SoundChoice {
        didSet { persist(connectSound, key: "connectSound", bookmarkKey: "connectBookmark") }
    }
    @Published var disconnectSound: SoundChoice {
        didSet { persist(disconnectSound, key: "disconnectSound", bookmarkKey: "disconnectBookmark") }
    }
    @Published var lastEvent: String = ""
    @Published var launchAtLogin: Bool {
        didSet {
            guard launchAtLogin != oldValue else { return }
            do {
                try LaunchAtLogin.set(launchAtLogin)
            } catch {
                NSLog("LaunchAtLogin failed: \(error)")
                // Revert UI if registration failed.
                if launchAtLogin != LaunchAtLogin.isEnabled {
                    DispatchQueue.main.async { self.launchAtLogin = LaunchAtLogin.isEnabled }
                }
            }
        }
    }

    private let defaults = UserDefaults.standard

    private init() {
        self.enabled = defaults.object(forKey: "enabled") as? Bool ?? true
        self.connectSound = AppSettings.load(key: "connectSound", bookmarkKey: "connectBookmark",
                                             defaultSystem: "Glass")
        self.disconnectSound = AppSettings.load(key: "disconnectSound", bookmarkKey: "disconnectBookmark",
                                                defaultSystem: "Bottle")
        self.launchAtLogin = LaunchAtLogin.isEnabled
    }

    func recordEvent(connected: Bool) {
        let f = DateFormatter(); f.dateFormat = "HH:mm:ss"
        lastEvent = "\(f.string(from: Date())) — \(connected ? "Connected" : "Disconnected")"
    }

    // MARK: - Persistence helpers

    private static func load(key: String, bookmarkKey: String, defaultSystem: String) -> SoundChoice {
        let d = UserDefaults.standard
        if let data = d.data(forKey: bookmarkKey) {
            var stale = false
            if let url = try? URL(resolvingBookmarkData: data,
                                  options: [.withSecurityScope],
                                  relativeTo: nil, bookmarkDataIsStale: &stale) {
                return .custom(url)
            }
        }
        if let name = d.string(forKey: key) {
            return .system(name)
        }
        return .system(defaultSystem)
    }

    private func persist(_ choice: SoundChoice, key: String, bookmarkKey: String) {
        switch choice {
        case .system(let name):
            defaults.set(name, forKey: key)
            defaults.removeObject(forKey: bookmarkKey)
        case .custom(let url):
            defaults.removeObject(forKey: key)
            if let data = try? url.bookmarkData(options: [.withSecurityScope],
                                                includingResourceValuesForKeys: nil,
                                                relativeTo: nil) {
                defaults.set(data, forKey: bookmarkKey)
            }
        }
    }

    // MARK: - System sound list

    static var systemSounds: [String] {
        let dir = "/System/Library/Sounds"
        let files = (try? FileManager.default.contentsOfDirectory(atPath: dir)) ?? []
        return files
            .filter { $0.hasSuffix(".aiff") }
            .map { ($0 as NSString).deletingPathExtension }
            .sorted()
    }
}
