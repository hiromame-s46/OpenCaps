import AppKit
import SwiftUI

/// Renders high-resolution previews of every screen using SwiftUI's
/// `ImageRenderer`. Used for design review (`OpenCaps --snapshot <dir>`) and to
/// generate the app icon artwork without needing screen-recording permission.
@MainActor
enum SnapshotRenderer {
    private static let windowSize = CGSize(width: 1060, height: 740)

    static func renderAll(into directory: URL) throws {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.accessory)
        NSApp.appearance = NSAppearance(named: .aqua)
        FontLoader.registerFonts()

        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        // Onboarding
        try renderOnboarding(into: directory)

        // Main window
        try renderMainWindow(into: directory)

        // Popover
        try renderPopover(into: directory)

        // Icon master
        let iconURL = directory.appendingPathComponent("icon-1024.png")
        try renderIcon(to: iconURL)
    }

    // MARK: Onboarding

    private static func renderOnboarding(into directory: URL) throws {
        let state = AppState(preview: true)
        state.didCompleteOnboarding = false

        // Step 0: welcome
        state.filterState = .active
        try render(
            OnboardingView(initialStep: 0).environmentObject(state),
            size: windowSize,
            to: directory.appendingPathComponent("onboarding-0-welcome.png")
        )

        // Step 1: how it works
        try render(
            OnboardingView(initialStep: 1).environmentObject(state),
            size: windowSize,
            to: directory.appendingPathComponent("onboarding-1-how.png")
        )

        // Step 2: typing + permission required
        state.filterState = .permissionRequired
        try render(
            OnboardingView(initialStep: 2).environmentObject(state),
            size: windowSize,
            to: directory.appendingPathComponent("onboarding-2-typing.png")
        )

        // Step 3: finish (helper not installed)
        state.helperInstalled = false
        state.helperPhase = .notInstalled
        try render(
            OnboardingView(initialStep: 3).environmentObject(state),
            size: windowSize,
            to: directory.appendingPathComponent("onboarding-3-finish.png")
        )

        // Step 3: finish (helper installed)
        state.helperInstalled = true
        state.helperPhase = .ready
        state.helperNotice = "セットアップが完了しました。"
        try render(
            OnboardingView(initialStep: 3).environmentObject(state),
            size: windowSize,
            to: directory.appendingPathComponent("onboarding-3-finish-ready.png")
        )
    }

    // MARK: Main window

    private static func renderMainWindow(into directory: URL) throws {
        let state = AppState(preview: true)
        state.didCompleteOnboarding = true
        state.selectedPage = .home
        state.filterState = .active
        state.helperInstalled = true
        state.helperPhase = .ready
        state.preventionOn = false
        state.autoOffMinutes = 0
        state.keepDisplayAwake = false

        try render(
            MainWindowView().environmentObject(state),
            size: windowSize,
            to: directory.appendingPathComponent("home-off.png")
        )

        state.preventionOn = true
        state.helperPhase = .awake
        state.autoOffMinutes = 60
        state.keepDisplayAwake = true
        state.remainingSeconds = 2_745
        state.timerEndsAt = Date().addingTimeInterval(2_745)

        try render(
            MainWindowView().environmentObject(state),
            size: windowSize,
            to: directory.appendingPathComponent("home-on.png")
        )

        // Settings (helper ready, permission granted)
        state.preventionOn = false
        state.helperPhase = .ready
        state.keepDisplayAwake = true
        state.autoOffMinutes = 30
        state.remainingSeconds = nil
        state.timerEndsAt = nil
        state.selectedPage = .settings

        try render(
            MainWindowView().environmentObject(state),
            size: CGSize(width: 1060, height: 1210),
            to: directory.appendingPathComponent("settings.png")
        )

        // Settings (helper not installed, top of page)
        state.selectedPage = .settings
        state.helperInstalled = false
        state.helperPhase = .notInstalled
        state.autoOffMinutes = 0
        state.filterState = .permissionRequired

        try render(
            MainWindowView().environmentObject(state),
            size: CGSize(width: 1060, height: 1210),
            to: directory.appendingPathComponent("settings-fresh.png")
        )

        // Home without helper, permission required
        state.selectedPage = .home
        state.preventionOn = false
        state.filterState = .permissionRequired
        state.keepDisplayAwake = false

        try render(
            MainWindowView().environmentObject(state),
            size: windowSize,
            to: directory.appendingPathComponent("home-permission.png")
        )
    }

    // MARK: Popover

    private static func renderPopover(into directory: URL) throws {
        let state = AppState(preview: true)
        state.filterState = .active
        state.helperInstalled = true
        state.helperPhase = .ready
        state.preventionOn = false

        try render(
            MenuBarPopoverView().environmentObject(state),
            size: CGSize(width: 344, height: 486),
            to: directory.appendingPathComponent("popover-off.png")
        )

        state.preventionOn = true
        state.helperPhase = .awake
        state.autoOffMinutes = 60
        state.keepDisplayAwake = true
        state.remainingSeconds = 2_745

        try render(
            MenuBarPopoverView().environmentObject(state),
            size: CGSize(width: 344, height: 486),
            to: directory.appendingPathComponent("popover-on.png")
        )
    }

    // MARK: Icon

    static func renderIcon(to url: URL) throws {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.accessory)
        FontLoader.registerFonts()

        let renderer = ImageRenderer(content: AppIconExportView(canvas: 1024))
        renderer.scale = 1
        renderer.isOpaque = false
        guard let cgImage = renderer.cgImage else {
            throw SnapshotError.renderFailed(url.lastPathComponent)
        }
        try writePNG(cgImage, to: url)
    }

    // MARK: Helpers

    private static func render<Content: View>(
        _ view: Content,
        size: CGSize,
        to url: URL
    ) throws {
        let content = view
            .environment(\.snapshotMode, true)
            .environment(\.colorScheme, .light)
            .frame(width: size.width, height: size.height)
        let renderer = ImageRenderer(content: content)
        renderer.scale = 2
        renderer.isOpaque = true
        guard let cgImage = renderer.cgImage else {
            throw SnapshotError.renderFailed(url.lastPathComponent)
        }
        try writePNG(cgImage, to: url)
    }

    private static func writePNG(_ cgImage: CGImage, to url: URL) throws {
        let representation = NSBitmapImageRep(cgImage: cgImage)
        guard let data = representation.representation(using: .png, properties: [:]) else {
            throw SnapshotError.renderFailed(url.lastPathComponent)
        }
        try data.write(to: url, options: .atomic)
    }
}

enum SnapshotError: Error, LocalizedError {
    case renderFailed(String)

    var errorDescription: String? {
        switch self {
        case .renderFailed(let name):
            return "could not render \(name)"
        }
    }
}
