import CoreGraphics

/// The event-tap rules that keep Caps Lock usable as a switch without forcing
/// uppercase typing. Physical state (and the keyboard LED) still toggles; only
/// the alpha-shift modifier on keyboard events is removed.
public enum CapsLockEventPolicy {
    public static let capsLockKeyCode: Int64 = 57

    public static func sanitizedFlags(_ flags: CGEventFlags) -> CGEventFlags {
        var sanitized = flags
        sanitized.remove(.maskAlphaShift)
        return sanitized
    }

    public static func shouldSuppress(eventType: CGEventType, keyCode: Int64) -> Bool {
        eventType == .flagsChanged && keyCode == capsLockKeyCode
    }
}
