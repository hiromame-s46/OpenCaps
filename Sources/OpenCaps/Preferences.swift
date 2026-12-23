import Foundation
import OpenCapsCore

enum Preferences {
    private enum Key {
        static let preventAllCaps = "PreventAllCaps"
        static let keepDisplayAwake = "KeepDisplayAwake"
        static let autoOffMinutes = "AutoOffMinutes"
        static let autoOffEndsAt = "AutoOffEndsAt"
        static let launchAtLogin = "LaunchAtLogin"
        static let didCompleteOnboarding = "DidCompleteOnboarding"
    }

    private static let defaults = UserDefaults.standard

    static func registerDefaults() {
        defaults.register(defaults: [
            Key.preventAllCaps: true,
            Key.keepDisplayAwake: false,
            Key.autoOffMinutes: 0,
            Key.launchAtLogin: true,
            Key.didCompleteOnboarding: false
        ])
    }

    static var menuOnly: Bool {
        get { defaults.bool(forKey: "MenuOnly") }
        set { defaults.set(newValue, forKey: "MenuOnly") }
    }

    static var preventAllCaps: Bool {
        get { defaults.bool(forKey: Key.preventAllCaps) }
        set { defaults.set(newValue, forKey: Key.preventAllCaps) }
    }

    static var keepDisplayAwake: Bool {
        get { defaults.bool(forKey: Key.keepDisplayAwake) }
        set { defaults.set(newValue, forKey: Key.keepDisplayAwake) }
    }

    static var autoOffMinutes: Int {
        get {
            let stored = defaults.integer(forKey: Key.autoOffMinutes)
            return AutoOffOptions.isValid(stored) ? stored : 0
        }
        set { defaults.set(newValue, forKey: Key.autoOffMinutes) }
    }

    static var autoOffEndsAt: Date? {
        get { defaults.object(forKey: Key.autoOffEndsAt) as? Date }
        set {
            if let newValue {
                defaults.set(newValue, forKey: Key.autoOffEndsAt)
            } else {
                defaults.removeObject(forKey: Key.autoOffEndsAt)
            }
        }
    }

    static var launchAtLogin: Bool {
        get { defaults.bool(forKey: Key.launchAtLogin) }
        set { defaults.set(newValue, forKey: Key.launchAtLogin) }
    }

    static var didCompleteOnboarding: Bool {
        get { defaults.bool(forKey: Key.didCompleteOnboarding) }
        set { defaults.set(newValue, forKey: Key.didCompleteOnboarding) }
    }
}
