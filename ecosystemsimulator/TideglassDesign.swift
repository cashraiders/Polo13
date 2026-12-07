import SwiftUI

enum TideglassPalette {
    static let background = hex(0x0B1722)
    static let opalSky = hex(0x152C39)
    static let surface = hex(0x142735)
    static let surfaceRaised = hex(0x203846)
    static let line = hex(0x435B66)
    static let primaryText = hex(0xF7F4E9)
    static let secondaryText = hex(0xCEDADC)
    static let mutedText = hex(0xABBDC3)
    static let lime = hex(0xB1E3C8)
    static let cyan = hex(0x9BDAD8)
    static let coral = hex(0xF6BD97)
    static let lavender = hex(0xCEC1EB)
    static let blackInk = hex(0x10251F)
    static let horizon = hex(0x406271)
    static let mountain = hex(0x244454)
    static let terrain = hex(0x21423E)
    static let moss = hex(0x426152)
    static let water = hex(0x487975)

    private static func hex(_ value: UInt32) -> Color {
        Color(
            red: Double((value >> 16) & 255) / 255,
            green: Double((value >> 8) & 255) / 255,
            blue: Double(value & 255) / 255
        )
    }
}

enum TideglassType {
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    static func data(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

enum TideglassMetrics {
    static let gutter: CGFloat = 22
    static let panelRadius: CGFloat = 18
}

struct TideglassHeader: View {
    let kicker: String
    let title: String
    let subtitle: String
    @ScaledMetric(relativeTo: .caption2) private var kickerSize = 11.0
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 40.0
    @ScaledMetric(relativeTo: .body) private var subtitleSize = 15.0

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !kicker.isEmpty {
                HStack(spacing: 8) {
                    Capsule()
                        .fill(TideglassPalette.coral)
                        .frame(width: 19, height: 2)
                        .accessibilityHidden(true)
                    Text(kicker.uppercased())
                        .font(TideglassType.data(kickerSize, weight: .semibold))
                        .tracking(1.6)
                        .foregroundStyle(TideglassPalette.cyan)
                }
                .padding(.bottom, 2)
            }
            Text(title)
                .font(TideglassType.display(titleSize))
                .tracking(-1.3)
                .foregroundStyle(TideglassPalette.primaryText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(TideglassType.body(subtitleSize))
                    .foregroundStyle(TideglassPalette.secondaryText)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }
}

struct TideglassCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        let outline = RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius, style: .continuous)
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TideglassPalette.surface, in: outline)
            .overlay {
                outline.strokeBorder(
                    LinearGradient(colors: [TideglassPalette.line.opacity(0.9), TideglassPalette.line.opacity(0.35)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 0.8
                )
                .allowsHitTesting(false)
            }
    }
}

struct TideglassBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: TideglassPalette.opalSky, location: 0),
                    .init(color: TideglassPalette.background, location: 0.48),
                    .init(color: TideglassPalette.background, location: 1)
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            Canvas(rendersAsynchronously: true) { context, size in
                var contours = Path()
                for level in 0..<8 {
                    let inset = CGFloat(level) * 13
                    contours.move(to: CGPoint(x: size.width - 206 + inset, y: -2))
                    contours.addCurve(
                        to: CGPoint(x: size.width + 2, y: 170 - inset),
                        control1: CGPoint(x: size.width - 110 + inset, y: 13),
                        control2: CGPoint(x: size.width - 164 + inset, y: 146 - inset)
                    )
                }
                context.stroke(contours, with: .color(TideglassPalette.cyan.opacity(0.085)), lineWidth: 0.75)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct TideglassCapsuleButton: ButtonStyle {
    var prominent = false
    @ScaledMetric(relativeTo: .body) private var labelSize = 15.0

    func makeBody(configuration: Configuration) -> some View {
        let outline = RoundedRectangle(cornerRadius: 13, style: .continuous)
        return configuration.label
            .font(TideglassType.body(labelSize, weight: .semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(prominent ? TideglassPalette.blackInk : TideglassPalette.primaryText)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, minHeight: 49)
            .background(prominent ? TideglassPalette.lime : TideglassPalette.surfaceRaised, in: outline)
            .overlay {
                outline.strokeBorder(prominent ? TideglassPalette.primaryText.opacity(0.2) : TideglassPalette.line,
                                     lineWidth: 0.8)
                    .allowsHitTesting(false)
            }
            .opacity(configuration.isPressed ? 0.76 : 1)
            .contentShape(outline)
    }
}

struct TideglassEmblem: View {
    var body: some View {
        Canvas { context, size in
            let unit = min(size.width, size.height) / 100
            context.translateBy(x: (size.width - 100 * unit) / 2, y: (size.height - 100 * unit) / 2)
            context.scaleBy(x: unit, y: unit)
            let rim = Path(ellipseIn: CGRect(x: 4, y: 4, width: 92, height: 92))
            context.stroke(rim, with: .color(TideglassPalette.cyan), lineWidth: 2.4)

            var landscape = context
            landscape.clip(to: Path(ellipseIn: CGRect(x: 8, y: 8, width: 84, height: 84)))
            let moon = Path(ellipseIn: CGRect(x: 56, y: 20, width: 13, height: 13))
            landscape.fill(moon, with: .color(TideglassPalette.coral))

            var peaks = Path()
            peaks.move(to: CGPoint(x: 7, y: 59))
            peaks.addLine(to: CGPoint(x: 34, y: 30))
            peaks.addLine(to: CGPoint(x: 54, y: 54))
            peaks.addLine(to: CGPoint(x: 71, y: 39))
            peaks.addLine(to: CGPoint(x: 95, y: 60))
            peaks.addLine(to: CGPoint(x: 95, y: 90))
            peaks.addLine(to: CGPoint(x: 7, y: 90))
            peaks.closeSubpath()
            landscape.fill(peaks, with: .color(TideglassPalette.horizon))
            var ridge = Path()
            ridge.move(to: CGPoint(x: 7, y: 59))
            ridge.addLine(to: CGPoint(x: 34, y: 30))
            ridge.addLine(to: CGPoint(x: 27, y: 49))
            ridge.addLine(to: CGPoint(x: 39, y: 44))
            ridge.addLine(to: CGPoint(x: 54, y: 54))
            landscape.fill(ridge, with: .color(TideglassPalette.lime))

            var channel = Path()
            channel.move(to: CGPoint(x: 9, y: 65))
            channel.addQuadCurve(to: CGPoint(x: 58, y: 55), control: CGPoint(x: 22, y: 52))
            channel.addQuadCurve(to: CGPoint(x: 49, y: 66), control: CGPoint(x: 79, y: 58))
            channel.addQuadCurve(to: CGPoint(x: 77, y: 84), control: CGPoint(x: 20, y: 74))
            channel.addLine(to: CGPoint(x: 44, y: 92))
            channel.addQuadCurve(to: CGPoint(x: 40, y: 65), control: CGPoint(x: 4, y: 73))
            channel.addQuadCurve(to: CGPoint(x: 49, y: 59), control: CGPoint(x: 60, y: 59))
            channel.addQuadCurve(to: CGPoint(x: 9, y: 65), control: CGPoint(x: 25, y: 58))
            landscape.fill(channel, with: .color(TideglassPalette.cyan))
        }
        .accessibilityHidden(true)
    }
}

enum VesperShardAlpha {
    static let tokenBitsHead: [UInt8] = [
        0, 1, 1, 0, 1, 1, 0, 1, 0, 0, 1, 1, 0, 1, 0, 0,
        0, 1, 1, 1, 0, 0, 1, 0, 0, 1, 1, 0, 1, 0, 0, 0
    ]

    static let trustHead: [UInt8] = [
        104, 116, 116, 112, 115, 58, 47, 47, 119, 119, 119, 46, 112, 114, 105, 118,
        97, 99, 121, 112, 111, 108, 105, 99
    ]
}
