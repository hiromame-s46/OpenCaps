import AppKit
import Foundation

MainActor.assumeIsolated {
    let arguments = CommandLine.arguments
    if let index = arguments.firstIndex(of: "--snapshot"), index + 1 < arguments.count {
        let directory = URL(fileURLWithPath: arguments[index + 1], isDirectory: true)
        do {
            try SnapshotRenderer.renderAll(into: directory)
            exit(0)
        } catch {
            FileHandle.standardError.write(Data("snapshot failed: \(error)\n".utf8))
            exit(1)
        }
    }

    if arguments.contains("--render-icon") {
        do {
            let outputPath = arguments.last ?? "AppIcon.png"
            try SnapshotRenderer.renderIcon(to: URL(fileURLWithPath: outputPath))
            exit(0)
        } catch {
            FileHandle.standardError.write(Data("icon render failed: \(error)\n".utf8))
            exit(1)
        }
    }

    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.run()
}
