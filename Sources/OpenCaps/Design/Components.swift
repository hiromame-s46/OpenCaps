import SwiftUI

// MARK: - Wordmark

struct Wordmark: View {
    var size: CGFloat = 30
    var color: Color = Palette.ink
    var showsStar: Bool = true

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Text("OpenCaps")
                .font(.custom(OpenCapsFont.blackName, size: size))
                .foregroundStyle(color)
                .transformEffect(CGAffineTransform(a: 1, b: 0, c: -0.10, d: 1, tx: 0, ty: 0))
                .padding(.trailing, size * 0.10)
            if showsStar {
                Sparkle(size: size * 0.28, color: Palette.blue)
                    .offset(x: -size * 0.02, y: -size * 0.02)
            }
        }
        .padding(.leading, size * 0.04)
        .padding(.top, size * 0.08)
        .fixedSize()
    }
}

// MARK: - Caps Lock keycap illustration

struct KeycapView: View {
    let isOn: Bool
    var width: CGFloat = 170
    var legend: String = "caps lock"
    var showsLED: Bool = true

    var body: some View {
        let height = width * 0.78
        let lipOffset = width * 0.06
        let radius = width * 0.15

        ZStack(alignment: .topLeading) {
            // Lower lip
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isOn
                            ? [Color(hex: 0x3D8AF5), Color(hex: 0x1B60D2)]
                            : [Color(hex: 0xC6D8EB), Color(hex: 0xA1B9D4)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height)
                .offset(y: lipOffset)

            // Top face
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isOn
                            ? [Color.white, Color(hex: 0xE1F0FF)]
                            : [Color.white, Color(hex: 0xEDF3F9)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.95), lineWidth: max(1, width * 0.012))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .inset(by: 1)
                        .strokeBorder(
                            isOn ? Color(hex: 0xBFDDFB) : Color(hex: 0xD4E2F0),
                            lineWidth: 1
                        )
                )
                .frame(width: width, height: height)
                .shadow(
                    color: Color(hex: 0x1D5FBF).opacity(isOn ? 0.22 : 0.10),
                    radius: width * 0.06,
                    x: 0,
                    y: width * 0.035
                )

            if showsLED {
                Circle()
                    .fill(isOn ? Palette.lime.opacity(0.75) : Color.clear)
                    .frame(width: width * 0.13, height: width * 0.13)
                    .blur(radius: width * 0.035)
                    .position(x: width * 0.81, y: height * 0.27)
                Circle()
                    .fill(isOn ? Palette.lime : Color(hex: 0xC5D4E3))
                    .frame(width: width * 0.07, height: width * 0.07)
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(isOn ? 0.65 : 0.5), lineWidth: 1)
                    )
                    .position(x: width * 0.81, y: height * 0.27)
            }

            Text(legend)
                .font(OpenCapsFont.bold(size: width * 0.108))
                .foregroundStyle(isOn ? Palette.ink : Palette.inkSoft.opacity(0.82))
                .frame(width: width, alignment: .center)
                .position(x: width / 2, y: height * 0.70)
        }
        .frame(width: width, height: height + lipOffset, alignment: .topLeading)
    }
}

// MARK: - Mascot

struct CapsMascotView: View {
    enum Mood {
        case awake
        case asleep
    }

    var mood: Mood = .awake
    var size: CGFloat = 120

    private var isAsleep: Bool { mood == .asleep }

    var body: some View {
        let s = size
        let bodyWidth = s * 0.82
        let bodyHeight = s * 0.60
        let centerY = s * 0.545
        let lipOffset = s * 0.07
        let radius = s * 0.19
        let eyeY = centerY - s * 0.025
        let eyeOffset = s * 0.108

        ZStack {
            // Antenna stem
            Capsule()
                .fill(isAsleep ? Color(hex: 0xA9BDD3) : Palette.blueLight)
                .frame(width: s * 0.035, height: s * 0.10)
                .position(x: s * 0.70, y: s * 0.205)

            // Antenna light
            if !isAsleep {
                Circle()
                    .fill(Palette.lime.opacity(0.8))
                    .frame(width: s * 0.17, height: s * 0.17)
                    .blur(radius: s * 0.05)
                    .position(x: s * 0.70, y: s * 0.135)
            }
            Circle()
                .fill(isAsleep ? Color(hex: 0xBECEDF) : Palette.lime)
                .frame(width: s * 0.10, height: s * 0.10)
                .overlay(Circle().strokeBorder(.white.opacity(0.7), lineWidth: max(1, s * 0.012)))
                .position(x: s * 0.70, y: s * 0.135)

            // Lower lip
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isAsleep
                            ? [Color(hex: 0xB6CBE1), Color(hex: 0x8FA8C4)]
                            : [Color(hex: 0x3F8DF7), Color(hex: 0x226BD8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: bodyWidth, height: bodyHeight)
                .position(x: s / 2, y: centerY + lipOffset)

            // Top face
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isAsleep
                            ? [Color.white, Color(hex: 0xEDF3F9)]
                            : [Color.white, Color(hex: 0xDFEEFF)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.98), lineWidth: max(1.5, s * 0.022))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .inset(by: max(1, s * 0.018))
                        .strokeBorder(
                            isAsleep ? Color(hex: 0xD9E6F3) : Color(hex: 0xC4E0FB),
                            lineWidth: max(1, s * 0.012)
                        )
                )
                .frame(width: bodyWidth, height: bodyHeight)
                .position(x: s / 2, y: centerY)
                .shadow(
                    color: Color(hex: 0x1D5FBF).opacity(isAsleep ? 0.10 : 0.22),
                    radius: s * 0.055,
                    x: 0,
                    y: s * 0.035
                )

            // Cheeks
            Circle()
                .fill(Color(hex: 0xFF8FA8).opacity(isAsleep ? 0.22 : 0.42))
                .frame(width: s * 0.095, height: s * 0.07)
                .position(x: s * 0.27, y: centerY + s * 0.085)
            Circle()
                .fill(Color(hex: 0xFF8FA8).opacity(isAsleep ? 0.22 : 0.42))
                .frame(width: s * 0.095, height: s * 0.07)
                .position(x: s * 0.73, y: centerY + s * 0.085)

            // Eyes
            if isAsleep {
                SleepyEyeShape()
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: max(1.5, s * 0.034), lineCap: .round))
                    .frame(width: s * 0.115, height: s * 0.048)
                    .position(x: s / 2 - eyeOffset, y: eyeY)
                SleepyEyeShape()
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: max(1.5, s * 0.034), lineCap: .round))
                    .frame(width: s * 0.115, height: s * 0.048)
                    .position(x: s / 2 + eyeOffset, y: eyeY)
            } else {
                eye(at: CGPoint(x: s / 2 - eyeOffset, y: eyeY), size: s)
                eye(at: CGPoint(x: s / 2 + eyeOffset, y: eyeY), size: s)
            }

            // Smile
            SmileShape()
                .stroke(
                    Palette.ink.opacity(isAsleep ? 0.65 : 1),
                    style: StrokeStyle(lineWidth: max(1.5, s * 0.032), lineCap: .round)
                )
                .frame(width: s * 0.12, height: s * 0.05)
                .position(x: s / 2, y: centerY + s * 0.128)

            if isAsleep {
                Text("z")
                    .font(OpenCapsFont.black(size: s * 0.16))
                    .foregroundStyle(Palette.blue.opacity(0.85))
                    .rotationEffect(.degrees(10))
                    .position(x: s * 0.87, y: s * 0.18)
                Text("z")
                    .font(OpenCapsFont.black(size: s * 0.11))
                    .foregroundStyle(Palette.blue.opacity(0.55))
                    .rotationEffect(.degrees(14))
                    .position(x: s * 0.96, y: s * 0.07)
                    .opacity(size > 60 ? 1 : 0)
            }
        }
        .frame(width: s, height: s)
    }

    private func eye(at point: CGPoint, size s: CGFloat) -> some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(Palette.ink)
                .frame(width: s * 0.088, height: s * 0.138)
            Circle()
                .fill(.white)
                .frame(width: s * 0.032, height: s * 0.032)
                .offset(x: -s * 0.014, y: -s * 0.034)
            Circle()
                .fill(.white.opacity(0.72))
                .frame(width: s * 0.015, height: s * 0.015)
                .offset(x: s * 0.016, y: s * 0.022)
        }
        .position(x: point.x, y: point.y)
    }
}

private struct SmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.45)
        )
        return path
    }
}

private struct SleepyEyeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.5)
        )
        return path
    }
}

// MARK: - App icon artwork

struct AppIconArtwork: View {
    var size: CGFloat = 120

    var body: some View {
        let radius = size * 0.235
        ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x7BD0FF), Color(hex: 0x479CFF), Color(hex: 0x2B71EE)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.62), .white.opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: max(1, size * 0.014)
                        )
                )
                .overlay(
                    Circle()
                        .fill(.white.opacity(0.15))
                        .frame(width: size * 0.42, height: size * 0.42)
                        .offset(x: -size * 0.28, y: -size * 0.30)
                        .blur(radius: size * 0.02)
                        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                )

            Sparkle(size: size * 0.075, color: .white.opacity(0.92))
                .offset(x: size * 0.275, y: -size * 0.27)
            Sparkle(size: size * 0.042, color: .white.opacity(0.72))
                .offset(x: -size * 0.29, y: size * 0.21)

            CapsMascotView(mood: .awake, size: size * 0.64)
                .offset(y: size * 0.025)
        }
        .frame(width: size, height: size)
    }
}

/// A full app icon including the transparent macOS icon margin.
struct AppIconExportView: View {
    var canvas: CGFloat = 1024

    var body: some View {
        let art = canvas * 0.80
        ZStack {
            Color.clear
            AppIconArtwork(size: art)
        }
        .frame(width: canvas, height: canvas)
    }
}

// MARK: - Live typing field

struct LiveTypeField: View {
    @Binding var text: String
    @Environment(\.snapshotMode) private var snapshotMode
    var placeholder: String = "ここに打ってみよう"
    var width: CGFloat?

    var body: some View {
        ZStack(alignment: .leading) {
            if snapshotMode {
                // `ImageRenderer` cannot draw a live NSTextField, so previews show
                // a static lookalike instead.
                Text(text.isEmpty ? placeholder : text)
                    .font(OpenCapsFont.body(14.5, weight: .medium))
                    .foregroundStyle(text.isEmpty ? Palette.inkMuted : Palette.ink)
                    .padding(.horizontal, 14)
            } else {
                if text.isEmpty {
                    Text(placeholder)
                        .font(OpenCapsFont.body(13.5))
                        .foregroundStyle(Palette.inkMuted)
                        .padding(.horizontal, 14)
                        .allowsHitTesting(false)
                }
                TextField("", text: $text)
                    .textFieldStyle(.plain)
                    .font(OpenCapsFont.body(14.5, weight: .medium))
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 14)
                    .accessibilityLabel(placeholder)
            }
        }
        .frame(width: width, height: 42)
        .frame(maxWidth: width == nil ? .infinity : nil)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Palette.blueMist)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Palette.blue.opacity(0.26), lineWidth: 1.2)
        )
    }
}
