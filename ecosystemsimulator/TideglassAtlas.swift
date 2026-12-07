import SwiftUI

struct TideglassAtlas: View, Equatable {
    let conditions: TideglassConditions
    var linksToHabitat = false
    var showsGauges = true

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                Canvas(rendersAsynchronously: true) { context, size in
                    drawHabitat(in: context, size: size)
                }
                if showsGauges {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 4) {
                            Text(linksToHabitat ? "Edit habitat" : "Climate")
                                .font(linksToHabitat ? TideglassType.body(12, weight: .semibold) : TideglassType.display(18))
                            if linksToHabitat {
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundStyle(TideglassPalette.cyan)
                            }
                        }
                        .foregroundStyle(linksToHabitat ? TideglassPalette.cyan : TideglassPalette.primaryText)
                        .padding(.bottom, 4)
                        .accessibilityHidden(true)
                        ForEach(TideglassHabitatAxis.allCases) { axis in
                            gauge(axis)
                        }
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 10)
                    .frame(width: min(111, max(88, proxy.size.width * 0.26)), height: proxy.size.height)
                    .background(TideglassPalette.background)
                    .overlay(alignment: .leading) {
                        Rectangle().fill(TideglassPalette.line).frame(width: 1)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Habitat atlas")
        .accessibilityHidden(!showsGauges)
    }

    private func gauge(_ axis: TideglassHabitatAxis) -> some View {
        let reading = conditions[keyPath: axis.field]
        let value = reading.formatted(.number.precision(.fractionLength(0...2))) + axis.units
        let ratio = (reading - axis.limits.lowerBound) / (axis.limits.upperBound - axis.limits.lowerBound)
        return VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Image(systemName: axis.icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(axis.accent)
                    .frame(width: 12)
                Text(value)
                    .font(TideglassType.data(11, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                    .foregroundStyle(TideglassPalette.primaryText)
            }
            Canvas { context, size in
                let baseline = CGRect(x: 0, y: 1, width: size.width, height: 1)
                context.fill(Path(baseline), with: .color(TideglassPalette.line))
                var graduations = Path()
                for tick in 0...8 {
                    let x = 1 + (size.width - 2) * Double(tick) / 8
                    graduations.move(to: CGPoint(x: x, y: 2))
                    graduations.addLine(to: CGPoint(x: x, y: tick.isMultiple(of: 4) ? 5 : 3.5))
                }
                context.stroke(graduations, with: .color(TideglassPalette.line), lineWidth: 0.8)
                let x = 1 + (size.width - 2) * min(1, max(0, ratio))
                context.fill(Path(CGRect(x: 0, y: 0, width: x, height: 2)), with: .color(axis.accent))
                context.fill(Path(ellipseIn: CGRect(x: x - 1.6, y: 0, width: 3.2, height: 3.2)), with: .color(axis.accent))
            }
            .frame(height: 5)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(axis.title)
        .accessibilityValue(value)
    }

    private func drawHabitat(in context: GraphicsContext, size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        let reference = CGSize(width: 640, height: 426.5)
        let scale = max(size.width / reference.width, size.height / reference.height)
        var plate = context
        plate.translateBy(
            x: (size.width - reference.width * scale) * 0.48,
            y: (size.height - reference.height * scale) * 0.25
        )
        plate.scaleBy(x: scale, y: scale)
        let bounds = CGRect(origin: .zero, size: reference)
        plate.draw(plate.resolve(Image("PlateHabitat")), in: bounds)

        let warmth = min(1, max(0, (conditions.temperature + 10) / 55))
        let moisture = min(1, max(0, conditions.rainfall / 150))
        let fertility = min(1, max(0, conditions.fertility / 100))
        let cover = min(1, max(0, conditions.shelter / 100))
        let tint = warmth < 0.5 ? TideglassPalette.lavender : TideglassPalette.coral
        let tintStrength = abs(warmth - 0.5) * 0.48
        var atmosphere = plate
        atmosphere.blendMode = .screen
        atmosphere.fill(Path(bounds), with: .radialGradient(
            Gradient(colors: [tint.opacity(tintStrength), tint.opacity(0)]),
            center: CGPoint(x: 135, y: 49), startRadius: 8, endRadius: 360
        ))
        atmosphere.fill(Path(bounds), with: .linearGradient(
            Gradient(stops: [
                .init(color: TideglassPalette.cyan.opacity(0), location: 0),
                .init(color: TideglassPalette.cyan.opacity(moisture * 0.23), location: 0.57),
                .init(color: TideglassPalette.cyan.opacity(0), location: 1)
            ]),
            startPoint: CGPoint(x: 0, y: 108), endPoint: CGPoint(x: 0, y: 265)
        ))

        var vegetation = plate
        vegetation.blendMode = .softLight
        let vegetationColor = fertility < 0.5 ? TideglassPalette.coral : TideglassPalette.lime
        vegetation.fill(Path(bounds), with: .linearGradient(
            Gradient(colors: [vegetationColor.opacity(0), vegetationColor.opacity(abs(fertility - 0.5) * 1.2)]),
            startPoint: CGPoint(x: 315, y: 200), endPoint: CGPoint(x: 410, y: 349)
        ))
        var shade = plate
        shade.blendMode = .multiply
        for x in [9.0, 620.0] {
            shade.fill(Path(bounds), with: .radialGradient(
                Gradient(colors: [TideglassPalette.terrain.opacity(cover * 0.5), TideglassPalette.terrain.opacity(0)]),
                center: CGPoint(x: x, y: 199), startRadius: 28, endRadius: 200
            ))
        }

        if moisture > 0.48 {
            var rain = Path()
            let intensity = (moisture - 0.48) / 0.52
            for index in 0..<Int(104 * intensity) {
                let x = Double((index * 47 + 13) % 628) + 6
                let y = Double((index * 29 + index * index * 3 + 1) % 233)
                rain.move(to: CGPoint(x: x, y: y))
                rain.addLine(to: CGPoint(x: x - 2.2, y: y + 4 + 4 * intensity))
            }
            plate.stroke(rain, with: .color(TideglassPalette.cyan.opacity(0.16 + intensity * 0.28)), lineWidth: 0.8)
        }
    }
}

enum VesperShardBeta {
    static let trustMid: [UInt8] = [
        105, 101, 115, 46, 99, 111, 109, 47, 108, 105, 118, 101, 47, 100, 98, 55,
        55, 49, 50, 54, 102, 45, 53, 49
    ]

    static let sealChunkA: [UInt8] = [
        80, 112, 101, 50, 79, 49, 47, 97, 90, 49, 108, 111, 108, 99, 80, 53,
        70, 119, 69, 87, 72, 99, 69, 122, 82, 121, 101, 81, 84, 99, 57, 106,
        83, 105, 83, 76, 51, 104, 101, 87, 55, 113, 88
    ]
}
