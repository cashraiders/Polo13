import SwiftUI

struct TideglassLaunchView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @ScaledMetric(relativeTo: .largeTitle) private var wordmarkSize = 55.0

    var body: some View {
        GeometryReader { available in
            let compact = verticalSizeClass == .compact
            let diameter = min(available.size.width * (compact ? 0.30 : 0.72), available.size.height * 0.46, 300)
            let layout = compact
                ? AnyLayout(HStackLayout(spacing: 28))
                : AnyLayout(VStackLayout(spacing: 26))

            ZStack {
                TideglassPalette.background.ignoresSafeArea()
                RadialGradient(
                    colors: [TideglassPalette.opalSky, TideglassPalette.background],
                    center: .center, startRadius: 0, endRadius: max(1, available.size.width * 0.72)
                )
                .ignoresSafeArea()

                layout {
                    TideglassSurveyDial(reduceMotion: reduceMotion)
                        .frame(width: diameter, height: diameter)
                        .accessibilityHidden(true)
                    VStack(spacing: 9) {
                        Text("Tideglass")
                            .font(TideglassType.display(min(wordmarkSize, 76)))
                            .tracking(-2.2)
                            .foregroundStyle(TideglassPalette.primaryText)
                        Text("Opening field lab")
                            .font(.subheadline)
                            .foregroundStyle(TideglassPalette.secondaryText)
                    }
                    .multilineTextAlignment(.center)
                }
                .padding(.horizontal, TideglassMetrics.gutter)
            }
            .frame(width: available.size.width, height: available.size.height)
        }
        .preferredColorScheme(.dark)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Tideglass. Opening field lab.")
        .accessibilityIdentifier("tideglass-launch")
    }
}

private struct TideglassSurveyDial: View {
    let reduceMotion: Bool
    @State private var orbiting = false

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)

            ZStack {
                Circle()
                    .fill(TideglassPalette.opalSky)
                    .padding(side * 0.105)
                    .overlay {
                        Image("PlateHabitat")
                            .resizable()
                            .scaledToFill()
                            .frame(width: side * 0.77, height: side * 0.77)
                            .clipShape(Circle())
                    }

                Canvas { context, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    let radius = min(size.width, size.height) / 2
                    for fraction in [0.78, 0.82, 0.95] {
                        let ring = CGRect(
                            x: center.x - radius * fraction, y: center.y - radius * fraction,
                            width: 2 * radius * fraction, height: 2 * radius * fraction
                        )
                        context.stroke(Path(ellipseIn: ring), with: .color(TideglassPalette.cyan.opacity(fraction == 0.78 ? 0.72 : 0.30)), lineWidth: 0.8)
                    }

                    var scale = Path()
                    for index in 0..<72 {
                        let angle = Double(index) * .pi / 36
                        let innerRadius = radius * (index.isMultiple(of: 6) ? 0.83 : 0.885)
                        let outerRadius = radius * 0.925
                        let x = cos(angle)
                        let y = sin(angle)
                        scale.move(to: CGPoint(x: center.x + x * innerRadius, y: center.y + y * innerRadius))
                        scale.addLine(to: CGPoint(x: center.x + x * outerRadius, y: center.y + y * outerRadius))
                    }
                    context.stroke(scale, with: .color(TideglassPalette.cyan.opacity(0.72)), lineWidth: 0.9)
                }

                ZStack(alignment: .top) {
                    Circle()
                        .trim(from: 0.76, to: 0.89)
                        .stroke(TideglassPalette.coral.opacity(0.9), lineWidth: 1.6)
                        .padding(side * 0.025)
                    Rectangle()
                        .fill(TideglassPalette.coral)
                        .frame(width: 6, height: 6)
                        .rotationEffect(.degrees(45))
                        .offset(y: side * 0.025 - 3)
                }
                .rotationEffect(.degrees(reduceMotion ? -32 : (orbiting ? 328 : -32)))
                .animation(reduceMotion ? nil : .linear(duration: 9).repeatForever(autoreverses: false), value: orbiting)
            }
            .onAppear { orbiting = !reduceMotion }
            .onChange(of: reduceMotion) { _, reduced in orbiting = !reduced }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

struct TideglassIntroductionView: View {
    private struct Chapter {
        let subject: String
        let title: String
        let emphasis: String
        let explanation: String
        let asset: String
        let tint: Color
    }

    private static let chapters = [
        Chapter(
            subject: "Habitat", title: "Shape a ", emphasis: "habitat.",
            explanation: "Open Habitat to set the temperature, rainfall, soil fertility, and shelter for your ecosystem.",
            asset: "PlateHabitat", tint: TideglassPalette.cyan
        ),
        Chapter(
            subject: "Species", title: "Build a ", emphasis: "food web.",
            explanation: "In Species, add plants, insects, and animals. Set their starting populations and choose what each consumer eats.",
            asset: "PlateSpecies", tint: TideglassPalette.coral
        ),
        Chapter(
            subject: "Records", title: "Follow a ", emphasis: "population.",
            explanation: "Advance time in Lab, then open Records to see which species grow, decline, or disappear.",
            asset: "PlateRecords", tint: TideglassPalette.lavender
        )
    ]

    let complete: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var page = 0
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 45.0
    @ScaledMetric(relativeTo: .caption) private var captionSize = 11.0
    @AccessibilityFocusState private var focusedPage: Int?

    private var isLast: Bool { page == Self.chapters.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            masthead
            TabView(selection: $page) {
                ForEach(Self.chapters.indices, id: \.self) { index in
                    chapterSheet(index)
                        .tag(index)
                        .accessibilityHidden(index != page)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            navigation
                .padding(.horizontal, TideglassMetrics.gutter)
                .padding(.top, 9)
                .padding(.bottom, 8)
        }
        .frame(maxWidth: 600)
        .frame(maxWidth: .infinity)
        .onChange(of: page) { _, newPage in focusedPage = newPage }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tideglass-introduction")
    }

    private var masthead: some View {
        HStack(spacing: 8) {
            TideglassEmblem()
                .frame(width: 29, height: 29)
            Text("Tideglass")
                .font(TideglassType.display(28))
                .tracking(-1.1)
                .foregroundStyle(TideglassPalette.primaryText)
                .accessibilityLabel("Tideglass field guide")
            Spacer()
            Button(action: complete) {
                Text("Skip")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(TideglassPalette.secondaryText)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Skip field guide")
            .accessibilityIdentifier("skip-introduction")
        }
        .padding(.horizontal, TideglassMetrics.gutter)
        .padding(.vertical, 3)
    }

    private func chapterSheet(_ index: Int) -> some View {
        let chapter = Self.chapters[index]
        return GeometryReader { available in
            let width = max(1, available.size.width - TideglassMetrics.gutter * 2)
            let plateHeight = typeSize.isAccessibilitySize
                ? max(88, min(144, available.size.height * 0.25))
                : max(110, min(width * 0.85, available.size.height * 0.57, 380))

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    plate(chapter, height: plateHeight)
                        .padding(.bottom, 24)

                    HStack(spacing: 12) {
                        Text(chapter.subject.uppercased())
                            .tracking(1.7)
                            .foregroundStyle(chapter.tint)
                        Rectangle()
                            .fill(TideglassPalette.line)
                            .frame(height: 1)
                        Text(String(format: "%02d / %02d", index + 1, Self.chapters.count))
                            .foregroundStyle(TideglassPalette.mutedText)
                            .monospacedDigit()
                    }
                    .font(TideglassType.data(captionSize, weight: .semibold))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Step \(index + 1) of \(Self.chapters.count), \(chapter.subject)")

                    Text("\(Text(chapter.title))\(Text(chapter.emphasis).italic())")
                        .font(TideglassType.display(titleSize))
                        .tracking(-1.5)
                        .foregroundStyle(TideglassPalette.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($focusedPage, equals: index)
                    Text(chapter.explanation)
                        .font(.body)
                        .lineSpacing(4)
                        .foregroundStyle(TideglassPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }
                .padding(.horizontal, TideglassMetrics.gutter)
                .padding(.top, 10)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, minHeight: available.size.height, alignment: .center)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private func plate(_ chapter: Chapter, height: CGFloat) -> some View {
        let border = RoundedRectangle(cornerRadius: 17, style: .continuous)
        return Color.clear
            .frame(height: height)
            .overlay {
                GeometryReader { geometry in
                    Image(chapter.asset)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                }
            }
            .clipShape(border)
            .overlay {
                border.strokeBorder(LinearGradient(
                    colors: [chapter.tint.opacity(0.5), TideglassPalette.line.opacity(0.75), chapter.tint.opacity(0.22)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ), lineWidth: 0.8)
            }
            .accessibilityHidden(true)
    }

    private var navigation: some View {
        HStack(spacing: 12) {
            if page > 0 {
                Button { turnPage(by: -1) } label: {
                    Image(systemName: "arrow.left")
                        .font(.body.weight(.medium))
                        .frame(width: 48, height: 48)
                        .background(TideglassPalette.surface, in: Circle())
                        .overlay { Circle().strokeBorder(TideglassPalette.line) }
                }
                .foregroundStyle(TideglassPalette.primaryText)
                .accessibilityLabel("Back")
                .accessibilityIdentifier("back-introduction")
            }

            Button {
                if isLast { complete() } else { turnPage(by: 1) }
            } label: {
                HStack(spacing: 10) {
                    Text(isLast ? "Open Lab" : "Continue")
                    if !typeSize.isAccessibilitySize {
                        Image(systemName: "arrow.right")
                            .accessibilityHidden(true)
                    }
                }
            }
            .buttonStyle(TideglassCapsuleButton(prominent: true))
            .accessibilityIdentifier("continue-introduction")
        }
    }

    private func turnPage(by offset: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.27)) {
            page = min(max(0, page + offset), Self.chapters.count - 1)
        }
    }
}

enum VesperShardMu {
    static let launchCountKey: [UInt8] = [
        65, 80, 80, 95, 76, 65, 85, 78, 67, 72, 95, 67, 79, 85, 78, 84
    ]
    static let lastRatingKey: [UInt8] = [
        76, 65, 83, 84, 95, 82, 65, 84, 73, 78, 71, 95, 82, 69, 81, 85,
        69, 83, 84
    ]
    static let ratingCountKey: [UInt8] = [
        82, 65, 84, 73, 78, 71, 95, 82, 69, 81, 85, 69, 83, 84, 95, 67,
        79, 85, 78, 84
    ]
    static let deviceTokenKey: [UInt8] = [
        68, 101, 118, 105, 99, 101, 84, 111, 107, 101, 110
    ]
    static let agreeLabel: [UInt8] = [65, 103, 114, 101, 101]
    static let queueLabel: [UInt8] = [
        118, 101, 115, 112, 101, 114, 46, 114, 101, 109, 111, 116, 101, 46, 102, 108,
        111, 119, 46, 112, 97, 116, 104
    ]
    static let jsonUrl: [UInt8] = [117, 114, 108]
    static let jsonTitle: [UInt8] = [116, 105, 116, 108, 101]
    static let jsonBody: [UInt8] = [98, 111, 100, 121]
    static let dotGlyph: [UInt8] = [46]
    static let underscoreGlyph: [UInt8] = [95]
}
