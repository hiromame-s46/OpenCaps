import Foundation

/// Decides whether the privileged helper should keep system sleep disabled.
///
/// The app owns the lease file and refreshes its timestamp while Caps Lock is on.
/// If the app quits, crashes, or loses power, the lease goes stale and the helper
/// restores normal sleep automatically.
public enum LeasePolicy {
    public static func isActive(
        contents: String?,
        modifiedAt: Date?,
        now: Date,
        maxAge: TimeInterval = AppInfo.leaseMaxAge
    ) -> Bool {
        guard let contents, let modifiedAt else { return false }
        let value = contents.trimmingCharacters(in: .whitespacesAndNewlines)
        guard value == AppInfo.leaseActiveContents else { return false }
        let age = now.timeIntervalSince(modifiedAt)
        // Small negative ages can happen from filesystem timestamp rounding.
        return age >= -1.0 && age <= maxAge
    }
}

public enum SleepStateParser {
    /// Parses `pmset -g` output for the `SleepDisabled` line.
    public static func sleepDisabled(fromPMSetOutput output: String) -> Bool? {
        for line in output.split(whereSeparator: \.isNewline) {
            let parts = line.split(whereSeparator: { $0 == " " || $0 == "\t" })
            guard parts.count >= 2, parts[0] == "SleepDisabled" else { continue }
            if let value = Int(parts[1]) {
                return value != 0
            }
        }
        return nil
    }
}
