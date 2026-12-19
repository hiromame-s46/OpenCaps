import AppKit
import Combine
import SwiftUI

@MainActor
final class StatusItemController: NSObject {
    private let state: AppState
    private let statusItem: NSStatusItem
    private let popover = NSPopover()
    private var cancellables: Set<AnyCancellable> = []

    init(state: AppState) {
        self.state = state
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()

        if let button = statusItem.button {
            button.target = self
            button.action = #selector(handleClick(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.toolTip = "OpenCaps"
        }

        popover.behavior = .transient
        popover.animates = true
        popover.contentSize = NSSize(width: 344, height: 486)
        popover.contentViewController = NSHostingController(
            rootView: MenuBarPopoverView().environmentObject(state)
        )

        state.$statusIconState
            .sink { [weak self] iconState in
                self?.updateIcon(iconState)
            }
            .store(in: &cancellables)

        updateIcon(state.statusIconState)
    }

    func closePopover() {
        if popover.isShown {
            popover.performClose(nil)
        }
    }

    private func updateIcon(_ iconState: StatusIconState) {
        guard let button = statusItem.button else { return }
        let mascot = CapsMascotView(mood: iconState == .asleep ? .asleep : .awake, size: 66)
            .overlay(alignment: .topTrailing) {
                if iconState == .attention {
                    Circle()
                        .fill(Color.red)
                        .overlay(Circle().strokeBorder(.white, lineWidth: 3))
                        .frame(width: 21, height: 21)
                }
            }
        let image = ImageRenderer(content: mascot).nsImage
        image?.size = NSSize(width: 22, height: 22)
        button.image = image
        button.appearsDisabled = false

        switch iconState {
        case .asleep:
            button.toolTip = "OpenCaps — おやすみ中"
        case .awake:
            button.toolTip = "OpenCaps — スリープ防止中"
        case .attention:
            button.toolTip = "OpenCaps — 確認が必要です"
        }
        button.setAccessibilityLabel(button.toolTip)
    }

    @objc private func handleClick(_ sender: NSStatusBarButton) {
        if let event = NSApp.currentEvent, event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            showContextMenu()
            return
        }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            updateIcon(state.statusIconState)
            popover.show(relativeTo: sender.bounds, of: sender, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    private func showContextMenu() {
        let menu = NSMenu()
        let openItem = NSMenuItem(title: "OpenCaps を開く", action: #selector(openMainWindow), keyEquivalent: "")
        openItem.target = self
        menu.addItem(openItem)

        let settingsItem = NSMenuItem(title: "設定…", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "OpenCaps を終了", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        if let button = statusItem.button {
            menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height + 4), in: button)
        }
    }

    @objc private func openMainWindow() {
        state.openWindow(page: state.didCompleteOnboarding ? .home : .home)
    }

    @objc private func openSettings() {
        state.openWindow(page: .settings)
    }

    @objc private func quit() {
        state.requestQuit()
    }
}
