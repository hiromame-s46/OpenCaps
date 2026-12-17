import AppKit
import Carbon
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let state = AppState()

    private var window: NSWindow?
    private var statusController: StatusItemController?
    private var didTerminate = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        FontLoader.registerFonts()
        NSApp.appearance = NSAppearance(named: .aqua)

        state.quitHandler = {
            NSApp.terminate(nil)
        }
        state.openWindowHandler = { [weak self] page in
            self?.showMainWindow(page: page)
        }

        statusController = StatusItemController(state: state)
        state.start()

        let arguments = CommandLine.arguments
        let explicitPage: MainPage? = arguments.contains("--show-settings")
            ? .settings
            : (arguments.contains("--show-main") ? .home : nil)
        let launchedAsLoginItem = Self.wasLaunchedAsLoginItem()

        if let explicitPage {
            showMainWindow(page: explicitPage)
        } else if launchedAsLoginItem, state.didCompleteOnboarding {
            NSApp.setActivationPolicy(.accessory)
        } else {
            showMainWindow(page: .home)
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showMainWindow(page: state.didCompleteOnboarding ? state.selectedPage : .home)
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        guard !didTerminate else { return }
        didTerminate = true
        state.shutdown()
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, closing === window else { return }
        window = nil
        NSApp.setActivationPolicy(.accessory)
    }

    private func showMainWindow(page: MainPage) {
        statusController?.closePopover()

        if !state.didCompleteOnboarding {
            state.selectedPage = .home
        } else {
            state.selectedPage = page
        }

        if window == nil {
            window = makeWindow()
        }
        guard let window else { return }

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let rootView = RootWindowView().environmentObject(state)
        let hostingController = NSHostingController(rootView: rootView)
        let window = NSWindow(contentViewController: hostingController)
        window.title = "OpenCaps"
        window.styleMask = [.titled, .closable, .miniaturizable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = true
        window.isReleasedWhenClosed = false
        window.tabbingMode = .disallowed
        window.appearance = NSAppearance(named: .aqua)
        window.minSize = NSSize(width: 980, height: 690)
        window.setContentSize(NSSize(width: 1060, height: 740))
        window.center()
        window.delegate = self
        return window
    }

    private static func wasLaunchedAsLoginItem() -> Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              event.eventID == AEEventID(kAEOpenApplication) else {
            return false
        }
        let propData = event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))
        return propData?.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
    }
}
