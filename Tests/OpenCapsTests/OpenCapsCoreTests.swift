import CoreGraphics
import Foundation
import Testing
@testable import OpenCapsCore

@Suite("LeasePolicy")
struct LeasePolicyTests {
    private let now = Date(timeIntervalSince1970: 1_000)

    @Test("active lease within TTL")
    func activeLeaseWithinTTL() {
        let fresh = now.addingTimeInterval(-1)
        #expect(LeasePolicy.isActive(contents: "1", modifiedAt: fresh, now: now))
        #expect(LeasePolicy.isActive(contents: " 1\n", modifiedAt: fresh, now: now))
        #expect(LeasePolicy.isActive(contents: "1", modifiedAt: now.addingTimeInterval(-4), now: now))
    }

    @Test("stale lease is inactive")
    func staleLeaseIsInactive() {
        let stale = now.addingTimeInterval(-4.01)
        #expect(!LeasePolicy.isActive(contents: "1", modifiedAt: stale, now: now))
    }

    @Test("inactive or missing lease")
    func inactiveOrMissingLease() {
        #expect(!LeasePolicy.isActive(contents: "0", modifiedAt: now, now: now))
        #expect(!LeasePolicy.isActive(contents: "", modifiedAt: now, now: now))
        #expect(!LeasePolicy.isActive(contents: nil, modifiedAt: now, now: now))
        #expect(!LeasePolicy.isActive(contents: "1", modifiedAt: nil, now: now))
        #expect(!LeasePolicy.isActive(contents: "11", modifiedAt: now, now: now))
    }

    @Test("slight future skew tolerated")
    func slightFutureSkewTolerated() {
        let future = now.addingTimeInterval(0.5)
        #expect(LeasePolicy.isActive(contents: "1", modifiedAt: future, now: now))
        let wayFuture = now.addingTimeInterval(2)
        #expect(!LeasePolicy.isActive(contents: "1", modifiedAt: wayFuture, now: now))
    }
}

@Suite("TimerPolicy")
struct TimerPolicyTests {
    @Test("end date only for positive minutes")
    func endDateOnlyForPositiveMinutes() {
        let now = Date(timeIntervalSince1970: 100)
        #expect(TimerPolicy.endDate(now: now, minutes: 0) == nil)
        #expect(TimerPolicy.endDate(now: now, minutes: 15) == now.addingTimeInterval(900))
        #expect(TimerPolicy.endDate(now: now, minutes: 480) == now.addingTimeInterval(28_800))
    }

    @Test("remaining seconds rounds up and clamps")
    func remainingSecondsRoundsUpAndClamps() {
        let now = Date(timeIntervalSince1970: 100)
        let end = Date(timeIntervalSince1970: 110.2)
        #expect(TimerPolicy.remainingSeconds(now: now, endDate: end) == 11)
        #expect(TimerPolicy.remainingSeconds(now: end, endDate: end) == 0)
        #expect(TimerPolicy.remainingSeconds(now: Date(timeIntervalSince1970: 200), endDate: end) == 0)
    }

    @Test("should fire at or after end date")
    func shouldFire() {
        let end = Date(timeIntervalSince1970: 50)
        #expect(!TimerPolicy.shouldFire(now: Date(timeIntervalSince1970: 49.9), endDate: end))
        #expect(TimerPolicy.shouldFire(now: end, endDate: end))
        #expect(TimerPolicy.shouldFire(now: Date(timeIntervalSince1970: 51), endDate: end))
    }

    @Test("format remaining")
    func formatRemaining() {
        #expect(TimerPolicy.formatRemaining(0) == "0:00")
        #expect(TimerPolicy.formatRemaining(59) == "0:59")
        #expect(TimerPolicy.formatRemaining(60) == "1:00")
        #expect(TimerPolicy.formatRemaining(3_599) == "59:59")
        #expect(TimerPolicy.formatRemaining(3_600) == "1:00:00")
        #expect(TimerPolicy.formatRemaining(28_800) == "8:00:00")
        #expect(TimerPolicy.formatRemaining(-5) == "0:00")
    }

    @Test("auto off options")
    func autoOffOptions() {
        #expect(AutoOffOptions.all.map(\.minutes) == [0, 15, 30, 60, 120, 240, 480])
        #expect(AutoOffOptions.label(for: 0) == "オフ")
        #expect(AutoOffOptions.label(for: 60) == "1時間")
        #expect(AutoOffOptions.isValid(480))
        #expect(!AutoOffOptions.isValid(45))
        #expect(AutoOffOptions.homeShortlist.map(\.minutes) == [0, 30, 60, 120])
        for option in AutoOffOptions.all {
            #expect(option.id == option.minutes)
        }
    }
}

@Suite("CapsLockEventPolicy")
struct CapsLockEventPolicyTests {
    @Test("strips only alpha shift")
    func stripsOnlyAlphaShift() {
        let flags: CGEventFlags = [.maskAlphaShift, .maskShift, .maskNumericPad]
        let sanitized = CapsLockEventPolicy.sanitizedFlags(flags)
        #expect(!sanitized.contains(.maskAlphaShift))
        #expect(sanitized.contains(.maskShift))
        #expect(sanitized.contains(.maskNumericPad))
    }

    @Test("leaves other flags untouched")
    func leavesOtherFlagsUntouched() {
        let flags: CGEventFlags = [.maskShift, .maskControl]
        #expect(CapsLockEventPolicy.sanitizedFlags(flags) == flags)
    }

    @Test("suppresses Caps Lock flagsChanged only")
    func suppressesCapsLockFlagsChangedOnly() {
        #expect(CapsLockEventPolicy.shouldSuppress(eventType: .flagsChanged, keyCode: 57))
        #expect(!CapsLockEventPolicy.shouldSuppress(eventType: .flagsChanged, keyCode: 56))
        #expect(!CapsLockEventPolicy.shouldSuppress(eventType: .keyDown, keyCode: 57))
        #expect(!CapsLockEventPolicy.shouldSuppress(eventType: .keyUp, keyCode: 57))
    }
}

@Suite("SleepStateParser")
struct SleepStateParserTests {
    @Test("parses pmset output")
    func parsesPMSetOutput() {
        let disabled = """
        System-wide power settings:
        Currently in use:
         lidwake              1
         SleepDisabled        1
        """
        let enabled = """
        System-wide power settings:
        Currently in use:
         SleepDisabled        0
        """
        #expect(SleepStateParser.sleepDisabled(fromPMSetOutput: disabled) == true)
        #expect(SleepStateParser.sleepDisabled(fromPMSetOutput: enabled) == false)
        #expect(SleepStateParser.sleepDisabled(fromPMSetOutput: "Currently in use:\n lidwake 1") == nil)
    }

    @Test("tolerates tabs and indentation")
    func toleratesTabsAndIndentation() {
        let output = "\tSleepDisabled\t1\n"
        #expect(SleepStateParser.sleepDisabled(fromPMSetOutput: output) == true)
    }
}

@Suite("Release")
struct ReleaseTests {
    @Test("Only newer stable versions and matching zip digests are accepted")
    func versionAndAsset() throws {
        let json = #"""
        {"tag_name":"v1.10.0","assets":[{"name":"OpenCaps-1.10.0.zip","digest":"sha256:abc"}],"draft":false,"prerelease":false}
        """#
        let release = try JSONDecoder().decode(Release.self, from: Data(json.utf8))
        #expect(release.isNewer(than: "1.9.9"))
        #expect(!release.isNewer(than: "1.10.0"))
        #expect(!release.isNewer(than: "2.0.0"))
        #expect(release.matchesArchive(sha256: "abc"))
        #expect(!release.matchesArchive(sha256: "def"))
        for invalid in ["v2.0.0-beta", "v2.0", "v2.0.0/../"] {
            let data = Data(json.replacingOccurrences(of: "v1.10.0", with: invalid).utf8)
            let candidate = try JSONDecoder().decode(Release.self, from: data)
            #expect(!candidate.isNewer(than: "1.0.0"))
        }
    }
}
