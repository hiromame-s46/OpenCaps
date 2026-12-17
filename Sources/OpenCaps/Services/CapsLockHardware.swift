import Darwin
import Foundation
import IOKit
import IOKit.hidsystem

enum CapsLockSetResult: Equatable {
    case changed(Bool)
    case unavailable
    case writeFailed(Bool)
    case verificationFailed(target: Bool, actual: Bool?)
}

enum CapsLockHIDSystem {
    static func openConnection() -> io_connect_t? {
        let service = IOServiceGetMatchingService(
            kIOMainPortDefault,
            IOServiceMatching(kIOHIDSystemClass)
        )
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }

        var connection: io_connect_t = 0
        guard IOServiceOpen(
            service,
            mach_task_self_,
            UInt32(kIOHIDParamConnectType),
            &connection
        ) == KERN_SUCCESS else {
            return nil
        }
        return connection
    }

    static func readState(connection: io_connect_t) -> Bool? {
        var state = false
        guard IOHIDGetModifierLockState(
            connection,
            Int32(kIOHIDCapsLockState),
            &state
        ) == KERN_SUCCESS else {
            return nil
        }
        return state
    }

    static func setState(_ state: Bool, connection: io_connect_t) -> Bool {
        IOHIDSetModifierLockState(
            connection,
            Int32(kIOHIDCapsLockState),
            state
        ) == KERN_SUCCESS
    }
}

/// Reads the physical Caps Lock modifier-lock state (the same state that lights the LED).
final class SystemCapsLockStateReader {
    private let lock = NSLock()
    private var connection: io_connect_t = 0

    deinit {
        if connection != 0 {
            IOServiceClose(connection)
        }
    }

    func currentState() -> Bool? {
        lock.lock()
        defer { lock.unlock() }

        if connection == 0 {
            connection = CapsLockHIDSystem.openConnection() ?? 0
        }
        guard connection != 0 else { return nil }

        if let state = CapsLockHIDSystem.readState(connection: connection) {
            return state
        }

        IOServiceClose(connection)
        connection = CapsLockHIDSystem.openConnection() ?? 0
        guard connection != 0 else { return nil }
        return CapsLockHIDSystem.readState(connection: connection)
    }
}

enum SystemCapsLockController {
    static func set(_ target: Bool) -> CapsLockSetResult {
        guard let connection = CapsLockHIDSystem.openConnection() else {
            return .unavailable
        }
        defer { IOServiceClose(connection) }

        guard CapsLockHIDSystem.setState(target, connection: connection) else {
            return .writeFailed(target)
        }

        var consecutiveMatches = 0
        var actual: Bool?
        for attempt in 0..<25 {
            actual = CapsLockHIDSystem.readState(connection: connection)
            if actual == target {
                consecutiveMatches += 1
                if consecutiveMatches >= 3 {
                    return .changed(target)
                }
            } else {
                consecutiveMatches = 0
            }
            if attempt < 24 {
                usleep(20_000)
            }
        }
        return .verificationFailed(target: target, actual: actual)
    }
}
