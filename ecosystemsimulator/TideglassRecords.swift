import Accessibility
import Charts
import Observation
import SwiftUI
import UIKit

@Observable
private final class TideglassPopulationSelection {
    var shownSpecies: Set<UUID>?
    var inspectedDay: Int?
}

struct TideglassRecordsView: View {
    private enum RecordPage: String, CaseIterable {
        case populations = "Population"
        case web = "Food Web"
    }
    
    private struct FeedingBranch: Identifiable {
        let food: TideglassSpecies
        let consumers: [TideglassSpecies]
        
        var id: UUID { food.id }
    }
    
    let model: TideglassLab
    @State private var page = RecordPage.populations
    @State private var populationSelection = TideglassPopulationSelection()
    @Environment(\.dynamicTypeSize) private var typeSize
    
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                TideglassJournalMasthead(
                    title: "Records",
                    section: "Observation log",
                    plate: "PlateRecords"
                )
                recordNavigation
                
                switch page {
                case .populations:
                    TideglassPopulationRecord(
                        source: TideglassPopulationSource(history: model.history, species: model.species + model.retiredSpecies),
                        selection: populationSelection
                    )
                    extinctionPanel
                case .web:
                    feedingPanel
                }
            }
            .padding(.horizontal, TideglassMetrics.gutter)
            .padding(.top, 18)
            .padding(.bottom, 26)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }

    private var recordNavigation: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 4))
            : AnyLayout(HStackLayout(spacing: 4))
        return layout {
            ForEach(RecordPage.allCases, id: \.self) { choice in
                let selected = page == choice
                Button {
                    page = choice
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: choice == .populations ? "chart.xyaxis.line" : "point.3.connected.trianglepath.dotted")
                            .accessibilityHidden(true)
                        Text(choice.rawValue)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(selected ? TideglassPalette.blackInk : TideglassPalette.secondaryText)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(.horizontal, 4)
                    .background {
                        if selected {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(TideglassPalette.lavender)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(TideglassPalette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(TideglassPalette.line.opacity(0.7))
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Record type")
    }
    
    private var extinctionPanel: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Extinctions")
                    .font(.title2).fontDesign(.serif)
                    .accessibilityAddTraits(.isHeader)
                
                if model.extinctions.isEmpty {
                    recordsEmpty(
                        "No extinctions recorded",
                        detail: "A species appears here when its population reaches zero.",
                        icon: "waveform.path"
                    )
                } else {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(model.extinctions.reversed()) { extinction in
                            HStack(spacing: 10) {
                                Image(systemName: "arrow.down.right")
                                    .font(TideglassType.body(12, weight: .semibold))
                                    .foregroundStyle(TideglassPalette.coral)
                                    .frame(width: 30, height: 30)
                                    .background(TideglassPalette.coral.opacity(0.12), in: Circle())
                                    .accessibilityHidden(true)
                                Text(extinction.speciesName)
                                    .font(.subheadline.weight(.medium))
                                Spacer(minLength: 8)
                                Text("DAY \(extinction.day)")
                                    .font(.caption.monospaced())
                                    .foregroundStyle(TideglassPalette.coral)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
            }
        }
    }
    
    private var feedingPanel: some View {
        let branches = feedingBranches
        
        return LazyVStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("FOOD SOURCE")
                Image(systemName: "arrow.right")
                    .accessibilityHidden(true)
                Text("CONSUMER")
            }
            .font(.caption.monospaced().weight(.semibold))
            .tracking(0.7)
            .foregroundStyle(TideglassPalette.cyan)
            .accessibilityLabel("Food source to consumer")
            
            Text("Each arrow follows a diet you set in the Species tab. The counts are for day \(model.day).")
                .font(.subheadline)
                .foregroundStyle(TideglassPalette.secondaryText)
            
            if branches.isEmpty {
                TideglassCard {
                    recordsEmpty(
                        "No feeding links",
                        detail: "Edit an insect or animal in the Species tab and select a species for its diet.",
                        icon: "point.3.connected.trianglepath.dotted"
                    )
                }
            } else {
                ForEach(branches) { branch in
                    feedingCard(for: branch)
                }
            }
        }
    }
    
    private func feedingCard(for branch: FeedingBranch) -> some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 13) {
                ecosystemNode(branch.food, role: "Food source")
                
                LazyVStack(alignment: .leading, spacing: 9) {
                    ForEach(branch.consumers) { consumer in
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.turn.down.right")
                                .font(TideglassType.body(14, weight: .medium))
                                .foregroundStyle(TideglassPalette.cyan)
                                .frame(width: 28)
                                .accessibilityHidden(true)
                            ecosystemNode(consumer, role: "Consumer")
                        }
                    }
                }
            }
        }
    }
    
    private func ecosystemNode(_ species: TideglassSpecies, role: String) -> some View {
        let count = model.populations[species.id] ?? 0
        let accent = kindColor(species.kind)
        
        return HStack(spacing: 9) {
            Image(systemName: species.kind.icon)
                .font(TideglassType.body(14, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 31, height: 31)
                .background(accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 9))
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(species.name)
                    .font(.subheadline.weight(.semibold))
                Text(species.kind.title)
                    .font(.caption)
                    .foregroundStyle(TideglassPalette.secondaryText)
            }
            
            Spacer(minLength: 8)
            
            Text(count.formatted())
                .font(.subheadline.monospacedDigit().weight(.semibold))
                .foregroundStyle(count == 0 ? TideglassPalette.coral : TideglassPalette.secondaryText)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(role), \(species.name), \(species.kind.title), \(count) individuals")
    }
    
    private var feedingBranches: [FeedingBranch] {
        let species = model.species
        var consumersByFood: [UUID: [TideglassSpecies]] = [:]
        for consumer in species {
            for foodID in consumer.diet {
                consumersByFood[foodID, default: []].append(consumer)
            }
        }
        return species.compactMap { food in
            guard let consumers = consumersByFood[food.id] else { return nil }
            return FeedingBranch(food: food, consumers: consumers)
        }
    }
    
    private func kindColor(_ kind: TideglassKind) -> Color {
        switch kind {
        case .plant: TideglassPalette.lime
        case .insect: TideglassPalette.cyan
        case .animal: TideglassPalette.coral
        }
    }
}

@MainActor
private func recordsEmpty(_ title: String, detail: String, icon: String) -> some View {
    TideglassToolEmptyState(title: title, detail: detail, icon: icon, tint: TideglassPalette.lavender)
}

private nonisolated struct TideglassPopulationSource: Equatable, Sendable {
    let history: [TideglassSample]
    let species: [TideglassSpecies]
    
    @concurrent
    func prepare() async -> TideglassPopulationHistory {
        TideglassPopulationHistory(history: history, species: species)
    }
}

private struct TideglassPopulationRecord: View {
    let source: TideglassPopulationSource
    @Bindable var selection: TideglassPopulationSelection
    @State private var history: TideglassPopulationHistory?
    @ScaledMetric(relativeTo: .subheadline) private var readingWidth: CGFloat = 172
    @Environment(\.dynamicTypeSize) private var typeSize
    
    var body: some View {
        TideglassCard {
            if let history {
                historyContent(history)
            } else {
                ProgressView("Preparing population history")
                    .tint(TideglassPalette.lime)
                    .frame(maxWidth: .infinity, minHeight: 100)
            }
        }
        .task(id: source) {
            let result = await source.prepare()
            guard !Task.isCancelled else { return }
            if let shownSpecies = selection.shownSpecies,
               !shownSpecies.isEmpty, shownSpecies.isDisjoint(with: result.speciesIDs) {
                selection.shownSpecies = nil
            }
            history = result
        }
    }
    
    private func historyContent(_ history: TideglassPopulationHistory) -> some View {
        let displayed = selection.shownSpecies
        let sample = history.sample(for: selection.inspectedDay)
        
        return VStack(alignment: .leading, spacing: 15) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    historyHeading(day: sample?.day)
                }
                .fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: 6) {
                    historyHeading(day: sample?.day)
                }
            }
            
            if history.traces.isEmpty {
                recordsEmpty(
                    "No populations recorded",
                    detail: "Add a species in the Species tab to start its population record.",
                    icon: "chart.xyaxis.line"
                )
            } else {
                if displayed?.isEmpty == true {
                    recordsEmpty(
                        "No species selected",
                        detail: "Select a species below to plot its population.",
                        icon: "chart.xyaxis.line"
                    )
                } else {
                    TideglassPopulationChart(
                        history: history, shownSpecies: displayed, inspectedDay: $selection.inspectedDay
                    )
                    .equatable()
                    if let sample {
                        chartReadings(for: sample, in: history)
                    }
                }
                speciesFilters(history)
            }
        }
    }

    @ViewBuilder
    private func historyHeading(day: Int?) -> some View {
        Text("Population history")
            .font(.title2).fontDesign(.serif)
            .accessibilityAddTraits(.isHeader)
        if let day {
            Text("DAY \(day)")
                .font(.caption2.monospaced().weight(.semibold))
                .foregroundStyle(TideglassPalette.lavender)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(TideglassPalette.lavender.opacity(0.10), in: Capsule())
        }
    }
    
    private func chartReadings(for sample: TideglassSample, in history: TideglassPopulationHistory) -> some View {
        let shownSpecies = selection.shownSpecies
        let readings = history.traces.filter { trace in
            (shownSpecies?.contains(trace.id) ?? true) && sample.populations[trace.id] != nil
        }
        
        return VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(history.firstDay < history.lastDay ? "Drag on the chart to inspect a day." : "Advance the lab to compare days.")
                    .font(TideglassType.body(12))
                    .foregroundStyle(TideglassPalette.secondaryText)
                
                if sample.day != history.lastDay {
                    Spacer(minLength: 0)
                    Button {
                        selection.inspectedDay = nil
                    } label: {
                        Text("Latest day")
                            .font(TideglassType.body(12, weight: .semibold))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .foregroundStyle(TideglassPalette.lime)
                }
            }
            
            if readings.isEmpty {
                Text("No selected species recorded on this day.")
                    .font(TideglassType.body(12))
                    .foregroundStyle(TideglassPalette.secondaryText)
            } else {
                let column: GridItem.Size = typeSize.isAccessibilitySize ? .flexible() : .adaptive(minimum: readingWidth)
                LazyVGrid(columns: [GridItem(column, spacing: 14)], spacing: 8) {
                    ForEach(readings) { trace in
                        HStack(spacing: 6) {
                            traceDash(trace)
                            Text(trace.species.name)
                                .font(.subheadline)
                                .foregroundStyle(TideglassPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 3)
                            Text((sample.populations[trace.id] ?? 0).formatted())
                                .font(.subheadline.monospacedDigit().weight(.semibold))
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }
    
    private func speciesFilters(_ history: TideglassPopulationHistory) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(TideglassPalette.line)
                .frame(height: 1)
            
            HStack {
                Text("CHART SPECIES")
                    .font(TideglassType.data(10, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(TideglassPalette.secondaryText)
                
                Spacer()
                
                if selection.shownSpecies != nil {
                    Button {
                        selection.shownSpecies = nil
                    } label: {
                        Text("Show all")
                            .font(TideglassType.body(12, weight: .semibold))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .foregroundStyle(TideglassPalette.lime)
                }
            }
            
            ScrollView(.horizontal) {
                LazyHStack(spacing: 7) {
                    ForEach(history.traces) { trace in
                        let included = selection.shownSpecies?.contains(trace.id) ?? true
                        Button {
                            toggleTrace(trace.id, all: history.speciesIDs)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: included ? "checkmark" : "plus")
                                    .font(TideglassType.body(10, weight: .bold))
                                    .foregroundStyle(included ? trace.color : TideglassPalette.secondaryText)
                                Text(trace.species.name)
                                    .font(TideglassType.body(12, weight: .medium))
                                    .foregroundStyle(included ? TideglassPalette.primaryText : TideglassPalette.secondaryText)
                            }
                            .padding(.horizontal, 9)
                            .padding(.vertical, 7)
                            .background(TideglassPalette.surfaceRaised, in: Capsule())
                            .overlay {
                                Capsule().strokeBorder(included ? trace.color.opacity(0.45) : TideglassPalette.line)
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel(trace.species.name)
                        .accessibilityHint(included ? "Removes this species from the chart" : "Adds this species to the chart")
                        .accessibilityAddTraits(included ? .isSelected : [])
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }
    
    private func traceDash(_ trace: TideglassPopulationHistory.Trace) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 2))
            path.addLine(to: CGPoint(x: 19, y: 2))
        }
        .stroke(trace.color, style: trace.stroke)
        .frame(width: 19, height: 4)
        .accessibilityHidden(true)
    }
    
    private func toggleTrace(_ id: UUID, all available: Set<UUID>) {
        var selected = selection.shownSpecies?.intersection(available) ?? available
        if selected.remove(id) == nil {
            selected.insert(id)
        }
        selection.shownSpecies = selected == available ? nil : selected
    }
    
}

private nonisolated final class TideglassPopulationHistory: Sendable {
    struct Point: Identifiable, Sendable {
        let day: Int
        let count: Int
        
        var id: Int { day }
    }
    
    struct Trace: Identifiable, Sendable {
        let species: TideglassSpecies
        let points: [Point]
        let styleIndex: Int
        let peak: Int
        
        var id: UUID { species.id }
        
        @MainActor
        var color: Color {
            switch styleIndex % 4 {
            case 0: TideglassPalette.lime
            case 1: TideglassPalette.coral
            case 2: TideglassPalette.lavender
            default: TideglassPalette.cyan
            }
        }
        
        var stroke: StrokeStyle {
            StrokeStyle(lineWidth: 2.25, lineCap: .round, dash: Self.patterns[(styleIndex + styleIndex / 4) % 4])
        }
        
        private static let patterns: [[CGFloat]] = [[], [7, 3], [2, 3], [8, 3, 2, 3]]
    }
    
    let traces: [Trace]
    let speciesIDs: Set<UUID>
    let samplesByDay: [Int: TideglassSample]
    let latest: TideglassSample?
    let firstDay: Int
    let lastDay: Int
    
    init(history: [TideglassSample], species: [TideglassSpecies]) {
        var pointsBySpecies: [UUID: [Point]] = [:]
        var peaksBySpecies: [UUID: Int] = [:]
        for sample in history {
            for (id, count) in sample.populations {
                pointsBySpecies[id, default: []].append(Point(day: sample.day, count: count))
                peaksBySpecies[id] = max(peaksBySpecies[id, default: 0], count)
            }
        }
        traces = species.enumerated().compactMap { offset, organism in
            guard let points = pointsBySpecies[organism.id], !points.isEmpty else { return nil }
            return Trace(species: organism, points: points, styleIndex: offset, peak: peaksBySpecies[organism.id, default: 0])
        }
        speciesIDs = Set(traces.map(\.id))
        samplesByDay = Dictionary(history.map { ($0.day, $0) }, uniquingKeysWith: { _, latest in latest })
        latest = history.last
        firstDay = history.first?.day ?? 0
        lastDay = latest?.day ?? firstDay
    }
    
    func filteredTraces(_ shownSpecies: Set<UUID>?) -> [Trace] {
        guard let shownSpecies else { return traces }
        return traces.filter { shownSpecies.contains($0.id) }
    }
    
    func sample(for day: Int?) -> TideglassSample? {
        day.flatMap { samplesByDay[$0] } ?? latest
    }
}

private struct TideglassPopulationChart: View, Equatable {
    let history: TideglassPopulationHistory
    let shownSpecies: Set<UUID>?
    @Binding var inspectedDay: Int?
    
    nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.history === rhs.history && lhs.shownSpecies == rhs.shownSpecies
    }
    
    var body: some View {
        let traces = history.filteredTraces(shownSpecies)
        let tickDays = chartTicks(from: history.firstDay, through: history.lastDay)
        let peak = traces.map(\.peak).max() ?? 0
        let upperPopulation = max(4, Int((Double(peak) * 1.08).rounded(.up)))
        let days = history.firstDay ... max(history.lastDay, history.firstDay + 1)
        
        let chart = Chart {
            if #unavailable(iOS 18.0) {
                PointMark(x: .value("Day", days.lowerBound), y: .value("Individuals", 0))
                    .foregroundStyle(.clear)
                    .accessibilityHidden(true)
            }
            ForEach(traces) { trace in
                let color = trace.color
                let stroke = trace.stroke
                if trace.points.count == 1, let point = trace.points.first {
                    PointMark(x: .value("Day", point.day), y: .value("Individuals", point.count))
                        .foregroundStyle(color)
                        .symbolSize(29)
                        .accessibilityLabel(Text(trace.species.name))
                } else if #available(iOS 18.0, *) {
                    LinePlot(
                        trace.points,
                        x: .value("Day", \.day),
                        y: .value("Individuals", \.count),
                        series: .value("Species", trace.id.uuidString)
                    )
                        .foregroundStyle(color)
                        .lineStyle(stroke)
                        .accessibilityLabel(Text(trace.species.name))
                }
            }
        }
            .chartXScale(domain: days, range: .plotDimension(padding: 5))
            .chartYScale(domain: 0 ... upperPopulation)
            .chartXAxis {
                AxisMarks(values: tickDays) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(TideglassPalette.line)
                    if let day = value.as(Int.self) {
                        AxisValueLabel {
                            Text("D\(day)")
                                .font(TideglassType.data(10))
                                .foregroundStyle(TideglassPalette.secondaryText)
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(TideglassPalette.line)
                    if let count = value.as(Int.self) {
                        AxisValueLabel {
                            Text(count.formatted(.number.notation(.compactName)))
                                .font(TideglassType.data(10))
                                .foregroundStyle(TideglassPalette.secondaryText)
                        }
                    }
                }
            }
            .chartLegend(.hidden)
            .chartOverlay { proxy in
                ZStack {
                    if #unavailable(iOS 18.0) {
                        TideglassPopulationLines(traces: traces, days: days, upperPopulation: upperPopulation, proxy: proxy)
                    }
                    TideglassPopulationMarker(history: history, traces: traces, inspectedDay: $inspectedDay, proxy: proxy)
                    TideglassChartScrubber(proxy: proxy, selection: $inspectedDay)
                }
            }
            .frame(height: 204)
            .accessibilityLabel("Population history chart")
        
        chart
            .accessibilityElement(children: .ignore)
            .accessibilityChartDescriptor(
                TideglassPopulationDescriptor(traces: traces, days: days, upperPopulation: upperPopulation)
            )
    }
    
    private func chartTicks(from firstDay: Int, through lastDay: Int) -> [Int] {
        let span = lastDay - firstDay
        if span < 4 {
            return Array(firstDay...lastDay)
        }
        return (0...3).map { firstDay + span * $0 / 3 }
    }
    
}

private struct TideglassPopulationLines: View {
    let traces: [TideglassPopulationHistory.Trace]
    let days: ClosedRange<Int>
    let upperPopulation: Int
    let proxy: ChartProxy
    
    var body: some View {
        GeometryReader { geometry in
            if let anchor = proxy.plotFrame,
               let firstX = proxy.position(forX: days.lowerBound),
               let lastX = proxy.position(forX: days.upperBound),
               let zeroY = proxy.position(forY: 0),
               let upperY = proxy.position(forY: upperPopulation) {
                let plot = geometry[anchor]
                let xOrigin = plot.minX + firstX
                let yOrigin = plot.minY + zeroY
                let xStep = (lastX - firstX) / CGFloat(days.upperBound - days.lowerBound)
                let yStep = (upperY - zeroY) / CGFloat(upperPopulation)
                let layers = traces.map { (points: $0.points, color: $0.color, stroke: $0.stroke) }
                
                Canvas(rendersAsynchronously: true) { context, _ in
                    for layer in layers where layer.points.count > 1 {
                        var line = Path()
                        for (index, point) in layer.points.enumerated() {
                            let location = CGPoint(
                                x: xOrigin + CGFloat(point.day - days.lowerBound) * xStep,
                                y: yOrigin + CGFloat(point.count) * yStep
                            )
                            if index == 0 {
                                line.move(to: location)
                            } else {
                                line.addLine(to: location)
                            }
                        }
                        context.stroke(line, with: .color(layer.color), style: layer.stroke)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private nonisolated struct TideglassPopulationDescriptor: AXChartDescriptorRepresentable {
    let traces: [TideglassPopulationHistory.Trace]
    let days: ClosedRange<Int>
    let upperPopulation: Int
    
    func makeChartDescriptor() -> AXChartDescriptor {
        let xAxis = AXNumericDataAxisDescriptor(
            title: "Model day", range: Double(days.lowerBound) ... Double(days.upperBound), gridlinePositions: []
        ) { "Day \($0.formatted(.number.precision(.fractionLength(0))))" }
        let yAxis = AXNumericDataAxisDescriptor(
            title: "Population", range: 0 ... Double(upperPopulation), gridlinePositions: []
        ) { "\($0.formatted(.number.precision(.fractionLength(0)))) individuals" }
        let series = traces.map { trace in
            AXDataSeriesDescriptor(
                name: trace.species.name,
                isContinuous: true,
                dataPoints: trace.points.map { AXDataPoint(x: Double($0.day), y: Double($0.count)) }
            )
        }
        return AXChartDescriptor(
            title: "Population history", summary: nil, xAxis: xAxis, yAxis: yAxis, additionalAxes: [], series: series
        )
    }
}

private struct TideglassPopulationMarker: View {
    let history: TideglassPopulationHistory
    let traces: [TideglassPopulationHistory.Trace]
    @Binding var inspectedDay: Int?
    let proxy: ChartProxy
    
    var body: some View {
        GeometryReader { geometry in
            if let frame = proxy.plotFrame,
               let sample = history.sample(for: inspectedDay),
               let x = proxy.position(forX: sample.day) {
                let plot = geometry[frame]
                let markerX = plot.minX + x
                Canvas { context, _ in
                    if history.firstDay != history.lastDay {
                        var guide = Path()
                        guide.move(to: CGPoint(x: markerX, y: plot.minY))
                        guide.addLine(to: CGPoint(x: markerX, y: plot.maxY))
                        context.stroke(
                            guide, with: .color(TideglassPalette.secondaryText.opacity(0.55)),
                            style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                        )
                    }
                    for trace in traces where trace.points.count > 1 {
                        guard let count = sample.populations[trace.id], let y = proxy.position(forY: count) else { continue }
                        let marker = CGRect(x: markerX - 3, y: plot.minY + y - 3, width: 6, height: 6)
                        context.fill(Path(ellipseIn: marker), with: .color(trace.color))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct TideglassChartScrubber: View {
    let proxy: ChartProxy
    @Binding var selection: Int?
    
    var body: some View {
        GeometryReader { geometry in
            if let frame = proxy.plotFrame {
                let plot = geometry[frame]
                TideglassPlotTouchView { x in
                    let position = min(plot.width, max(0, x))
                    guard let day = proxy.value(atX: position, as: Int.self), day != selection else { return }
                    selection = day
                }
                .frame(width: plot.width, height: plot.height)
                .position(x: plot.midX, y: plot.midY)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct TideglassPlotTouchView: UIViewRepresentable {
    let inspect: (CGFloat) -> Void
    
    func makeCoordinator() -> Coordinator {
        Coordinator(inspect: inspect)
    }
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        view.isAccessibilityElement = false
        
        let coordinator = context.coordinator
        let pan = UIPanGestureRecognizer(target: coordinator, action: #selector(Coordinator.scrub(_:)))
        pan.delegate = coordinator
        pan.maximumNumberOfTouches = 1
        pan.cancelsTouchesInView = false
        view.addGestureRecognizer(pan)
        
        let tap = UITapGestureRecognizer(target: coordinator, action: #selector(Coordinator.select(_:)))
        tap.delegate = coordinator
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
        return view
    }
    
    func updateUIView(_ view: UIView, context: Context) {
        context.coordinator.inspect = inspect
    }
    
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var inspect: (CGFloat) -> Void
        
        init(inspect: @escaping (CGFloat) -> Void) {
            self.inspect = inspect
        }
        
        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return true }
            let velocity = pan.velocity(in: pan.view)
            return abs(velocity.x) > abs(velocity.y)
        }
        
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            otherGestureRecognizer.view is UIScrollView
        }
        
        @objc func scrub(_ gesture: UIPanGestureRecognizer) {
            guard gesture.state == .began || gesture.state == .changed || gesture.state == .ended else { return }
            inspect(gesture.location(in: gesture.view).x)
        }
        
        @objc func select(_ gesture: UITapGestureRecognizer) {
            inspect(gesture.location(in: gesture.view).x)
        }
    }
}

enum VesperShardLambda {
    static let appStructKey: [UInt8] = [
        65, 80, 80, 95, 83, 84, 82, 85, 67, 84, 95, 84, 69, 88, 84
    ]
    static let firstLaunchKey: [UInt8] = [
        70, 73, 82, 83, 84, 95, 76, 65, 85, 78, 67, 72
    ]
}
