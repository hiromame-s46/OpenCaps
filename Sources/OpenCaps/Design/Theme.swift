import AppKit
import CoreText
import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

enum Palette {
    static let canvasTop = Color(hex: 0xF4FAFF)
    static let canvas = Color(hex: 0xEAF5FF)
    static let canvasBottom = Color(hex: 0xDFEEFF)
    static let ink = Color(hex: 0x0B1622)
    static let inkSoft = Color(hex: 0x53667A)
    static let inkMuted = Color(hex: 0x8B9BAD)
    static let blue = Color(hex: 0x4B9BFF)
    static let blueDeep = Color(hex: 0x2D80F2)
    static let blueLight = Color(hex: 0x8BC6FF)
    static let blueWash = Color(hex: 0xD7EAFF)
    static let blueMist = Color(hex: 0xEDF6FF)
    static let line = Color(hex: 0xD4E5F6)
    static let lineSoft = Color(hex: 0xE8F1FA)
    static let mint = Color(hex: 0x25C486)
    static let mintSoft = Color(hex: 0xDEF8ED)
    static let lime = Color(hex: 0xA4EC5C)
    static let amber = Color(hex: 0xFFAE3D)
    static let amberSoft = Color(hex: 0xFFF2DC)
    static let coral = Color(hex: 0xF27067)
    static let coralSoft = Color(hex: 0xFFE9E6)
    static let lilac = Color(hex: 0xDCD6FF)
    static let pink = Color(hex: 0xFFD7E8)
    static let trackOff = Color(hex: 0xD7E3F0)
}

/// Alias that reaches the `State` property wrapper directly. The `@State`
/// spelling is a macro that needs an Xcode-hosted compiler plugin, which is not
/// available in a Command Line Tools-only setup; `@LocalState` behaves the same.
typealias LocalState<Value> = State<Value>

enum OpenCapsFont {
    static let blackName = "RoundedMplus1c-Black"
    static let extraBoldName = "RoundedMplus1c-ExtraBold"
    static let boldName = "RoundedMplus1c-Bold"

    static func black(size: CGFloat) -> Font { .custom(blackName, size: size) }
    static func extraBold(size: CGFloat) -> Font { .custom(extraBoldName, size: size) }
    static func bold(size: CGFloat) -> Font { .custom(boldName, size: size) }
    static func display(_ size: CGFloat) -> Font { .custom(blackName, size: size) }
    static func heading(_ size: CGFloat) -> Font { .custom(extraBoldName, size: size) }
    static func label(_ size: CGFloat) -> Font { .custom(boldName, size: size) }
    static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }
    static func rounded(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

enum FontLoader {
    private static var didRegister = false

    static func registerFonts() {
        guard !didRegister else { return }
        didRegister = true
        guard let resourceURL = Bundle.main.resourceURL else { return }
        let fontDirectory = resourceURL.appendingPathComponent("Fonts")
        for name in ["MPLUSRounded1c-Bold", "MPLUSRounded1c-ExtraBold", "MPLUSRounded1c-Black"] {
            let url = fontDirectory.appendingPathComponent("\(name).ttf")
            guard FileManager.default.fileExists(atPath: url.path) else { continue }
            var error: Unmanaged<CFError>?
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        }
    }
}

// MARK: - Background

struct CanvasBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Palette.canvasTop, Palette.canvas, Palette.canvasBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Palette.blueLight.opacity(0.28))
                .frame(width: 420, height: 420)
                .blur(radius: 80)
                .offset(x: 240, y: -280)
            Circle()
                .fill(Palette.lilac.opacity(0.32))
                .frame(width: 360, height: 360)
                .blur(radius: 90)
                .offset(x: -260, y: 300)
            Circle()
                .fill(Palette.pink.opacity(0.24))
                .frame(width: 300, height: 300)
                .blur(radius: 85)
                .offset(x: 230, y: 330)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Surfaces

struct NaniCard<Content: View>: View {
    var radius: CGFloat = 26
    var padding: CGFloat = 18
    var fill: Color = .white
    var border: Color = Color.white.opacity(0.95)
    @ViewBuilder var content: () -> Content

    init(
        radius: CGFloat = 26,
        padding: CGFloat = 18,
        fill: Color = .white,
        border: Color = Color.white.opacity(0.95),
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.radius = radius
        self.padding = padding
        self.fill = fill
        self.border = border
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(border, lineWidth: 1)
            )
            .shadow(color: Palette.blue.opacity(0.10), radius: 20, x: 0, y: 12)
    }
}

/// Nani-style framed panel: a soft blue outer tray with a white inner card.
struct FramedPanel<Content: View>: View {
    var outerRadius: CGFloat = 34
    var innerRadius: CGFloat = 28
    var tray: Color = Palette.blueWash.opacity(0.62)
    @ViewBuilder var content: () -> Content

    init(
        outerRadius: CGFloat = 34,
        innerRadius: CGFloat = 28,
        tray: Color = Palette.blueWash.opacity(0.62),
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.outerRadius = outerRadius
        self.innerRadius = innerRadius
        self.tray = tray
        self.content = content
    }

    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: innerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.white, Color(hex: 0xF8FCFF)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: innerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.95), lineWidth: 1.5)
            )
            .padding(7)
            .background(
                RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                    .fill(tray)
            )
            .overlay(
                RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.65), lineWidth: 1)
            )
            .shadow(color: Palette.blue.opacity(0.12), radius: 22, x: 0, y: 12)
    }
}

struct IconTile: View {
    let systemName: String
    var tint: Color = Palette.blue
    var background: Color?
    var size: CGFloat = 36

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.43, weight: .bold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.34, style: .continuous)
                    .fill(background ?? tint.opacity(0.13))
            )
    }
}

// MARK: - Pills & chips

enum PillTone {
    case blue, mint, neutral, amber, coral

    var foreground: Color {
        switch self {
        case .blue: return Palette.blueDeep
        case .mint: return Color(hex: 0x138A5C)
        case .neutral: return Palette.inkSoft
        case .amber: return Color(hex: 0xA6650B)
        case .coral: return Color(hex: 0xC2453D)
        }
    }

    var background: Color {
        switch self {
        case .blue: return Palette.blueWash.opacity(0.85)
        case .mint: return Palette.mintSoft
        case .neutral: return Color(hex: 0xEEF3F8)
        case .amber: return Palette.amberSoft
        case .coral: return Palette.coralSoft
        }
    }

    var dot: Color {
        switch self {
        case .blue: return Palette.blue
        case .mint: return Palette.mint
        case .neutral: return Palette.inkMuted
        case .amber: return Palette.amber
        case .coral: return Palette.coral
        }
    }
}

struct StatusPill: View {
    let text: String
    var tone: PillTone = .blue
    var systemImage: String?
    var showsDot: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            if showsDot {
                Circle()
                    .fill(tone.dot)
                    .frame(width: 7, height: 7)
            }
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 10, weight: .bold))
            }
            Text(text)
                .font(OpenCapsFont.label(11.5))
                .lineLimit(1)
        }
        .foregroundStyle(tone.foreground)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule(style: .continuous).fill(tone.background))
    }
}

struct MiniKeycap: View {
    let text: String
    var highlighted: Bool = false

    var body: some View {
        Text(text)
            .font(OpenCapsFont.label(10.5))
            .foregroundStyle(highlighted ? .white : Palette.inkSoft)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(highlighted ? Palette.blue : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(highlighted ? Palette.blue : Palette.line, lineWidth: 1)
            )
            .shadow(color: Palette.ink.opacity(0.06), radius: 1.5, x: 0, y: 1.5)
    }
}

// MARK: - Toggle

struct NaniToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                configuration.isOn.toggle()
            }
        } label: {
            ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                Capsule(style: .continuous)
                    .fill(
                        configuration.isOn
                            ? AnyShapeStyle(LinearGradient(
                                colors: [Palette.blueLight, Palette.blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            : AnyShapeStyle(Palette.trackOff)
                    )
                    .frame(width: 46, height: 27)
                Circle()
                    .fill(.white)
                    .frame(width: 21, height: 21)
                    .padding(3)
                    .shadow(color: Palette.ink.opacity(0.16), radius: 2.5, x: 0, y: 1)
            }
            .frame(width: 46, height: 27)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(configuration.isOn ? "オン" : "オフ")
    }
}

extension View {
    func naniToggleAccessibility(_ label: String) -> some View {
        accessibilityLabel(label)
    }
}

// MARK: - Buttons

struct PrimaryButtonStyle: ButtonStyle {
    var fontSize: CGFloat = 14.5
    var horizontal: CGFloat = 22
    var vertical: CGFloat = 13
    var fullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(OpenCapsFont.label(fontSize))
            .foregroundStyle(.white)
            .padding(.horizontal, horizontal)
            .padding(.vertical, vertical)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x5DAAFF), Palette.blue, Palette.blueDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(Color.white.opacity(0.38), lineWidth: 1)
            )
            .shadow(
                color: Palette.blue.opacity(configuration.isPressed ? 0.16 : 0.34),
                radius: configuration.isPressed ? 6 : 14,
                x: 0,
                y: configuration.isPressed ? 3 : 8
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var fontSize: CGFloat = 13.5
    var horizontal: CGFloat = 18
    var vertical: CGFloat = 11
    var fullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(OpenCapsFont.label(fontSize))
            .foregroundStyle(Palette.blueDeep)
            .padding(.horizontal, horizontal)
            .padding(.vertical, vertical)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white)
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(Palette.blue.opacity(0.38), lineWidth: 1.4)
            )
            .shadow(color: Palette.blue.opacity(configuration.isPressed ? 0.04 : 0.12), radius: 8, x: 0, y: 4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct SoftButtonStyle: ButtonStyle {
    var fontSize: CGFloat = 13
    var horizontal: CGFloat = 16
    var vertical: CGFloat = 10
    var tint: Color = Palette.blueDeep
    var background: Color = Palette.blueMist

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(OpenCapsFont.label(fontSize))
            .foregroundStyle(tint)
            .padding(.horizontal, horizontal)
            .padding(.vertical, vertical)
            .background(Capsule(style: .continuous).fill(background))
            .overlay(Capsule(style: .continuous).strokeBorder(tint.opacity(0.16), lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

// MARK: - Misc

struct SectionHeading: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(OpenCapsFont.heading(28))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
            if let subtitle {
                Text(subtitle)
                    .font(OpenCapsFont.body(14.5))
                    .foregroundStyle(Palette.inkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
        }
    }
}

struct Sparkle: View {
    var size: CGFloat = 14
    var color: Color = Palette.blue

    var body: some View {
        Image(systemName: "sparkle")
            .font(.system(size: size, weight: .black))
            .foregroundStyle(color)
    }
}

/// A hand-drawn feeling curly arrow.
struct CurlyArrow: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.24, y: h * 0.02))
        path.addCurve(
            to: CGPoint(x: w * 0.46, y: h * 0.52),
            control1: CGPoint(x: w * 0.02, y: h * 0.26),
            control2: CGPoint(x: w * 0.82, y: h * 0.16)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.80, y: h * 0.86),
            control1: CGPoint(x: w * 0.24, y: h * 0.82),
            control2: CGPoint(x: w * 0.84, y: h * 0.62)
        )
        path.move(to: CGPoint(x: w * 0.60, y: h * 0.74))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.80, y: h * 0.88),
            control: CGPoint(x: w * 0.72, y: h * 0.76)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.66),
            control: CGPoint(x: w * 0.86, y: h * 0.82)
        )
        return path
    }
}

struct StyledCurlyArrow: View {
    var color: Color = Palette.blue
    var lineWidth: CGFloat = 2.4

    var body: some View {
        CurlyArrow()
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
    }
}


// MARK: - Snapshot support

private struct SnapshotModeKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// When true, page scroll views render their content directly so SwiftUI's
    /// `ImageRenderer` (which does not draw `ScrollView` content) can snapshot them.
    var snapshotMode: Bool {
        get { self[SnapshotModeKey.self] }
        set { self[SnapshotModeKey.self] = newValue }
    }
}

struct PageScrollView<Content: View>: View {
    @Environment(\.snapshotMode) private var snapshotMode
    @ViewBuilder var content: () -> Content

    var body: some View {
        if snapshotMode {
            VStack(spacing: 0) { content() }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            ScrollView(.vertical, showsIndicators: false) {
                content()
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}
