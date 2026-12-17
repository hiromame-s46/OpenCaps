import SwiftUI

struct RootWindowView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        Group {
            if state.didCompleteOnboarding {
                MainWindowView()
            } else {
                OnboardingView()
            }
        }
        .preferredColorScheme(.light)
    }
}

struct MainWindowView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        HStack(spacing: 0) {
            SidebarView()

            ZStack {
                CanvasBackground()

                Group {
                    switch state.selectedPage {
                    case .home:
                        HomeView()
                    case .settings:
                        SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .overlay(alignment: .bottom) {
                if let message = state.lastError {
                    ToastBanner(message: message) {
                        state.lastError = nil
                    }
                    .padding(.bottom, 18)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.canvas)
        .preferredColorScheme(.light)
    }
}

struct ToastBanner: View {
    let message: String
    let dismiss: () -> Void

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Palette.coral)
            Text(message)
                .font(OpenCapsFont.body(12.5, weight: .medium))
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
            Button(action: dismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Palette.inkSoft)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Palette.blueMist))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("閉じる")
        }
        .padding(.leading, 14)
        .padding(.trailing, 8)
        .padding(.vertical, 9)
        .background(
            Capsule(style: .continuous)
                .fill(Color.white)
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(Palette.coral.opacity(0.25), lineWidth: 1)
        )
        .shadow(color: Palette.ink.opacity(0.14), radius: 18, x: 0, y: 8)
    }
}
