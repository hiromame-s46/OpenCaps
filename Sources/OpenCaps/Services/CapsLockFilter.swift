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
    private var runLoopSource: CFRunLoopSource?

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

        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: capsLockFilterCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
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
        runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)

        guard CGEvent.tapIsEnabled(tap: eventTap) else {
            stop()
            updateState(.unavailable)
            return .unavailable
        }

        updateState(.active)
        return .active
    }

    func stop() {
        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            CFMachPortInvalidate(eventTap)
        }
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
        state = .inactive
    }

    private func updateState(_ newState: CapsLockFilterState) {
        guard state != newState else { return }
        state = newState
        onStateChange?(newState)
    }

    fileprivate func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            guard let eventTap else {
                updateState(.unavailable)
                return Unmanaged.passUnretained(event)
            }
            CGEvent.tapEnable(tap: eventTap, enable: true)
            let reenabled = CGEvent.tapIsEnabled(tap: eventTap)
            if !reenabled {
                updateState(.unavailable)
            } else if state != .active {
                updateState(.active)
            }
            return Unmanaged.passUnretained(event)
        }

        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        event.flags = CapsLockEventPolicy.sanitizedFlags(event.flags)

        if CapsLockEventPolicy.shouldSuppress(eventType: type, keyCode: keyCode) {
            onCapsLockKey?()
            return nil
        }

        return Unmanaged.passUnretained(event)
    }
}

private let capsLockFilterCallback: CGEventTapCallBack = { _, type, event, userInfo in
    guard let userInfo else {
        return Unmanaged.passUnretained(event)
    }
    let filter = Unmanaged<CapsLockFilter>.fromOpaque(userInfo).takeUnretainedValue()
    return filter.handle(type: type, event: event)
}
