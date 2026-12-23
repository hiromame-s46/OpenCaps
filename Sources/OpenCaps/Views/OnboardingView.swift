import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var state: AppState
    @LocalState private var step: Int
    @LocalState private var testText: String = ""

    private let totalSteps = 4

    init(initialStep: Int = 0) {
        _step = State(initialValue: initialStep)
    }

    var body: some View {
        ZStack {
            CanvasBackground()

            VStack(spacing: 0) {
                topBar
                    .padding(.top, 18)
                    .padding(.horizontal, 30)

                ZStack {
                    stepContent
                        .id(step)
                        .transition(.opacity)
                }
                .frame(maxWidth: 920, maxHeight: .infinity, alignment: .center)
                .padding(.horizontal, 30)
                .padding(.bottom, 18)
            }
        }
        .preferredColorScheme(.light)
    }

    // MARK: Top bar

    private var topBar: some View {
        ZStack {
            HStack(spacing: 6) {
                ForEach(0..<totalSteps, id: \.self) { index in
                    Capsule(style: .continuous)
                        .fill(index == step ? Palette.blue : (index < step ? Palette.blueLight.opacity(0.75) : Color.white.opacity(0.9)))
                        .frame(width: index == step ? 34 : 18, height: 6)
                }
            }

            HStack {
                Button {
                    guard step > 0 else { return }
                    withAnimation(.easeInOut(duration: 0.22)) { step = state.menuOnly ? 0 : step - 1 }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Palette.inkSoft)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color.white.opacity(0.9)))
                        .overlay(Circle().strokeBorder(Palette.line.opacity(0.9), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .opacity(step == 0 ? 0 : 1)
                .disabled(step == 0)
                .accessibilityLabel("戻る")

                Spacer()

                if step == 0 {
                    Button("メニューバーのみで使う") {
                        state.setMenuOnly(true)
                        withAnimation(.easeInOut(duration: 0.22)) { step = 3 }
                    }
                    .disabled(state.isTogglingCapsLock)
                    .buttonStyle(.plain)
                    .font(OpenCapsFont.label(13))
                    .foregroundStyle(Palette.blueDeep)
                    .padding(.trailing, 16)
                }

                Button("あとで") {
                    state.finishOnboarding()
                }
                .buttonStyle(.plain)
                .font(OpenCapsFont.label(13))
                .foregroundStyle(Palette.blueDeep)
                .frame(height: 34)
                .accessibilityLabel("オンボーディングをスキップ")
            }
            .padding(.leading, 58)
        }
        .frame(height: 40)
    }

    // MARK: Steps

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case 0: welcomeStep
        case 1: howItWorksStep
        case 2: typingStep
        default: finishStep
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(Palette.blueLight.opacity(0.22))
                    .frame(width: 148, height: 148)
                    .blur(radius: 10)
                AppIconArtwork(size: 108)
                Sparkle(size: 15, color: Palette.blue)
                    .offset(x: 72, y: -48)
                Sparkle(size: 9, color: Palette.blueLight)
                    .offset(x: -76, y: 38)
                Circle()
                    .fill(Palette.lime)
                    .frame(width: 10, height: 10)
                    .offset(x: -68, y: -42)
            }
            .frame(width: 190, height: 148)

            Wordmark(size: 50)
                .padding(.top, 6)

            Text("Caps Lock で、Mac を起こしたまま。")
                .font(OpenCapsFont.heading(28))
                .foregroundStyle(Palette.ink)
                .padding(.top, 14)

            Text("Caps Lock をオンにするだけ。\n眠らないスイッチに変わります。")
                .font(OpenCapsFont.body(15.5))
                .foregroundStyle(Palette.inkSoft)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.top, 10)

            Button {
                state.setMenuOnly(false)
                withAnimation(.easeInOut(duration: 0.22)) { step = 1 }
            } label: {
                Text(state.menuOnly ? "Caps Lock と連携する" : "はじめる")
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 17, horizontal: 58, vertical: 16))
            .padding(.top, 26)

            HStack(spacing: 8) {
                MiniKeycap(text: "caps lock", highlighted: true)
                Text("押すだけ")
                    .font(OpenCapsFont.label(12))
                    .foregroundStyle(Palette.inkSoft)
                Sparkle(size: 10, color: Palette.blue)
            }
            .padding(.top, 18)
        }
    }

    private var howItWorksStep: some View {
        VStack(spacing: 0) {
            SectionHeading(
                title: "押すだけ。オンで起きてる、オフでおやすみ。",
                subtitle: "Caps Lock をオンにしている間だけ、Mac はスリープしません。"
            )

            HStack(spacing: 12) {
                StateDemoCard(isOn: true)
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Palette.blueDeep)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color.white))
                    .overlay(Circle().strokeBorder(Palette.line, lineWidth: 1))
                    .shadow(color: Palette.blue.opacity(0.14), radius: 8, x: 0, y: 4)
                StateDemoCard(isOn: false)
            }
            .padding(.top, 24)

            Text("蓋を閉じても続ける準備は、最後のステップで。")
                .font(OpenCapsFont.body(12.5))
                .foregroundStyle(Palette.inkMuted)
                .padding(.top, 16)

            Button {
                withAnimation(.easeInOut(duration: 0.22)) { step = 2 }
            } label: {
                Text("つぎへ")
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 16, horizontal: 44, vertical: 14))
            .padding(.top, 16)
        }
    }

    private var typingStep: some View {
        VStack(spacing: 0) {
            SectionHeading(
                title: "Caps Lock は、スイッチだけ。",
                subtitle: "オンにしても大文字にはなりません。大文字にしたいときは、Shift を押しながら。"
            )

            HStack(alignment: .top, spacing: 16) {
                NaniCard(radius: 28, padding: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top, spacing: 18) {
                            TypingExample(keys: ["caps lock", "a"], result: "a", caption: "小文字のまま", highlightedKey: true)
                            Rectangle()
                                .fill(Palette.lineSoft)
                                .frame(width: 1, height: 64)
                            TypingExample(keys: ["shift", "a"], result: "A", caption: "Shift で大文字", highlightedKey: false)
                            Spacer(minLength: 0)
                        }

                        Divider().overlay(Palette.lineSoft)

                        VStack(alignment: .leading, spacing: 7) {
                            HStack(spacing: 6) {
                                Image(systemName: "keyboard")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Palette.blue)
                                Text("ここで試してみよう")
                                    .font(OpenCapsFont.label(12))
                                    .foregroundStyle(Palette.inkSoft)
                            }
                            LiveTypeField(text: $testText, placeholder: "caps lock / Shift + A")
                        }
                    }
                }
                .frame(width: 486)

                PermissionStatusCard()
                    .frame(width: 340)
            }
            .padding(.top, 22)

            Button {
                withAnimation(.easeInOut(duration: 0.22)) { step = 3 }
            } label: {
                Text("つぎへ")
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 16, horizontal: 44, vertical: 14))
            .padding(.top, 22)
        }
    }

    private var finishStep: some View {
        VStack(spacing: 0) {
            SectionHeading(
                title: state.helperInstalled ? "準備完了！" : "最後に、蓋を閉じる準備。",
                subtitle: state.helperInstalled
                    ? "スリープ防止をオンにすれば、蓋を閉じても作業を続けられます。"
                    : "MacBook の蓋を閉じても動かすには、一度だけ管理者パスワードが必要です。"
            )

            VStack(spacing: 0) {
                HStack(alignment: .center, spacing: 14) {
                    IconTile(
                        systemName: "laptopcomputer",
                        tint: Palette.blueDeep,
                        background: Palette.blueWash.opacity(0.8),
                        size: 46
                    )
                    VStack(alignment: .leading, spacing: 4) {
                        Text("蓋を閉じてもスリープしない")
                            .font(OpenCapsFont.label(15.5))
                            .foregroundStyle(Palette.ink)
                        Text(finishSetupDescription)
                            .font(OpenCapsFont.body(12.5))
                            .foregroundStyle(Palette.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 10)
                    finishSetupControl
                }

                if state.helperBusy {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small)
                        Text("表示されたダイアログで管理者パスワードを入力してください。")
                            .font(OpenCapsFont.body(12))
                            .foregroundStyle(Palette.inkSoft)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 10)
                }
                if let error = state.helperError {
                    Text(error)
                        .font(OpenCapsFont.body(12))
                        .foregroundStyle(Palette.coral)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 10)
                } else if let notice = state.helperNotice, state.helperInstalled {
                    Text(notice)
                        .font(OpenCapsFont.body(12))
                        .foregroundStyle(Palette.mint)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 10)
                }

                Divider().overlay(Palette.lineSoft).padding(.vertical, 14)

                HStack(alignment: .center, spacing: 14) {
                    IconTile(
                        systemName: "power",
                        tint: Palette.mint,
                        background: Palette.mintSoft,
                        size: 46
                    )
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ログイン時に自動で開く")
                            .font(OpenCapsFont.label(15.5))
                            .foregroundStyle(Palette.ink)
                        Text(state.canManageLoginItem
                             ? "Mac を起動したら、メニューバーで待機します。"
                             : "「アプリケーション」にインストールすると使えます。")
                            .font(OpenCapsFont.body(12.5))
                            .foregroundStyle(Palette.inkSoft)
                    }
                    Spacer(minLength: 10)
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

                Divider().overlay(Palette.lineSoft).padding(.vertical, 14)

                HStack(spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Palette.inkMuted)
                    Text("入力内容の保存・送信はしません。ネットワークも使いません。")
                        .font(OpenCapsFont.body(12))
                        .foregroundStyle(Palette.inkMuted)
                    Spacer(minLength: 0)
                }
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
            .shadow(color: Palette.blue.opacity(0.11), radius: 22, x: 0, y: 12)
            .frame(maxWidth: 720)
            .padding(.top, 24)

            Text("蓋を閉じない使い方なら、セットアップは不要です。")
                .font(OpenCapsFont.body(12))
                .foregroundStyle(Palette.inkMuted)
                .padding(.top, 12)

            Button {
                state.finishOnboarding()
            } label: {
                Text("OpenCaps をはじめる")
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 16, horizontal: 40, vertical: 15))
            .padding(.top, 18)
        }
    }

    private var finishSetupDescription: String {
        if state.helperInstalled {
            return "セットアップ済み。スリープ防止中は蓋を閉じても動き続けます。"
        }
        if state.helperBusy {
            return "管理者の確認を待っています…"
        }
        return "管理者パスワードで一度だけセットアップします。"
    }

    @ViewBuilder
    private var finishSetupControl: some View {
        if state.helperBusy {
            ProgressView().controlSize(.small)
        } else if state.helperInstalled {
            StatusPill(text: "準備OK", tone: .mint, systemImage: "checkmark")
        } else {
            Button {
                Task { await state.installHelper() }
            } label: {
                Text("セットアップ")
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 13, horizontal: 18, vertical: 10))
        }
    }
}

// MARK: - Onboarding pieces

private struct StateDemoCard: View {
    let isOn: Bool

    var body: some View {
        FramedPanel(
            outerRadius: 32,
            innerRadius: 26,
            tray: isOn ? Palette.blueWash.opacity(0.88) : Color.white.opacity(0.55)
        ) {
            VStack(alignment: .leading, spacing: 0) {
                StatusPill(
                    text: isOn ? "Caps Lock オン" : "Caps Lock オフ",
                    tone: isOn ? .blue : .neutral,
                    showsDot: true
                )

                ZStack {
                    if isOn {
                        Circle()
                            .fill(Palette.blueLight.opacity(0.25))
                            .frame(width: 120, height: 120)
                            .blur(radius: 16)
                            .offset(x: -34, y: 4)
                    }
                    KeycapView(isOn: isOn, width: 122)
                        .rotationEffect(.degrees(-5))
                        .offset(x: -46, y: 6)
                    CapsMascotView(mood: isOn ? .awake : .asleep, size: 74)
                        .rotationEffect(.degrees(7))
                        .offset(x: 62, y: -18)
                    if isOn {
                        Sparkle(size: 12, color: Palette.blue)
                            .offset(x: 96, y: -40)
                        Sparkle(size: 8, color: Palette.blueLight)
                            .offset(x: -110, y: -40)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 130)

                Text(isOn ? "スリープしない" : "いつもどおり")
                    .font(OpenCapsFont.heading(21))
                    .foregroundStyle(Palette.ink)
                Text(isOn ? "蓋を閉じても、作業は続きます。" : "Mac は通常どおり眠れます。")
                    .font(OpenCapsFont.body(12.5))
                    .foregroundStyle(Palette.inkSoft)
                    .padding(.top, 4)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct TypingExample: View {
    let keys: [String]
    let result: String
    let caption: String
    let highlightedKey: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 5) {
                ForEach(Array(keys.enumerated()), id: \.offset) { index, key in
                    if index > 0 {
                        Text("+")
                            .font(OpenCapsFont.label(11))
                            .foregroundStyle(Palette.inkMuted)
                    }
                    MiniKeycap(text: key, highlighted: highlightedKey && index == 0)
                }
                Text("→")
                    .font(OpenCapsFont.label(12))
                    .foregroundStyle(Palette.inkMuted)
                    .padding(.horizontal, 1)
                Text(result)
                    .font(OpenCapsFont.display(31))
                    .foregroundStyle(result == "A" ? Palette.blueDeep : Palette.ink)
                    .frame(minWidth: 24, alignment: .leading)
            }
            Text(caption)
                .font(OpenCapsFont.body(11.5, weight: .medium))
                .foregroundStyle(Palette.inkSoft)
        }
    }
}

struct PermissionStatusCard: View {
    @EnvironmentObject private var state: AppState
    var compact: Bool = false

    var body: some View {
        NaniCard(radius: 28, padding: compact ? 16 : 20, fill: .white) {
            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch state.filterState {
        case .active:
            iconCircle(systemName: "checkmark", tint: Palette.mint, background: Palette.mintSoft)
            title("準備OK")
            bodyText("どのアプリでも、Caps Lock で大文字にならなくなります。")
            privacyLine
        case .permissionRequired:
            iconCircle(systemName: "hand.raised.fill", tint: Color(hex: 0xB06D0C), background: Palette.amberSoft)
            title("アクセシビリティの許可")
            bodyText("大文字固定だけをオフにするために使います。入力内容は見ません。")
            Button {
                state.requestAccessibilityPermission()
            } label: {
                Text("許可する")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 13.5, horizontal: 18, vertical: 11, fullWidth: true))
            .padding(.top, 12)
            Button("システム設定を開く") {
                state.openAccessibilitySettings()
            }
            .buttonStyle(.plain)
            .font(OpenCapsFont.label(11.5))
            .foregroundStyle(Palette.inkSoft)
            .padding(.top, 8)
        case .inactive:
            iconCircle(systemName: "textformat", tint: Palette.inkSoft, background: Color(hex: 0xEEF3F8))
            title("「大文字固定を防ぐ」はオフです")
            bodyText("設定からいつでもオンにできます。")
            Button {
                state.setPreventAllCaps(true)
                state.requestAccessibilityPermission()
            } label: {
                Text("オンにする")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 13.5, horizontal: 18, vertical: 11, fullWidth: true))
            .padding(.top, 12)
        case .unavailable:
            iconCircle(systemName: "exclamationmark", tint: Palette.coral, background: Palette.coralSoft)
            title("フィルターを開始できません")
            bodyText("アクセシビリティの許可を確認して、もう一度お試しください。")
            Button {
                state.requestAccessibilityPermission()
            } label: {
                Text("もう一度試す")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle(fontSize: 13.5, horizontal: 18, vertical: 11, fullWidth: true))
            .padding(.top, 12)
        }
    }

    private func iconCircle(systemName: String, tint: Color, background: Color) -> some View {
        ZStack {
            Circle().fill(background).frame(width: 46, height: 46)
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(tint)
        }
    }

    private func title(_ text: String) -> some View {
        Text(text)
            .font(OpenCapsFont.heading(compact ? 16 : 19))
            .foregroundStyle(Palette.ink)
            .padding(.top, 12)
    }

    private func bodyText(_ text: String) -> some View {
        Text(text)
            .font(OpenCapsFont.body(12.5))
            .foregroundStyle(Palette.inkSoft)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6)
    }

    private var privacyLine: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.fill")
                .font(.system(size: 9.5, weight: .bold))
            Text("入力内容は保存も送信もしません。")
                .font(OpenCapsFont.body(11.5))
        }
        .foregroundStyle(Palette.inkMuted)
        .padding(.top, 12)
    }
}
