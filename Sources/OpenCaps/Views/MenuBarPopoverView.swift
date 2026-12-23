import OpenCapsCore
import SwiftUI

struct MenuBarPopoverView: View {
    @EnvironmentObject private var state: AppState

    private var quickOptions: [AutoOffOption] {
        AutoOffOptions.homeShortlist
    }

    var body: some View {
        ZStack {
            CanvasBackground()

            VStack(spacing: 11) {
                header

                statusCard

                quickCard

                Toggle("メニューバーのみ（Caps Lock 連携なし）", isOn: Binding(
                    get: { state.menuOnly },
                    set: { state.setMenuOnly($0) }
                ))
                .toggleStyle(.switch)
                .controlSize(.small)
                .font(OpenCapsFont.label(12))
                .disabled(state.isTogglingCapsLock)
                .padding(.horizontal, 6)
            }
            .frame(width: 312, alignment: .leading)
            .padding(16)
        }
        .frame(width: 344, height: 486)
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack(spacing: 9) {
            AppIconArtwork(size: 30)
            Wordmark(size: 18)
            UpdateBadge(updates: state.updates)
            Spacer()
            Button {
                state.openWindow(page: .settings)
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Palette.inkSoft)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.white.opacity(0.92)))
                    .overlay(Circle().strokeBorder(Palette.line.opacity(0.9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("設定を開く")

            Button {
                state.requestQuit()
            } label: {
                Image(systemName: "power")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Palette.inkSoft)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.white.opacity(0.92)))
                    .overlay(Circle().strokeBorder(Palette.line.opacity(0.9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("OpenCaps を終了")
        }
    }

    private var statusCard: some View {
        NaniCard(radius: 24, padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 6) {
                    VStack(alignment: .leading, spacing: 0) {
                        StatusPill(
                            text: state.preventionOn ? "スリープ防止中" : "おやすみ中",
                            tone: state.preventionOn ? .blue : .neutral,
                            showsDot: true
                        )
                        Text(state.preventionOn ? "まだ、起きてる。" : "ひとやすみ。")
                            .font(OpenCapsFont.display(23))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)
                            .padding(.top, 8)
                        Text(state.menuOnly ? "キーボードとは連動しません。" : state.preventionOn
                             ? "Caps Lock はオンのまま。Mac は眠りません。"
                             : "Caps Lock を押すと、Mac が眠らなくなります。")
                            .font(OpenCapsFont.body(11.5))
                            .foregroundStyle(Palette.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 3)
                    }
                    Spacer(minLength: 0)
                    CapsMascotView(mood: state.preventionOn ? .awake : .asleep, size: 76)
                        .frame(width: 76, height: 76)
                }

                if state.preventionOn {
                    Button {
                        state.togglePrevention()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: state.menuOnly ? "power" : "capslock.fill")
                                .font(.system(size: 11.5, weight: .bold))
                            Text("おやすみにする")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle(fontSize: 13, horizontal: 16, vertical: 10, fullWidth: true))
                    .disabled(state.isTogglingCapsLock)
                } else {
                    Button {
                        state.togglePrevention()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: state.menuOnly ? "power" : "capslock.fill")
                                .font(.system(size: 11.5, weight: .bold))
                            Text(state.menuOnly ? "スリープ防止をオンにする" : "Caps Lock をオンにする")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle(fontSize: 13, horizontal: 16, vertical: 10, fullWidth: true))
                    .disabled(state.isTogglingCapsLock)
                }
            }
        }
    }

    private var quickCard: some View {
        NaniCard(radius: 22, padding: 13) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 9) {
                    HStack(spacing: 8) {
                        IconTile(systemName: "timer", tint: Palette.blueDeep, background: Palette.blueMist, size: 28)
                        Text("自動オフ")
                            .font(OpenCapsFont.label(13))
                            .foregroundStyle(Palette.ink)
                        Spacer()
                        if state.preventionOn, state.autoOffMinutes > 0, let remaining = state.remainingSeconds {
                            StatusPill(
                                text: "残り \(TimerPolicy.formatRemaining(remaining))",
                                tone: .blue,
                                systemImage: "timer"
                            )
                        }
                    }
                    HStack(spacing: 5) {
                        ForEach(quickOptions) { option in
                            AutoOffChip(
                                text: option.label,
                                selected: state.autoOffMinutes == option.minutes
                            ) {
                                state.setAutoOffMinutes(option.minutes)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.leading, 36)
                }

                Rectangle()
                    .fill(Palette.lineSoft)
                    .frame(height: 1)
                    .padding(.vertical, 9)
                    .padding(.leading, 36)

                HStack(spacing: 8) {
                    IconTile(systemName: "sun.max.fill", tint: Color(hex: 0xC78316), background: Palette.amberSoft, size: 28)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("画面もオンのまま")
                            .font(OpenCapsFont.label(13))
                            .foregroundStyle(Palette.ink)
                        Text("自動で暗くしない")
                            .font(OpenCapsFont.body(10.5))
                            .foregroundStyle(Palette.inkMuted)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { state.keepDisplayAwake },
                        set: { state.setKeepDisplayAwake($0) }
                    ))
                    .toggleStyle(NaniToggleStyle())
                    .labelsHidden()
                    .scaleEffect(0.9)
                    .accessibilityLabel("画面もオンのままにする")
                }

                Rectangle()
                    .fill(Palette.lineSoft)
                    .frame(height: 1)
                    .padding(.vertical, 9)
                    .padding(.leading, 36)

                Button {
                    state.openWindow(page: .settings)
                } label: {
                    HStack(spacing: 8) {
                        IconTile(systemName: "laptopcomputer", tint: Palette.blueDeep, background: Palette.blueMist, size: 28)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("蓋を閉じても")
                                .font(OpenCapsFont.label(13))
                                .foregroundStyle(Palette.ink)
                            Text(helperCaption)
                                .font(OpenCapsFont.body(10.5))
                                .foregroundStyle(Palette.inkMuted)
                        }
                        Spacer()
                        helperBadge
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var helperCaption: String {
        if !state.helperInstalled { return "タップしてセットアップ" }
        switch state.helperPhase {
        case .notInstalled: return ""
        case .ready: return "スリープ防止オンで作動します"
        case .starting: return "準備中…"
        case .awake: return "作動中。蓋を閉じても続きます"
        case .stopping: return "通常のスリープに戻しています…"
        case .attention: return "設定を確認してください"
        }
    }

    @ViewBuilder
    private var helperBadge: some View {
        if !state.helperInstalled {
            StatusPill(text: "未設定", tone: .neutral)
        } else {
            switch state.helperPhase {
            case .ready:
                StatusPill(text: "準備OK", tone: .mint, systemImage: "checkmark")
            case .awake:
                StatusPill(text: "作動中", tone: .blue, systemImage: "checkmark")
            case .attention:
                StatusPill(text: "要確認", tone: .coral, systemImage: "exclamationmark")
            case .starting, .stopping:
                ProgressView().controlSize(.mini)
            case .notInstalled:
                EmptyView()
            }
        }
    }
}
