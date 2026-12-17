import Foundation

public struct AutoOffOption: Equatable, Identifiable, Sendable {
    public let minutes: Int
    public let label: String

    public var id: Int { minutes }

    public init(minutes: Int, label: String) {
        self.minutes = minutes
        self.label = label
    }
}

public enum AutoOffOptions {
    public static let all: [AutoOffOption] = [
        AutoOffOption(minutes: 0, label: "オフ"),
        AutoOffOption(minutes: 15, label: "15分"),
        AutoOffOption(minutes: 30, label: "30分"),
        AutoOffOption(minutes: 60, label: "1時間"),
        AutoOffOption(minutes: 120, label: "2時間"),
        AutoOffOption(minutes: 240, label: "4時間"),
        AutoOffOption(minutes: 480, label: "8時間")
    ]

    public static let homeShortlist: [AutoOffOption] = [0, 30, 60, 120].compactMap { minutes in
        all.first { $0.minutes == minutes }
    }

    public static func isValid(_ minutes: Int) -> Bool {
        all.contains { $0.minutes == minutes }
    }

    public static func label(for minutes: Int) -> String {
        all.first { $0.minutes == minutes }?.label ?? "オフ"
    }
}

public enum TimerPolicy {
    public static func endDate(now: Date, minutes: Int) -> Date? {
        guard minutes > 0 else { return nil }
        return now.addingTimeInterval(TimeInterval(minutes) * 60)
    }

    public static func remainingSeconds(now: Date, endDate: Date) -> Int {
        max(0, Int(ceil(endDate.timeIntervalSince(now))))
    }

    public static func shouldFire(now: Date, endDate: Date) -> Bool {
        now >= endDate
    }

    /// Formats seconds as `M:SS` or `H:MM:SS`.
    public static func formatRemaining(_ seconds: Int) -> String {
        let clamped = max(0, seconds)
        let hours = clamped / 3600
        let minutes = (clamped % 3600) / 60
        let secs = clamped % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        }
        return String(format: "%d:%02d", minutes, secs)
    }
}
