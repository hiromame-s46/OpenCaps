import OpenCapsCore
import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var state: AppState
    @LocalState private var testText = ""

    var body: some View {
        PageScrollView {
            VStack(spacing: 14) {
                heroCard
                HStack(alignment: .top, spacing: 14) {
                    TimerCard()
                    DisplayCard()
                    HelperCard()
                }
                .fixedSize(horizontal: false, vertical: true)
                if !state.menuOnly { typingCard }
            }
            .padding(.top, 44)
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    // MARK: Hero

    private var heroSubtitle: String {
        if state.menuOnly {
            return "メニューバーのアイコンからスリープ防止を切り替えられます。"
        }
        guard state.preventionOn else {
            return "Caps Lock を押すと、Mac が眠らなくなります。"
        }
        if state.helperInstalled {
            return "Caps Lock はオンのまま。蓋を閉じても、作業を続けます。"
        }
        return "Caps Lock はオンのまま。蓋を開けている間は、眠りません。"
    }

    private var heroCard: some View {
        FramedPanel(outerRadius: 34, innerRadius: 28) {
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 0) {
                    StatusPill(
                        text: state.preventionOn ? "スリープ防止中" : "おやすみ中",
                        tone: state.preventionOn ? .blue : .neutral,
                        showsDot: true
                    )

                    Text(state.preventionOn ? "まだまだ、起きてる。" : "ひとやすみ。")
                        .font(OpenCapsFont.display(34))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .padding(.top, 10)

                    Text(heroSubtitle)
                        .font(OpenCapsFont.body(14))
                        .foregroundStyle(Palette.inkSoft)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 7)

                    Spacer(minLength: 10)

                    if state.menuOnly {
                        StatusPill(text: "メニューバーのみ", tone: .neutral)
                    } else {
                        HStack(spacing: 10) {
                            if state.preventionOn {
                                Button {
                                    state.togglePrevention()
                                } label: {
                                    HeroActionLabel(title: "おやすみにする")
                                }
                                .buttonStyle(SecondaryButtonStyle(fontSize: 14, horizontal: 20, vertical: 12))
                                .disabled(state.isTogglingCapsLock)
                            } else {
                                Button {
                                    state.togglePrevention()
                                } label: {
                                    HeroActionLabel(title: "Caps Lock をオンにする")
                                }
                                .buttonStyle(PrimaryButtonStyle(fontSize: 14, horizontal: 20, vertical: 12))
                                .disabled(state.isTogglingCapsLock)
                            }

                            Text("キーボードの Caps Lock でもOK")
                                .font(OpenCapsFont.body(11, weight: .medium))
                                .foregroundStyle(Palette.inkMuted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HeroKeyScene(isOn: state.preventionOn)
                    .frame(width: 252, height: 230)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .frame(height: 264)
        }
    }

    // MARK: Typing

    private var typingCard: some View {
        NaniCard(radius: 26, padding: 16) {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 8) {
                        IconTile(systemName: "keyboard.fill", tint: Palette.blueDeep, background: Palette.blueMist, size: 30)
                        Text("タイピングはそのまま")
                            .font(OpenCapsFont.label(15))
                            .foregroundStyle(Palette.ink)
                        typingPill
                    }
                    Text(typingDescription)
                        .font(OpenCapsFont.body(12.5))
                        .foregroundStyle(Palette.inkSoft)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 6) {
                        MiniKeycap(text: "caps lock", highlighted: true)
                        Text("+").font(OpenCapsFont.label(10)).foregroundStyle(Palette.inkMuted)
                        MiniKeycap(text: "a")
                        Text("→").font(OpenCapsFont.label(10.5)).foregroundStyle(Palette.inkMuted)
                        Text("a").font(OpenCapsFont.display(18)).foregroundStyle(Palette.ink)
                        Rectangle().fill(Palette.line).frame(width: 1, height: 16).padding(.horizontal, 4)
                        MiniKeycap(text: "shift")
                        Text("+").font(OpenCapsFont.label(10)).foregroundStyle(Palette.inkMuted)
                        MiniKeycap(text: "a")
                        Text("→").font(OpenCapsFont.label(10.5)).foregroundStyle(Palette.inkMuted)
                        Text("A").font(OpenCapsFont.display(18)).foregroundStyle(Palette.blueDeep)
                    }
                }

                Spacer(minLength: 0)

                typingAction
                    .frame(width: 232, alignment: .leading)
            }
        }
    }

    private var typingPill: some View {
        Group {
            switch state.filterState {
            case .active:
                StatusPill(text: "小文字のまま", tone: .mint, systemImage: "checkmark")
            case .permissionRequired:
                StatusPill(text: "許可が必要", tone: .amber, systemImage: "exclamationmark")
            case .inactive:
                StatusPill(text: "オフ", tone: .neutral)
            case .unavailable:
                StatusPill(text: "要確認", tone: .coral, systemImage: "exclamationmark")
            }
        }
    }

    private var typingDescription: String {
        switch state.filterState {
        case .active:
            return "Caps Lock を押しても大文字になりません。大文字にしたいときは Shift を押しながら。"
        case .permissionRequired:
            return "アクセシビリティを許可すると、Caps Lock で大文字にならなくなります。"
        case .inactive:
            return "「大文字固定を防ぐ」はオフです。設定からいつでもオンにできます。"
        case .unavailable:
            return "いまは大文字固定を防げません。設定を確認してください。"
        }
    }

    @ViewBuilder
    private var typingAction: some View {
        switch state.filterState {
        case .active:
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: "keyboard")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Palette.inkMuted)
                    Text("ここで試せるよ")
                        .font(OpenCapsFont.label(11))
                        .foregroundStyle(Palette.inkMuted)
                }
                LiveTypeField(text: $testText, placeholder: "caps lock / Shift + A", width: 232)
            }
        case .permissionRequired:
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    state.requestAccessibilityPermission()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "hand.raised.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text("アクセシビリティを許可")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryButtonStyle(fontSize: 12.5, horizontal: 12, vertical: 10, fullWidth: true))

                Text("入力内容は見ません。設定からも変更できます。")
                    .font(OpenCapsFont.body(10.5))
                    .foregroundStyle(Palette.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .inactive:
            Button {
                state.selectedPage = .settings
            } label: {
                Text("設定でオンにする")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle(fontSize: 12.5, horizontal: 12, vertical: 10, fullWidth: true))
        case .unavailable:
            Button {
                state.selectedPage = .settings
            } label: {
                Text("設定を確認する")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle(fontSize: 12.5, horizontal: 12, vertical: 10, fullWidth: true))
        }
    }
}

// MARK: - Hero scene

struct HeroKeyScene: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            Ellipse()
                .fill(isOn ? Palette.blueLight.opacity(0.34) : Color(hex: 0xDCE8F4).opacity(0.5))
                .frame(width: 224, height: 140)
                .blur(radius: 26)
                .offset(y: 32)

            VStack(alignment: .leading, spacing: -4) {
                Text("押すだけ")
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .italic()
                    .foregroundStyle(Palette.blueDeep)
                StyledCurlyArrow(color: Palette.blue, lineWidth: 2.2)
                    .frame(width: 28, height: 32)
                    .rotationEffect(.degrees(14))
                    .padding(.leading, 8)
            }
            .offset(x: -88, y: -66)

            KeycapView(isOn: isOn, width: 180)
                .rotationEffect(.degrees(-6))
                .offset(x: -6, y: 26)

            CapsMascotView(mood: isOn ? .awake : .asleep, size: 96)
                .rotationEffect(.degrees(8))
                .offset(x: 78, y: -50)

            if isOn {
                Sparkle(size: 13, color: Palette.blue)
                    .offset(x: 112, y: -66)
                Sparkle(size: 8, color: Palette.blueLight)
                    .offset(x: -108, y: 60)
            }
        }
        .frame(width: 252, height: 230)
    }
}

// MARK: - Bento cards

private struct TimerCard: View {
    @EnvironmentObject private var state: AppState

    private var options: [AutoOffOption] {
        let shortlist = AutoOffOptions.homeShortlist
        if shortlist.contains(where: { $0.minutes == state.autoOffMinutes }) {
            return shortlist
        }
        let current = AutoOffOptions.all.first { $0.minutes == state.autoOffMinutes }
            ?? AutoOffOption(minutes: state.autoOffMinutes, label: "\(state.autoOffMinutes)分")
        return [shortlist[0], current, shortlist[2], shortlist[3]]
    }

    private var caption: String {
        if let remaining = state.remainingSeconds, state.preventionOn, state.autoOffMinutes > 0 {
            return "残り \(TimerPolicy.formatRemaining(remaining))"
        }
        if state.autoOffMinutes > 0 {
            return "\(AutoOffOptions.label(for: state.autoOffMinutes))後にオフ"
        }
        return "時間が来たら自動でオフ"
    }

    var body: some View {
        NaniCard(radius: 26, padding: 16) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 9) {
                    IconTile(systemName: "timer", tint: Palette.blueDeep, background: Palette.blueMist, size: 34)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("自動オフ")
                            .font(OpenCapsFont.label(14.5))
                            .foregroundStyle(Palette.ink)
                        Text(caption)
                            .font(OpenCapsFont.body(11, weight: .medium))
                            .foregroundStyle(state.remainingSeconds != nil && state.preventionOn ? Palette.blueDeep : Palette.inkMuted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                }
                Spacer(minLength: 8)
                HStack(spacing: 5) {
                    ForEach(options) { option in
                        AutoOffChip(
                            text: option.label,
                            selected: state.autoOffMinutes == option.minutes
                        ) {
                            state.setAutoOffMinutes(option.minutes)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        }
    }
}

private struct DisplayCard: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        NaniCard(radius: 26, padding: 16) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    IconTile(systemName: "sun.max.fill", tint: Color(hex: 0xC78316), background: Palette.amberSoft, size: 34)
                    Spacer(minLength: 4)
                    Toggle("", isOn: Binding(
                        get: { state.keepDisplayAwake },
                        set: { state.setKeepDisplayAwake($0) }
                    ))
                    .toggleStyle(NaniToggleStyle())
                    .labelsHidden()
                    .accessibilityLabel("画面もオンのままにする")
                }
                Text("画面もオンのまま")
                    .font(OpenCapsFont.label(14.5))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 10)
                Text("スリープ防止中、画面が自動で暗くなりません。")
                    .font(OpenCapsFont.body(11.5))
                    .foregroundStyle(Palette.inkMuted)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        }
    }
}

private struct HelperCard: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        NaniCard(radius: 26, padding: 16) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    IconTile(systemName: "laptopcomputer", tint: Palette.blueDeep, background: Palette.blueMist, size: 34)
                    Spacer(minLength: 4)
                    trailingControl
                }
                Text("蓋を閉じても")
                    .font(OpenCapsFont.label(14.5))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 10)
                Text(description)
                    .font(OpenCapsFont.body(11.5))
                    .foregroundStyle(Palette.inkMuted)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        }
    }

    @ViewBuilder
    private var trailingControl: some View {
        if !state.helperInstalled {
            if state.helperBusy {
                ProgressView().controlSize(.small)
            } else {
                Button {
                    Task { await state.installHelper() }
                } label: {
                    Text("セットアップ")
                }
                .buttonStyle(PrimaryButtonStyle(fontSize: 12, horizontal: 13, vertical: 8))
            }
        } else {
            switch state.helperPhase {
            case .notInstalled:
                EmptyView()
            case .ready:
                StatusPill(text: "準備OK", tone: .mint, systemImage: "checkmark")
            case .starting:
                HStack(spacing: 5) {
                    ProgressView().controlSize(.mini)
                    Text("準備中").font(OpenCapsFont.label(11)).foregroundStyle(Palette.inkSoft)
                }
            case .awake:
                StatusPill(text: "作動中", tone: .blue, systemImage: "checkmark")
            case .stopping:
                HStack(spacing: 5) {
                    ProgressView().controlSize(.mini)
                    Text("更新中").font(OpenCapsFont.label(11)).foregroundStyle(Palette.inkSoft)
                }
            case .attention:
                StatusPill(text: "要確認", tone: .coral, systemImage: "exclamationmark")
            }
        }
    }

    private var description: String {
        if !state.helperInstalled {
            if state.helperError != nil, !state.helperBusy {
                return "セットアップに失敗しました。設定を確認してください。"
            }
            return state.helperBusy ? "管理者の確認を待っています…" : "管理者パスワードが1回必要です。"
        }
        switch state.helperPhase {
        case .notInstalled:
            return ""
        case .ready:
            return "スリープ防止オンで作動します。"
        case .starting:
            return "蓋を閉じても眠らないよう準備中…"
        case .awake:
            return "蓋を閉じても動き続けます。"
        case .stopping:
            return "通常のスリープに戻しています…"
        case .attention:
            return "スリープ設定を確認してください。"
        }
    }
}

struct AutoOffChip: View {
    let text: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(OpenCapsFont.label(11))
                .foregroundStyle(selected ? Color.white : Palette.inkSoft)
                .lineLimit(1)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(
                    Capsule(style: .continuous)
                        .fill(selected ? Palette.blue : Palette.blueMist)
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(selected ? Color.clear : Palette.line.opacity(0.9), lineWidth: 1)
                )
                .shadow(color: selected ? Palette.blue.opacity(0.28) : .clear, radius: 5, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct HeroActionLabel: View {
    let title: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "capslock.fill")
                .font(.system(size: 12.5, weight: .bold))
            Text(title)
        }
    }
}
