import Foundation

public enum AppInfo {
    public static let appName = "OpenCaps"
    public static let bundleIdentifier = "com.opencaps.app"
    public static let version = "1.0.0"
    public static let build = "1"

    public static let helperLabel = "com.opencaps.helper"
    public static let helperInstallPath = "/Library/PrivilegedHelperTools/com.opencaps.helper"
    public static let daemonPlistPath = "/Library/LaunchDaemons/com.opencaps.helper.plist"
    public static let supportDirectory = "/Library/Application Support/OpenCaps"
    public static let leasePath = "/Library/Application Support/OpenCaps/awake-lease"
    public static let logDirectory = "/Library/Logs/OpenCaps"

    /// A heartbeat older than this is treated as "the app is gone".
    public static let leaseMaxAge: TimeInterval = 4.0
    public static let leaseActiveContents = "1"
    public static let leaseInactiveContents = "0"
}
