import AppKit
import Combine
import Foundation
import OpenCapsCore

enum MainPage: Equatable {
    case home
    case settings
}

enum HelperPhase: Equatable {
    case notInstalled
    case ready
    case starting
    case awake
    case stopping
    case attention
}

enum StatusIconState: Equatable {
    case asleep
    case awake
    case attention
}

@MainActor
final class AppState: NSObject, ObservableObject {
    // MARK: Published state

    @Published private(set) var menuOnly = false
    @Published var preventionOn = false
    @Published var capsLockAvailable = true
    @Published var filterState: CapsLockFilterState = .inactive

    @Published var helperInstalled = false
    @Published var helperPhase: HelperPhase = .notInstalled
    @Published var helperBusy = false
    @Published var helperError: String?
    @Published var helperNotice: String?

    @Published var preventAllCaps = true
    @Published var keepDisplayAwake = false
    @Published var autoOffMinutes = 0
    @Published var timerEndsAt: Date?
    @Published var remainingSeconds: Int?

    @Published var launchAtLogin = false
    @Published var canManageLoginItem = false
    @Published var didCompleteOnboarding = false

    @Published var selectedPage: MainPage = .home
    @Published var lastError: String?
    @Published var isTogglingCapsLock = false
    @Published var statusIconState: StatusIconState = .asleep
    @Published var now = Date()

    // MARK: Wiring

    var openWindowHandler: ((MainPage) -> Void)?
    var quitHandler: (() -> Void)?

    let updates = Updates()
    let preview: Bool

    private let hardwareReader = SystemCapsLockStateReader()
    private let filter = CapsLockFilter()
    private let sleepService = SleepPreventionService()
    private let helper = HelperManager()
    private let toggleQueue = DispatchQueue(label: "com.opencaps.caps-toggle", qos: .userInitiated)
    private let verifyQueue = DispatchQueue(label: "com.opencaps.sleep-verify", qos: .utility)

    private var capsTimer: Timer?
    private var uiTimer: Timer?
    private var started = false
    private var heartbeatCounter = 0
    private var verifyCounter = 0
    private var isVerifyingSleep = false
    private var preventionChangedAt: Date?
    private var errorClearWorkItem: DispatchWorkItem?

    // MARK: Init

    init(preview: Bool = false) {
        self.preview = preview
        super.init()
        Preferences.registerDefaults()

        if preview {
            configurePreviewDefaults()
            return
        }

        menuOnly = Preferences.menuOnly
        preventAllCaps = Preferences.preventAllCaps
        keepDisplayAwake = Preferences.keepDisplayAwake
        let storedAutoOff = Preferences.autoOffMinutes
        autoOffMinutes = AutoOffOptions.isValid(storedAutoOff) ? storedAutoOff : 0
        timerEndsAt = Preferences.autoOffEndsAt
        didCompleteOnboarding = Preferences.didCompleteOnboarding
        canManageLoginItem = Self.isInApplicationsFolder
        launchAtLogin = canManageLoginItem ? Preferences.launchAtLogin : false

        helperInstalled = helper.isInstalled
        helperPhase = helperInstalled ? .ready : .notInstalled
    }

    private func configurePreviewDefaults() {
        preventAllCaps = true
        keepDisplayAwake = false
        autoOffMinutes = 0
        timerEndsAt = nil
        launchAtLogin = true
        canManageLoginItem = true
        didCompleteOnboarding = true
        helperInstalled = true
        helperPhase = .ready
        filterState = .active
        preventionOn = false
    }

    private static var isInApplicationsFolder: Bool {
        let path = Bundle.main.bundleURL.standardizedFileURL.path
        let homeApplications = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Applications").path
        return path.hasPrefix("/Applications/") || path.hasPrefix(homeApplications + "/")
    }

    // MARK: Lifecycle

    func start() {
        guard !preview, !started else { return }
        started = true
        updates.schedule()

        filter.onCapsLockKey = { [weak self] in
            DispatchQueue.main.async {
                self?.refreshCapsLock()
            }
        }
        filter.onStateChange = { [weak self] newState in
            DispatchQueue.main.async {
                guard let self else { return }
                if self.filterState != newState {
                    self.filterState = newState
                }
            }
        }

        if didCompleteOnboarding, canManageLoginItem {
            let actual = LaunchAtLoginManager.isEnabled
            if actual != launchAtLogin {
                launchAtLogin = actual
                Preferences.launchAtLogin = actual
            }
        }

        if menuOnly || autoOffMinutes == 0 {
            setTimerEnd(nil)
        }
        if !helperInstalled {
            helperPhase = .notInstalled
        }

        installTimers()
        preventionChangedAt = Date()
        refreshCapsLock(initial: true)
        resyncFilter(promptForPermission: false)

        if helperInstalled {
            if !capsLockAvailable || menuOnly { _ = helper.writeLease(false) }
            verifySleepState()
        }
        refreshHelperPhase()
        updateStatusIcon()
    }

    func shutdown() {
        guard !preview else { return }
        capsTimer?.invalidate()
        capsTimer = nil
        uiTimer?.invalidate()
        uiTimer = nil
        filter.stop()
        if helperInstalled {
            _ = helper.writeLease(false)
        }
        sleepService.releaseAll()
        errorClearWorkItem?.cancel()
        errorClearWorkItem = nil
    }

    private func installTimers() {
        if !menuOnly { startCapsPolling() }

        let ui = Timer(
            timeInterval: 0.5,
            target: self,
            selector: #selector(handleUITimer),
            userInfo: nil,
            repeats: true
        )
        ui.tolerance = 0.1
        RunLoop.main.add(ui, forMode: .common)
        uiTimer = ui
    }

    // MARK: Caps Lock polling

    private func startCapsPolling() {
        let caps = Timer(
            timeInterval: 0.1,
            target: self,
            selector: #selector(handleCapsTimer),
            userInfo: nil,
            repeats: true
        )
        caps.tolerance = 0.02
        RunLoop.main.add(caps, forMode: .common)
        capsTimer = caps
    }

    @objc private func handleCapsTimer() {
        refreshCapsLock()
    }

    private func refreshCapsLock(initial: Bool = false) {
        guard !preview, !menuOnly else { return }
        guard let state = hardwareReader.currentState() else {
            if capsLockAvailable {
                capsLockAvailable = false
            }
            return
        }
        if !capsLockAvailable {
            capsLockAvailable = true
        }

        guard initial || state != preventionOn else { return }
        setPrevention(state, resumeTimer: initial)
    }

    private func setPrevention(_ enabled: Bool, resumeTimer: Bool = false) {
        preventionOn = enabled
        now = Date()
        if !enabled || !resumeTimer || timerEndsAt == nil {
            setTimerEnd(enabled ? TimerPolicy.endDate(now: now, minutes: autoOffMinutes) : nil)
        }
        preventionChangedAt = now
        verifyCounter = 99
        applyPrevention()
        refreshHelperPhase()
        updateStatusIcon()
    }

    private func applyPrevention() {
        sleepService.update(system: preventionOn, display: keepDisplayAwake)
        guard helperInstalled else { return }
        _ = helper.writeLease(preventionOn)
    }

    // MARK: UI tick

    @objc private func handleUITimer() {
        now = Date()

        if let endsAt = timerEndsAt, preventionOn {
            let remaining = TimerPolicy.remainingSeconds(now: now, endDate: endsAt)
            if remaining != remainingSeconds {
                remainingSeconds = remaining
            }
            if remaining == 0, !isTogglingCapsLock {
                requestPrevention(false)
            }
        } else if remainingSeconds != nil {
            remainingSeconds = nil
        }

        heartbeatCounter += 1
        if preventionOn, helperInstalled, heartbeatCounter % 2 == 0 {
            if !helper.writeLease(true), helperError == nil {
                helperError = "スリープ防止の状態を更新できませんでした。"
            }
        }

        verifyCounter += 1
        if verifyCounter >= 4 {
            verifyCounter = 0
            if helperInstalled {
                verifySleepState()
            }
            resyncFilterIfNeeded()
        }

        refreshHelperPhase()
        updateStatusIcon()
    }

    // MARK: Caps Lock control

    func togglePrevention() {
        requestPrevention(!preventionOn)
    }

    private func requestPrevention(_ target: Bool) {
        guard !preview, !isTogglingCapsLock else { return }
        if menuOnly {
            setPrevention(target)
            return
        }
        isTogglingCapsLock = true
        toggleQueue.async { [weak self] in
            let result = SystemCapsLockController.set(target)
            DispatchQueue.main.async {
                guard let self else { return }
                self.isTogglingCapsLock = false
                switch result {
                case .changed:
                    self.refreshCapsLock()
                case .unavailable:
                    self.showError("Caps Lock を切り替えられませんでした。キーボードを確認してください。")
                    if target == false, self.preventionOn {
                        self.timerEndsAt = Date().addingTimeInterval(2)
                    }
                case .writeFailed:
                    self.showError("Caps Lock を切り替えられませんでした。")
                    if target == false, self.preventionOn {
                        self.timerEndsAt = Date().addingTimeInterval(2)
                    }
                case .verificationFailed:
                    self.showError("Caps Lock の状態を確認できませんでした。")
                    if target == false, self.preventionOn {
                        self.timerEndsAt = Date().addingTimeInterval(2)
                    }
                }
            }
        }
    }

    // MARK: Settings mutations

    func setMenuOnly(_ enabled: Bool) {
        guard !preview, enabled != menuOnly, !isTogglingCapsLock else { return }
        menuOnly = enabled
        Preferences.menuOnly = enabled
        if enabled {
            capsTimer?.invalidate()
            capsTimer = nil
            capsLockAvailable = true
            setPrevention(false)
        } else {
            setPrevention(false)
            startCapsPolling()
            refreshCapsLock(initial: true)
        }
        resyncFilter(promptForPermission: false)
    }

    func setPreventAllCaps(_ enabled: Bool) {
        guard preventAllCaps != enabled else { return }
        preventAllCaps = enabled
        Preferences.preventAllCaps = enabled
        if enabled {
            resyncFilter(promptForPermission: false)
        } else {
            filter.stop()
            filterState = .inactive
        }
    }

    func setKeepDisplayAwake(_ enabled: Bool) {
        guard keepDisplayAwake != enabled else { return }
        keepDisplayAwake = enabled
        Preferences.keepDisplayAwake = enabled
        if preventionOn {
            sleepService.update(system: true, display: enabled)
        }
    }

    func setAutoOffMinutes(_ minutes: Int) {
        let valid = AutoOffOptions.isValid(minutes) ? minutes : 0
        guard valid != autoOffMinutes else {
            if preventionOn, valid > 0, timerEndsAt == nil {
                setTimerEnd(TimerPolicy.endDate(now: Date(), minutes: valid))
            }
            return
        }
        autoOffMinutes = valid
        Preferences.autoOffMinutes = valid
        if preventionOn, valid > 0 {
            setTimerEnd(TimerPolicy.endDate(now: Date(), minutes: valid))
            remainingSeconds = valid * 60
        } else {
            setTimerEnd(nil)
            remainingSeconds = nil
        }
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        guard canManageLoginItem else {
            launchAtLogin = false
            return
        }
        if !didCompleteOnboarding {
            launchAtLogin = enabled
            Preferences.launchAtLogin = enabled
            return
        }
        do {
            try LaunchAtLoginManager.setEnabled(enabled)
            let actual = LaunchAtLoginManager.isEnabled
            launchAtLogin = actual
            Preferences.launchAtLogin = actual
            if actual != enabled {
                showError(enabled
                    ? "ログイン時の自動起動をオンにできませんでした。システム設定を確認してください。"
                    : "ログイン時の自動起動をオフにできませんでした。")
            }
        } catch {
            launchAtLogin = LaunchAtLoginManager.isEnabled
            Preferences.launchAtLogin = launchAtLogin
            showError("ログイン時の自動起動を変更できませんでした。")
        }
    }

    // MARK: Onboarding / navigation

    func finishOnboarding() {
        let wasCompleted = didCompleteOnboarding
        didCompleteOnboarding = true
        Preferences.didCompleteOnboarding = true
        if canManageLoginItem {
            if !wasCompleted {
                do {
                    try LaunchAtLoginManager.setEnabled(launchAtLogin)
                    launchAtLogin = LaunchAtLoginManager.isEnabled
                    Preferences.launchAtLogin = launchAtLogin
                } catch {
                    launchAtLogin = LaunchAtLoginManager.isEnabled
                    Preferences.launchAtLogin = launchAtLogin
                    showError("ログイン時の自動起動を設定できませんでした。設定から変更できます。")
                }
            }
        }
        selectedPage = .home
        openWindowHandler?(.home)
    }

    func replayOnboarding() {
        didCompleteOnboarding = false
        Preferences.didCompleteOnboarding = false
        selectedPage = .home
        openWindowHandler?(.home)
    }

    func openWindow(page: MainPage) {
        selectedPage = page
        openWindowHandler?(page)
    }

    func requestQuit() {
        quitHandler?()
    }

    func showError(_ message: String) {
        lastError = message
        errorClearWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.lastError = nil
        }
        errorClearWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 5, execute: work)
    }

    // MARK: Accessibility permission

    func requestAccessibilityPermission() {
        guard !menuOnly else { return }
        guard preventAllCaps else {
            setPreventAllCaps(true)
            resyncFilter(promptForPermission: true)
            return
        }
        resyncFilter(promptForPermission: true)
        if filterState != .active {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
                guard let self, !self.menuOnly, !AXIsProcessTrusted() else { return }
                self.openAccessibilitySettings()
            }
        }
    }

    func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    private func resyncFilterIfNeeded() {
        guard !menuOnly, preventAllCaps else { return }
        if filter.state != .active {
            resyncFilter(promptForPermission: false)
        }
    }

    private func resyncFilter(promptForPermission: Bool) {
        guard !menuOnly, preventAllCaps else {
            filter.stop()
            if filterState != .inactive {
                filterState = .inactive
            }
            return
        }
        let newState = filter.start(promptForPermission: promptForPermission)
        if filterState != newState {
            filterState = newState
        }
    }

    // MARK: Helper installation / verification

    func installHelper() async {
        guard !preview, !helperBusy else { return }
        helperBusy = true
        helperError = nil
        helperNotice = nil

        let result = await Task.detached(priority: .userInitiated) {
            HelperManager().install()
        }.value

        helperBusy = false
        switch result {
        case .success:
            helperInstalled = helper.isInstalled
            sleepDisabledUnknown()
            preventionChangedAt = Date()
            verifyCounter = 99
            _ = helper.writeLease(preventionOn)
            helperNotice = "セットアップが完了しました。"
            verifySleepState()
        case .cancelled:
            helperNotice = nil
        case .failure(let message):
            helperError = message
        }
        refreshHelperPhase()
        updateStatusIcon()
    }

    func uninstallHelper() async {
        guard !preview, !helperBusy, helperInstalled else { return }
        helperBusy = true
        helperError = nil
        helperNotice = nil
        _ = helper.writeLease(false)

        let result = await Task.detached(priority: .userInitiated) {
            HelperManager().uninstall()
        }.value

        helperBusy = false
        switch result {
        case .success:
            helperInstalled = false
            sleepDisabled = nil
            preventionChangedAt = nil
            helperPhase = .notInstalled
            helperNotice = "ヘルパーを削除しました。通常のスリープに戻ります。"
            if preventionOn {
                sleepService.update(system: true, display: keepDisplayAwake)
            }
        case .cancelled:
            helperNotice = nil
        case .failure(let message):
            helperError = message
        }
        refreshHelperPhase()
        updateStatusIcon()
    }

    private var sleepDisabled: Bool?

    private func sleepDisabledUnknown() {
        sleepDisabled = nil
    }

    private func verifySleepState() {
        guard !preview, helperInstalled, !isVerifyingSleep else { return }
        isVerifyingSleep = true
        verifyQueue.async { [weak self] in
            let value = HelperManager().readSleepDisabled()
            DispatchQueue.main.async {
                guard let self else { return }
                self.isVerifyingSleep = false
                guard self.helperInstalled else { return }
                self.sleepDisabled = value
                self.refreshHelperPhase()
                self.updateStatusIcon()
            }
        }
    }

    private func refreshHelperPhase() {
        guard helperInstalled else {
            if helperPhase != .notInstalled { helperPhase = .notInstalled }
            return
        }
        let desired = preventionOn
        let newPhase: HelperPhase
        if let actual = sleepDisabled, actual == desired {
            newPhase = desired ? .awake : .ready
        } else {
            let reference = preventionChangedAt ?? now
            if now.timeIntervalSince(reference) > 3.5 {
                newPhase = .attention
            } else {
                newPhase = desired ? .starting : .stopping
            }
        }
        if helperPhase != newPhase {
            helperPhase = newPhase
        }
    }

    private func updateStatusIcon() {
        let newState: StatusIconState
        if helperPhase == .attention || !capsLockAvailable {
            newState = .attention
        } else {
            newState = preventionOn ? .awake : .asleep
        }
        if statusIconState != newState {
            statusIconState = newState
        }
    }

    // MARK: Persistence helpers

    private func setTimerEnd(_ date: Date?) {
        timerEndsAt = date
        Preferences.autoOffEndsAt = date
        if let date {
            remainingSeconds = TimerPolicy.remainingSeconds(now: Date(), endDate: date)
        } else {
            remainingSeconds = nil
        }
    }
}
