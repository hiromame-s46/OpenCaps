import ApplicationServices
import CoreGraphics
import Foundation
import OpenCapsCore

enum CapsLockFilterState: Equatable {
    case inactive
    case active
    case permissionRequired
    case unavailable
}

/// A local keyboard event filter that removes the Caps Lock modifier from typed
/// events. Caps Lock itself still toggles physically, so it works as a switch.
/// No key codes, characters, or typed text are stored or transmitted.
final class CapsLockFilter {
    var onCapsLockKey: (() -> Void)?
    var onStateChange: ((CapsLockFilterState) -> Void)?

    private(set) var state: CapsLockFilterState = .inactive

    private var eventTap: CFMachPort?
    private var worker: FilterWorker?

    var isActive: Bool {
        guard state == .active, let eventTap else { return false }
        return CGEvent.tapIsEnabled(tap: eventTap)
    }

    deinit {
        stop()
    }

    @discardableResult
    func start(promptForPermission: Bool) -> CapsLockFilterState {
        if isActive { return .active }
        stop()

        let options = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: promptForPermission
        ] as CFDictionary
        guard AXIsProcessTrustedWithOptions(options) else {
            updateState(.permissionRequired)
            return .permissionRequired
        }

        let eventMask: CGEventMask =
            (CGEventMask(1) << CGEventType.flagsChanged.rawValue) |
            (CGEventMask(1) << CGEventType.keyDown.rawValue) |
            (CGEventMask(1) << CGEventType.keyUp.rawValue)

        let worker = FilterWorker(onCapsLockKey: onCapsLockKey)
        worker.onFailure = { [weak self, weak worker] in
            DispatchQueue.main.async { [weak self, weak worker] in
                guard let self, let worker, self.worker === worker else { return }
                self.updateState(.unavailable)
            }
        }
        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: capsLockFilterCallback,
            userInfo: Unmanaged.passUnretained(worker).toOpaque()
        ) else {
            updateState(.unavailable)
            return .unavailable
        }

        guard let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0) else {
            CFMachPortInvalidate(eventTap)
            updateState(.unavailable)
            return .unavailable
        }

        self.eventTap = eventTap
        self.worker = worker
        worker.start(tap: eventTap, source: source)

        guard CGEvent.tapIsEnabled(tap: eventTap) else {
            stop()
            updateState(.unavailable)
            return .unavailable
        }

        updateState(.active)
        return .active
    }

    func stop() {
        worker?.stop()
        worker = nil
        eventTap = nil
        state = .inactive
    }

    private func updateState(_ newState: CapsLockFilterState) {
        guard state != newState else { return }
        state = newState
        onStateChange?(newState)
    }
}

/// The tap must never wait for SwiftUI rendering or main-thread hardware reads.
/// The thread retains the callback context until the tap has been invalidated.
private final class FilterWorker {
    let onCapsLockKey: (() -> Void)?
    var onFailure: (() -> Void)?
    private let finished = DispatchSemaphore(value: 0)
    private var loop: CFRunLoop!
    private var tap: CFMachPort!

    init(onCapsLockKey: (() -> Void)?) {
        self.onCapsLockKey = onCapsLockKey
    }

    func start(tap: CFMachPort, source: CFRunLoopSource) {
        let ready = DispatchSemaphore(value: 0)
        let thread = Thread { [self] in
            self.tap = tap
            loop = CFRunLoopGetCurrent()
            CFRunLoopAddSource(loop, source, .defaultMode)
            CGEvent.tapEnable(tap: tap, enable: true)
            ready.signal()
            CFRunLoopRun()
            CFMachPortInvalidate(tap)
            CFRunLoopRemoveSource(loop, source, .defaultMode)
            finished.signal()
        }
        thread.name = "OpenCaps.Input"
        thread.qualityOfService = .userInteractive
        thread.start()
        ready.wait()
    }

    func stop() {
        let loop = self.loop!
        CFRunLoopPerformBlock(loop, CFRunLoopMode.defaultMode.rawValue) {
            CFRunLoopStop(loop)
        }
        CFRunLoopWakeUp(loop)
        finished.wait()
    }

    func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            CGEvent.tapEnable(tap: tap, enable: true)
            if !CGEvent.tapIsEnabled(tap: tap) { onFailure?() }
            return Unmanaged.passUnretained(event)
        }

        if type == .flagsChanged,
           CapsLockEventPolicy.shouldSuppress(
               eventType: type, keyCode: event.getIntegerValueField(.keyboardEventKeycode)
           ) {
            onCapsLockKey?()
            return nil
        }

        let flags = event.flags
        if flags.contains(.maskAlphaShift) {
            event.flags = CapsLockEventPolicy.sanitizedFlags(flags)
        }
        return Unmanaged.passUnretained(event)
    }
}

private let capsLockFilterCallback: CGEventTapCallBack = { _, type, event, userInfo in
    guard let userInfo else {
        return Unmanaged.passUnretained(event)
    }
    let filter = Unmanaged<FilterWorker>.fromOpaque(userInfo).takeUnretainedValue()
    return filter.handle(type: type, event: event)
}
