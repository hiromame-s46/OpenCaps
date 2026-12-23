import Darwin
import Foundation
import OpenCapsCore

/// Tiny root daemon that owns the persistent `pmset -a disablesleep` flag.
///
/// It accepts no commands from the app. Instead it watches a lease file that the
/// logged-in user's OpenCaps app refreshes while sleep prevention is on. A stale or
/// inactive lease always restores normal sleep, including after a crash or reboot.

private let pmsetPath = "/usr/bin/pmset"

private func writeLog(_ message: String) {
    let formatter = ISO8601DateFormatter()
    let line = "[\(formatter.string(from: Date()))] opencaps-helper: \(message)\n"
    FileHandle.standardError.write(Data(line.utf8))
}

private func runPMSet(_ arguments: [String]) -> (status: Int32, output: String) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: pmsetPath)
    process.arguments = arguments
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = pipe
    do {
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        let output = String(data: data, encoding: .utf8) ?? ""
        return (process.terminationStatus, output)
    } catch {
        return (70, "failed to launch pmset: \(error)")
    }
}

private func readLease(now: Date = Date()) -> Bool {
    let path = AppInfo.leasePath
    let fd = open(path, O_RDONLY | O_NOFOLLOW)
    guard fd >= 0 else { return false }
    defer { close(fd) }

    var info = stat()
    guard fstat(fd, &info) == 0, (info.st_mode & S_IFMT) == S_IFREG, info.st_size <= 32 else {
        return false
    }

    var buffer = [UInt8](repeating: 0, count: 33)
    let count = read(fd, &buffer, 32)
    guard count >= 0 else { return false }
    let contents = String(bytes: buffer[0..<count], encoding: .utf8)
    let modifiedAt = Date(
        timeIntervalSince1970: TimeInterval(info.st_mtimespec.tv_sec)
            + TimeInterval(info.st_mtimespec.tv_nsec) / 1_000_000_000
    )
    return LeasePolicy.isActive(contents: contents, modifiedAt: modifiedAt, now: now)
}

private func applySleepDisabled(_ disabled: Bool) -> Bool {
    let target = disabled ? "1" : "0"
    let setResult = runPMSet(["-a", "disablesleep", target])
    guard setResult.status == 0 else {
        writeLog("pmset set \(target) failed (\(setResult.status)): \(setResult.output.trimmingCharacters(in: .whitespacesAndNewlines))")
        return false
    }
    let readResult = runPMSet(["-g"])
    guard readResult.status == 0, let actual = SleepStateParser.sleepDisabled(fromPMSetOutput: readResult.output) else {
        writeLog("could not verify SleepDisabled after setting \(target)")
        return false
    }
    guard actual == disabled else {
        writeLog("SleepDisabled verification mismatch: wanted \(disabled), got \(actual)")
        return false
    }
    return true
}

private func runDaemon() -> Never {
    guard geteuid() == 0 else {
        writeLog("refusing to run without root privileges")
        exit(77)
    }

    signal(SIGTERM, SIG_IGN)
    signal(SIGINT, SIG_IGN)

    let signalQueue = DispatchQueue(label: "com.opencaps.helper.signals")
    let terminateSource = DispatchSource.makeSignalSource(signal: SIGTERM, queue: signalQueue)
    let interruptSource = DispatchSource.makeSignalSource(signal: SIGINT, queue: signalQueue)
    let shutdown: () -> Void = {
        _ = applySleepDisabled(false)
        writeLog("stopped; restored normal sleep")
        exit(0)
    }
    terminateSource.setEventHandler(handler: shutdown)
    interruptSource.setEventHandler(handler: shutdown)
    terminateSource.resume()
    interruptSource.resume()

    writeLog("started (version \(AppInfo.version))")

    var applied: Bool?
    let timer = Timer(timeInterval: 0.25, repeats: true) { _ in
        let desired = readLease()
        guard desired != applied else { return }
        if applySleepDisabled(desired) {
            applied = desired
            writeLog(desired ? "lease active; sleep disabled" : "lease inactive; normal sleep restored")
        }
    }
    RunLoop.main.add(timer, forMode: .common)
    RunLoop.main.run()
    exit(0)
}

let arguments = CommandLine.arguments
if arguments.count == 2, arguments[1] == "daemon" {
    runDaemon()
} else if arguments.count == 2, arguments[1] == "--version" {
    print("opencaps-helper \(AppInfo.version)")
    exit(0)
} else {
    writeLog("usage: opencaps-helper daemon")
    exit(64)
}
