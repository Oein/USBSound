import Foundation
import IOKit
import IOKit.usb
import AppKit

final class USBMonitor {
    private var notifyPort: IONotificationPortRef?
    private var addedIter: io_iterator_t = 0
    private var removedIter: io_iterator_t = 0
    private var primed = false

    func start() {
        notifyPort = IONotificationPortCreate(kIOMasterPortDefault)
        guard let notifyPort = notifyPort else { return }
        let runLoopSource = IONotificationPortGetRunLoopSource(notifyPort).takeUnretainedValue()
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .defaultMode)

        let matching = IOServiceMatching(kIOUSBDeviceClassName)
        let selfPtr = Unmanaged.passUnretained(self).toOpaque()

        let added: IOServiceMatchingCallback = { userData, iter in
            Unmanaged<USBMonitor>.fromOpaque(userData!).takeUnretainedValue()
                .handle(iter: iter, connected: true)
        }
        let removed: IOServiceMatchingCallback = { userData, iter in
            Unmanaged<USBMonitor>.fromOpaque(userData!).takeUnretainedValue()
                .handle(iter: iter, connected: false)
        }

        IOServiceAddMatchingNotification(notifyPort, kIOMatchedNotification,
                                         matching, added, selfPtr, &addedIter)
        IOServiceAddMatchingNotification(notifyPort, kIOTerminatedNotification,
                                         matching, removed, selfPtr, &removedIter)

        drain(addedIter)
        drain(removedIter)
        primed = true
    }

    private func drain(_ iter: io_iterator_t) {
        while case let dev = IOIteratorNext(iter), dev != 0 { IOObjectRelease(dev) }
    }

    private func handle(iter: io_iterator_t, connected: Bool) {
        var count = 0
        while case let dev = IOIteratorNext(iter), dev != 0 {
            count += 1
            IOObjectRelease(dev)
        }
        guard primed, count > 0 else { return }
        DispatchQueue.main.async {
            AppSettings.shared.recordEvent(connected: connected)
            SoundPlayer.shared.play(connected: connected)
        }
    }
}
