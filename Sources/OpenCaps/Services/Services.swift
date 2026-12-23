import AppKit
import Foundation
import IOKit.pwr_mgt
import OpenCapsCore
import ServiceManagement

/// Holds the normal (non-privileged) power assertions. These keep the Mac awake
/// while the lid is open even when the privileged helper is not installed, and
/// add display-sleep prevention when requested.
final class SleepPreventionService {
    private var systemAssertion: IOPMAssertionID = 0
    private var displayAssertion: IOPMAssertionID = 0
    private var activityToken: NSObjectProtocol?

    private(set) var isHoldingSystem = false
    private(set) var isHoldingDisplay = false

    func update(system: Bool, display: Bool) {
        let wantsDisplay = system && display

        if system {
            if !isHoldingSystem {
                var assertionID: IOPMAssertionID = 0
                let result = IOPMAssertionCreateWithName(
                    "PreventUserIdleSystemSleep" as CFString,
                    IOPMAssertionLevel(kIOPMAssertionLevelOn),
                    "OpenCaps: sleep prevention is on" as CFString,
                    &assertionID
                )
                if result == kIOReturnSuccess {
                    systemAssertion = assertionID
                    isHoldingSystem = true
                }
            }
            if activityToken == nil {
                var options: ProcessInfo.ActivityOptions = [.userInitiated, .idleSystemSleepDisabled]
                if wantsDisplay {
                    options.insert(.idleDisplaySleepDisabled)
                }
                activityToken = ProcessInfo.processInfo.beginActivity(
                    options: options,
                    reason: "OpenCaps: sleep prevention is on"
                )
            }
        } else if isHoldingSystem {
            if systemAssertion != 0 {
                IOPMAssertionRelease(systemAssertion)
                systemAssertion = 0
            }
            if let activityToken {
                ProcessInfo.processInfo.endActivity(activityToken)
                self.activityToken = nil
            }
            isHoldingSystem = false
        }

        if wantsDisplay {
            if !isHoldingDisplay {
                var assertionID: IOPMAssertionID = 0
                let result = IOPMAssertionCreateWithName(
                    "PreventUserIdleDisplaySleep" as CFString,
                    IOPMAssertionLevel(kIOPMAssertionLevelOn),
                    "OpenCaps: keep display awake" as CFString,
                    &assertionID
                )
                if result == kIOReturnSuccess {
                    displayAssertion = assertionID
                    isHoldingDisplay = true
                }
            }
        } else if isHoldingDisplay {
            if displayAssertion != 0 {
                IOPMAssertionRelease(displayAssertion)
                displayAssertion = 0
            }
            isHoldingDisplay = false
        }
    }

    func releaseAll() {
        update(system: false, display: false)
    }
}

enum LaunchAtLoginManager {
    static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    static func setEnabled(_ enabled: Bool) throws {
        let service = SMAppService.mainApp
        if enabled {
            if service.status != .enabled {
                try service.register()
            }
        } else {
            if service.status == .enabled || service.status == .requiresApproval {
                try service.unregister()
            }
        }
    }
}

enum HelperOperationResult: Sendable {
    case success
    case cancelled
    case failure(String)
}

struct HelperManager: Sendable {
    private var fileManager: FileManager { FileManager.default }

    var isInstalled: Bool {
        fileManager.isExecutableFile(atPath: AppInfo.helperInstallPath)
            && fileManager.fileExists(atPath: AppInfo.daemonPlistPath)
            && fileManager.fileExists(atPath: AppInfo.supportDirectory)
    }

    var leaseIsWritable: Bool {
        fileManager.isWritableFile(atPath: AppInfo.leasePath)
    }

    /// Updates the lease in place. It is written without `.atomic` on purpose:
    /// the app may only modify the pre-created lease file, not replace it.
    @discardableResult
    func writeLease(_ active: Bool) -> Bool {
        guard isInstalled else { return false }
        let contents = active ? AppInfo.leaseActiveContents : AppInfo.leaseInactiveContents
        do {
            try Data(contents.utf8).write(to: URL(fileURLWithPath: AppInfo.leasePath), options: [])
            return true
        } catch {
            return false
        }
    }

    func readSleepDisabled() -> Bool? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        process.arguments = ["-g"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        do {
            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0,
                  let output = String(data: data, encoding: .utf8) else { return nil }
            return SleepStateParser.sleepDisabled(fromPMSetOutput: output)
        } catch {
            return nil
        }
    }

    func install() -> HelperOperationResult {
        runPrivilegedScript(named: "install-helper.sh", arguments: [NSUserName()])
    }

    func uninstall() -> HelperOperationResult {
        runPrivilegedScript(named: "uninstall-helper.sh", arguments: [])
    }

    private func runPrivilegedScript(named name: String, arguments: [String]) -> HelperOperationResult {
        guard let resourceURL = Bundle.main.resourceURL else {
            return .failure("アプリのリソースが見つかりません。")
        }
        let scriptURL = resourceURL.appendingPathComponent("scripts").appendingPathComponent(name)
        guard fileManager.isExecutableFile(atPath: scriptURL.path) else {
            return .failure("セットアップスクリプトが見つかりません。アプリをインストールし直してください。")
        }

        let commandParts = ["/bin/zsh", Self.shellQuote(scriptURL.path)] + arguments.map(Self.shellQuote)
        let shellCommand = commandParts.joined(separator: " ")
        let appleScript = "do shell script \"\(Self.appleScriptEscaped(shellCommand))\" with administrator privileges"

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", appleScript]
        let outPipe = Pipe()
        let errPipe = Pipe()
        process.standardOutput = outPipe
        process.standardError = errPipe

        do {
            try process.run()
            let outData = outPipe.fileHandleForReading.readDataToEndOfFile()
            let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            let output = String(data: outData, encoding: .utf8) ?? ""
            let errorOutput = String(data: errData, encoding: .utf8) ?? ""

            if process.terminationStatus == 0 {
                return .success
            }
            let combined = (errorOutput + "\n" + output).lowercased()
            if combined.contains("-128") || combined.contains("cancel") || combined.contains("キャンセル") {
                return .cancelled
            }
            let message = errorOutput.trimmingCharacters(in: .whitespacesAndNewlines)
            return .failure(message.isEmpty ? "セットアップに失敗しました。" : message)
        } catch {
            return .failure(error.localizedDescription)
        }
    }

    private static func shellQuote(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    private static func appleScriptEscaped(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }
}
