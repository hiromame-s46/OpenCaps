import OpenCapsCore
import SwiftUI

struct SidebarView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                AppIconArtwork(size: 38)
                Wordmark(size: 23)
            }
            .padding(.top, 52)

            Text(state.menuOnly ? "メニューバーから操作できます。" : "Caps Lock は、起こしたままのスイッチ。")
                .font(OpenCapsFont.body(11.5, weight: .medium))
                .foregroundStyle(Palette.inkSoft)
                .padding(.top, 10)

            VStack(spacing: 6) {
                SidebarNavButton(
                    title: "ホーム",
                    systemName: "house.fill",
                    selected: state.selectedPage == .home
                ) {
                    state.selectedPage = .home
                }
                SidebarNavButton(
                    title: "設定",
                    systemName: "gearshape.fill",
                    selected: state.selectedPage == .settings
                ) {
                    state.selectedPage = .settings
                }
            }
            .padding(.top, 26)

            Spacer(minLength: 12)

            privacyCard
                .padding(.bottom, 12)

            statusCard

            Text("OpenCaps \(AppInfo.version)")
                .font(OpenCapsFont.body(10.5, weight: .medium))
                .foregroundStyle(Palette.inkMuted)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
                .padding(.bottom, 16)
        }
        .padding(.horizontal, 18)
        .frame(width: 238, alignment: .leading)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.white.opacity(0.66))
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Palette.line.opacity(0.75))
                .frame(width: 1)
        }
    }

    private var privacyCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                Circle()
                    .fill(Palette.blueMist)
                    .frame(width: 36, height: 36)
                Image(systemName: "lock.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Palette.inkSoft)
            }
            Text("入力は見ません")
                .font(OpenCapsFont.label(13))
                .foregroundStyle(Palette.ink)
                .padding(.top, 2)
            Text("入力内容は保存も送信もしません。\nこの Mac だけで完結します。")
                .font(OpenCapsFont.body(11))
                .foregroundStyle(Palette.inkSoft)
                .lineSpacing(2.5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.72))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(
                    Palette.line,
                    style: StrokeStyle(lineWidth: 1.2, dash: [5, 5])
                )
        )
    }

    private var statusCard: some View {
        HStack(spacing: 8) {
            CapsMascotView(mood: state.preventionOn ? .awake : .asleep, size: 46)
                .frame(width: 46, height: 46)
            VStack(alignment: .leading, spacing: 2) {
                Text(state.preventionOn ? "いまは、起きてる" : "いまは、おやすみ中")
                    .font(OpenCapsFont.label(12))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Text(state.menuOnly ? "メニューバーのみ" : "Caps Lock \(state.preventionOn ? "オン" : "オフ")")
                    .font(OpenCapsFont.body(10.5, weight: .medium))
                    .foregroundStyle(Palette.inkSoft)
                if let remaining = state.remainingSeconds, state.preventionOn, state.autoOffMinutes > 0 {
                    Text("あと \(TimerPolicy.formatRemaining(remaining))")
                        .font(OpenCapsFont.rounded(10.5, weight: .bold))
                        .foregroundStyle(Palette.blueDeep)
                        .padding(.top, 1)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(state.preventionOn ? Palette.blueWash.opacity(0.68) : Palette.blueMist)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Palette.blue.opacity(state.preventionOn ? 0.22 : 0.08), lineWidth: 1)
        )
    }
}

private struct SidebarNavButton: View {
    let title: String
    let systemName: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemName)
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 18)
                Text(title)
                    .font(OpenCapsFont.label(14.5))
                Spacer(minLength: 0)
            }
            .foregroundStyle(selected ? Color.white : Palette.inkSoft)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(selected ? Palette.blue : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(selected ? Color.white.opacity(0.3) : Color.clear, lineWidth: 1)
            )
            .shadow(color: selected ? Palette.blue.opacity(0.3) : .clear, radius: 10, x: 0, y: 6)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
