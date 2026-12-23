import OpenCapsCore
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var state: AppState
    @LocalState private var testText = ""
    @LocalState private var showUninstallConfirm = false

    var body: some View {
        PageScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                sleepCard
                if !state.menuOnly { typingCard }
                UpdateCard(updates: state.updates)
                generalCard
                footer
            }
            .padding(.top, 46)
            .padding(.horizontal, 26)
            .padding(.bottom, 28)
            .frame(maxWidth: 820, alignment: .leading)
        }
        .alert("ヘルパーを削除しますか？", isPresented: $showUninstallConfirm) {
            Button("キャンセル", role: .cancel) {}
            Button("削除する", role: .destructive) {
                Task { await state.uninstallHelper() }
            }
        } message: {
            Text("蓋を閉じたままスリープしない機能が使えなくなります。スリープ防止は、蓋を開けている間は引き続き使えます。")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("設定")
                    .font(OpenCapsFont.display(32))
                    .foregroundStyle(Palette.ink)
                Text("必要なものだけ、シンプルに。")
                    .font(OpenCapsFont.body(13.5))
                    .foregroundStyle(Palette.inkSoft)
            }
            Spacer()
            StatusPill(
                text: state.preventionOn ? "スリープ防止中" : "おやすみ中",
                tone: state.preventionOn ? .blue : .neutral,
                showsDot: true
            )
        }
    }

    // MARK: Sleep

    private var sleepCard: some View {
        SettingsCard(icon: "moon.zzz.fill", tint: Palette.blueDeep, title: "スリープ") {
            SettingRow(
                icon: "menubar.rectangle",
                tint: Palette.blueDeep,
                background: Palette.blueMist,
                title: "メニューバーのみで操作",
                subtitle: "オンにすると Caps Lock の監視と入力補正を停止します。"
            ) {
                Toggle("メニューバーのみ", isOn: Binding(
                    get: { state.menuOnly }, set: { state.setMenuOnly($0) }
                ))
                .toggleStyle(NaniToggleStyle())
                .labelsHidden()
                .disabled(state.isTogglingCapsLock)
            }
            SettingsDivider()
            SettingRow(
                icon: "laptopcomputer",
                tint: Palette.blueDeep,
                background: Palette.blueMist,
                title: "蓋を閉じてもスリープしない",
                subtitle: helperDescription
            ) {
                helperControl
            }

            if state.helperBusy {
                inlineNote("表示されたダイアログで管理者パスワードを入力してください。", color: Palette.inkSoft, showsProgress: true)
            }
            if let error = state.helperError {
                inlineNote(error, color: Palette.coral)
            } else if let notice = state.helperNotice {
                inlineNote(notice, color: state.helperInstalled || notice.contains("削除") ? Palette.mint : Palette.inkSoft)
            }

            SettingsDivider()

            SettingRow(
                icon: "sun.max.fill",
                tint: Color(hex: 0xC78316),
                background: Palette.amberSoft,
                title: "画面もオンのままにする",
                subtitle: "スリープ防止中、自動で画面が暗くなりません。"
            ) {
                Toggle("", isOn: Binding(
                    get: { state.keepDisplayAwake },
                    set: { state.setKeepDisplayAwake($0) }
                ))
                .toggleStyle(NaniToggleStyle())
                .labelsHidden()
                .accessibilityLabel("画面もオンのままにする")
            }

            SettingsDivider()

            VStack(alignment: .leading, spacing: 12) {
                SettingRow(
                    icon: "timer",
                    tint: Palette.mint,
                    background: Palette.mintSoft,
                    title: "自動オフタイマー",
                    subtitle: timerDescription
                ) {
                    if state.autoOffMinutes > 0, state.preventionOn, let remaining = state.remainingSeconds {
                        StatusPill(
                            text: "残り \(TimerPolicy.formatRemaining(remaining))",
                            tone: .blue,
                            systemImage: "timer"
                        )
                    } else {
                        EmptyView()
                    }
                }

                HStack(spacing: 7) {
                    ForEach(AutoOffOptions.all) { option in
                        AutoOffChip(
                            text: option.label,
                            selected: state.autoOffMinutes == option.minutes
                        ) {
                            state.setAutoOffMinutes(option.minutes)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.leading, 46)
            }

            if state.helperInstalled {
                SettingsDivider()
                HStack(spacing: 8) {
                    Text("ヘルパーが不要になったら削除できます。")
                        .font(OpenCapsFont.body(11.5))
                        .foregroundStyle(Palette.inkMuted)
                    Spacer()
                    Button("ヘルパーを削除") {
                        showUninstallConfirm = true
                    }
                    .buttonStyle(.plain)
                    .font(OpenCapsFont.label(11.5))
                    .foregroundStyle(Palette.coral)
                    .disabled(state.helperBusy)
                }
                .padding(.leading, 46)
            }
        }
    }

    private var helperDescription: String {
        if state.helperInstalled {
            switch state.helperPhase {
            case .ready: return "セットアップ済み。スリープ防止中は蓋を閉じても動き続けます。"
            case .starting: return "蓋を閉じても眠らないよう準備しています…"
            case .awake: return "作動中。いまは蓋を閉じてもスリープしません。"
            case .stopping: return "通常のスリープに戻しています…"
            case .attention: return "スリープ設定を確認できませんでした。スリープ防止を入れ直すか、再セットアップしてください。"
            case .notInstalled: return ""
            }
        }
        return "管理者パスワードで一度だけセットアップします。蓋を閉じても動き続けます。"
    }

    @ViewBuilder
    private var helperControl: some View {
        if state.helperBusy {
            ProgressView().controlSize(.small)
        } else if state.helperInstalled {
            switch state.helperPhase {
            case .attention:
                Button("再セットアップ") {
                    Task { await state.installHelper() }
                }
                .buttonStyle(SecondaryButtonStyle(fontSize: 12.5, horizontal: 14, vertical: 9))
            default:
                StatusPill(text: "準備OK", tone: .mint, systemImage: "checkmark")
            }
        } else {
            Button("セットアップ") {
                Task { await state.installHelper() }
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 13, horizontal: 18, vertical: 10))
        }
    }

    private var timerDescription: String {
        if state.autoOffMinutes == 0 {
            return "オフ。スリープ防止をオフにするまで起きたままにします。"
        }
        if state.preventionOn, let remaining = state.remainingSeconds {
            return "あと \(TimerPolicy.formatRemaining(remaining)) で自動的にオフにします。"
        }
        return "スリープ防止をオンにしてから \(AutoOffOptions.label(for: state.autoOffMinutes)) 後に自動でオフにします。"
    }

    // MARK: Typing

    private var typingCard: some View {
        SettingsCard(icon: "keyboard.fill", tint: Palette.blueDeep, title: "タイピング") {
            SettingRow(
                icon: "textformat",
                tint: Palette.blueDeep,
                background: Palette.blueMist,
                title: "大文字固定を防ぐ",
                subtitle: "Caps Lock をオンにしても、小文字のまま入力できます。大文字は Shift で。"
            ) {
                Toggle("", isOn: Binding(
                    get: { state.preventAllCaps },
                    set: { state.setPreventAllCaps($0) }
                ))
                .toggleStyle(NaniToggleStyle())
                .labelsHidden()
                .accessibilityLabel("大文字固定を防ぐ")
            }

            SettingsDivider()

            SettingRow(
                icon: "lock.shield.fill",
                tint: permissionTint,
                background: permissionBackground,
                title: "アクセシビリティ",
                subtitle: permissionDescription
            ) {
                permissionControl
            }

            SettingsDivider()

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "keyboard")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Palette.blueDeep)
                    Text("ここで試してみよう")
                        .font(OpenCapsFont.label(12.5))
                        .foregroundStyle(Palette.ink)
                    Text("caps lock → 小文字 / Shift + A → 大文字")
                        .font(OpenCapsFont.body(11))
                        .foregroundStyle(Palette.inkMuted)
                }
                LiveTypeField(text: $testText, placeholder: "ここに打ってみよう（例: caps lock）")
                    .frame(maxWidth: 430)
            }
            .padding(.leading, 46)
        }
    }

    private var permissionTint: Color {
        switch state.filterState {
        case .active: return Palette.mint
        case .permissionRequired: return Color(hex: 0xB06D0C)
        case .unavailable: return Palette.coral
        case .inactive: return Palette.inkSoft
        }
    }

    private var permissionBackground: Color {
        switch state.filterState {
        case .active: return Palette.mintSoft
        case .permissionRequired: return Palette.amberSoft
        case .unavailable: return Palette.coralSoft
        case .inactive: return Color(hex: 0xEEF3F8)
        }
    }

    private var permissionDescription: String {
        guard state.preventAllCaps else {
            return "「大文字固定を防ぐ」をオンにすると、許可が必要になります。"
        }
        switch state.filterState {
        case .active:
            return "許可済み。キー入力は保存も送信もせず、大文字フラグだけを外しています。"
        case .permissionRequired:
            return "大文字固定だけをオフにするために必要です。入力内容は見ません。"
        case .inactive:
            return "オンにすると、許可の確認が表示されます。"
        case .unavailable:
            return "フィルターを開始できませんでした。許可を確認して、もう一度お試しください。"
        }
    }

    @ViewBuilder
    private var permissionControl: some View {
        switch state.filterState {
        case .active:
            StatusPill(text: "許可済み", tone: .mint, systemImage: "checkmark")
        case .permissionRequired:
            HStack(spacing: 8) {
                Button("システム設定") {
                    state.openAccessibilitySettings()
                }
                .buttonStyle(SoftButtonStyle(fontSize: 12, horizontal: 12, vertical: 8))
                Button("許可する") {
                    state.requestAccessibilityPermission()
                }
                .buttonStyle(PrimaryButtonStyle(fontSize: 12.5, horizontal: 14, vertical: 9))
            }
        case .unavailable:
            Button("もう一度試す") {
                state.requestAccessibilityPermission()
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 12.5, horizontal: 14, vertical: 9))
        case .inactive:
            StatusPill(text: "未使用", tone: .neutral)
        }
    }

    // MARK: General

    private var generalCard: some View {
        SettingsCard(icon: "gearshape.fill", tint: Palette.inkSoft, title: "一般") {
            SettingRow(
                icon: "power",
                tint: Palette.mint,
                background: Palette.mintSoft,
                title: "ログイン時に自動で開く",
                subtitle: state.canManageLoginItem
                    ? "Mac を起動したら、メニューバーで待機します。"
                    : "「アプリケーション」にインストールすると使えます。"
            ) {
                Toggle("", isOn: Binding(
                    get: { state.launchAtLogin },
                    set: { state.setLaunchAtLogin($0) }
                ))
                .toggleStyle(NaniToggleStyle())
                .labelsHidden()
                .disabled(!state.canManageLoginItem)
                .opacity(state.canManageLoginItem ? 1 : 0.45)
                .accessibilityLabel("ログイン時に自動で開く")
            }

            SettingsDivider()

            SettingRow(
                icon: "sparkles",
                tint: Palette.blueDeep,
                background: Palette.blueMist,
                title: "はじめの案内をもう一度見る",
                subtitle: "Caps Lock の使い方と、入力の設定を確認できます。"
            ) {
                Button("もう一度見る") {
                    state.replayOnboarding()
                }
                .buttonStyle(SecondaryButtonStyle(fontSize: 12.5, horizontal: 14, vertical: 9))
            }
        }
    }

    private var footer: some View {
        HStack(spacing: 7) {
            Image(systemName: "lock.fill")
                .font(.system(size: 10, weight: .bold))
            Text("OpenCaps \(AppInfo.version) ・ 入力内容を保存・送信しません。")
                .font(OpenCapsFont.body(11.5))
        }
        .foregroundStyle(Palette.inkMuted)
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, 4)
    }

    private func inlineNote(_ text: String, color: Color, showsProgress: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 7) {
            if showsProgress {
                ProgressView().controlSize(.small)
            }
            Text(text)
                .font(OpenCapsFont.body(12))
                .foregroundStyle(color)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.leading, 46)
        .padding(.top, 8)
    }
}

// MARK: - Settings building blocks

private struct SettingsCard<Content: View>: View {
    let icon: String
    let tint: Color
    let title: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                IconTile(systemName: icon, tint: tint, background: tint.opacity(0.12), size: 32)
                Text(title)
                    .font(OpenCapsFont.heading(17))
                    .foregroundStyle(Palette.ink)
                Spacer()
            }
            .padding(.bottom, 14)

            content()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(Color.white.opacity(0.95), lineWidth: 1)
        )
        .shadow(color: Palette.blue.opacity(0.10), radius: 20, x: 0, y: 12)
    }
}

private struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Palette.lineSoft)
            .frame(height: 1)
            .padding(.vertical, 13)
            .padding(.leading, 46)
    }
}

private struct SettingRow<Trailing: View>: View {
    let icon: String
    let tint: Color
    let background: Color
    let title: String
    let subtitle: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            IconTile(systemName: icon, tint: tint, background: background, size: 34)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(OpenCapsFont.label(14.5))
                    .foregroundStyle(Palette.ink)
                Text(subtitle)
                    .font(OpenCapsFont.body(12))
                    .foregroundStyle(Palette.inkSoft)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 10)
            trailing()
                .fixedSize(horizontal: true, vertical: false)
        }
    }
}

struct UpdateBadge: View {
    @EnvironmentObject private var state: AppState
    @ObservedObject var updates: Updates

    var body: some View {
        if updates.available != nil {
            Button("更新あり") { state.openWindow(page: .settings) }
                .buttonStyle(.plain)
                .foregroundStyle(Palette.blueDeep)
                .font(OpenCapsFont.label(11))
        }
    }
}

private struct UpdateCard: View {
    @EnvironmentObject private var state: AppState
    @ObservedObject var updates: Updates

    var body: some View {
        SettingsCard(icon: "arrow.down.circle.fill", tint: Palette.blueDeep, title: "アップデート  v\(AppInfo.version)") {
            Toggle("1日1回、自動で更新を確認", isOn: $updates.automatic)
                .toggleStyle(.switch)
                .font(OpenCapsFont.label(14))
            SettingsDivider()
            HStack {
                Text(updates.message)
                    .font(OpenCapsFont.body(12))
                Spacer()
                Button("今すぐ確認") { Task { await updates.check() } }
                    .disabled(updates.busy)
                if updates.available != nil {
                    Button("更新して再起動") { Task { await updates.install() } }
                        .disabled(updates.busy || state.helperBusy || !state.canManageLoginItem)
                }
            }
            if updates.available != nil {
                Text(state.canManageLoginItem ? "再起動時にスリープ防止が一時解除されます。" : "アプリケーションフォルダに移動してから更新してください。")
                    .font(OpenCapsFont.body(12))
            }
            Link("GitHub Releases を開く", destination: URL(string: "https://github.com/hiromame-s46/OpenCaps/releases/latest")!)
                .padding(.top, 8)
        }
    }
}
