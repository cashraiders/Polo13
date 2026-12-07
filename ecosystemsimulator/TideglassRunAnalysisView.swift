import Charts
import SwiftUI

struct TideglassRunAnalysisView: View {
    let lab: TideglassLab
    @State private var window = TideglassAnalysisWindow.month
    @State private var category: TideglassAnalysisCategory?
    @State private var query = ""

    private var visibleReports: [TideglassAnalysisReport] {
        let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return TideglassAnalysisCatalogue.reports[window, default: []].filter { report in
            let definition = report.definition
            let categoryMatches = category == nil || category == definition.category
            let queryMatches = search.isEmpty || definition.title.localizedCaseInsensitiveContains(search)
                || definition.explanation.localizedCaseInsensitiveContains(search)
            return categoryMatches && queryMatches
        }
    }

    var body: some View {
        let dataset = TideglassAnalysisDataset(lab: lab)
        let recordedDays = dataset.recordedDays
        let reports = visibleReports

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                TideglassHeader(
                    kicker: "Data bench",
                    title: "Run Analysis",
                    subtitle: "Explore population change, diversity, and food availability across your recorded days."
                )

                if recordedDays == 0 {
                    emptyAnalysis
                } else {
                    if recordedDays == 1 {
                        Label(
                            lab.isHabitatConfigured
                                ? "One model day recorded. Advance the Lab to compare changes."
                                : "Starting counts are available. Set the Habitat conditions to advance the Lab.",
                            systemImage: "clock"
                        )
                            .font(.footnote)
                            .foregroundStyle(TideglassPalette.secondaryText)
                    }
                    filters

                    if reports.isEmpty {
                        TideglassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("No matching reports", systemImage: "magnifyingglass")
                                    .font(.headline)
                                Text("Try another search or choose a different category.")
                                    .font(.subheadline)
                                    .foregroundStyle(TideglassPalette.secondaryText)
                                Button("Clear filters") {
                                    category = nil
                                    query = ""
                                }
                                .buttonStyle(TideglassCapsuleButton())
                            }
                        }
                    } else {
                        ForEach(reports) { report in
                            NavigationLink(value: report.id) {
                                reportRow(report)
                            }
                            .accessibilityIdentifier("analysis-report-\(report.metric.rawValue)")
                        }
                    }
                }
            }
            .padding(.horizontal, TideglassMetrics.gutter)
            .padding(.top, 12)
            .padding(.bottom, 28)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .background { TideglassBackdrop() }
        .scrollDismissesKeyboard(.interactively)
        .navigationDestination(for: TideglassAnalysisReport.ID.self) { id in
            TideglassAnalysisReportView(
                report: TideglassAnalysisReport(metric: id.metric, window: id.window),
                dataset: dataset
            )
        }
        .accessibilityIdentifier("tideglass-run-analysis")
    }

    private var emptyAnalysis: some View {
        TideglassCard {
            TideglassToolEmptyState(
                title: "No observations yet",
                detail: lab.isHabitatConfigured
                    ? "Add a species to your roster to record the first population counts."
                    : "Set your conditions in Habitat and add a species to record the first population counts.",
                icon: "chart.xyaxis.line", tint: TideglassPalette.lavender
            )
        }
        .accessibilityIdentifier("analysis-no-observations")
    }

    private var filters: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(TideglassPalette.cyan)
                        .accessibilityHidden(true)
                    TextField("Find a report", text: $query)
                        .font(.body)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("analysis-report-search")

                    if !query.isEmpty {
                        Button {
                            query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .frame(width: 44, height: 44)
                                .foregroundStyle(TideglassPalette.secondaryText)
                        }
                        .accessibilityLabel("Clear search")
                    }
                }
                .frame(minHeight: 44)
                .padding(.horizontal, 12)
                .background(TideglassPalette.surfaceRaised, in: RoundedRectangle(cornerRadius: 12))

                VStack(spacing: 0) {
                    HStack {
                        Text("Model window")
                            .font(.subheadline)
                        Spacer(minLength: 5)
                        Picker("Model window", selection: $window) {
                            ForEach(TideglassAnalysisWindow.allCases) { choice in
                                Text(choice.title).tag(choice)
                            }
                        }
                        .pickerStyle(.menu)
                        .accessibilityIdentifier("analysis-window")
                    }
                    .frame(minHeight: 44)

                    HStack {
                        Text("Category")
                            .font(.subheadline)
                        Spacer(minLength: 5)
                        Picker("Category", selection: $category) {
                            Text("All reports").tag(TideglassAnalysisCategory?.none)
                            ForEach(TideglassAnalysisCategory.allCases) { choice in
                                Text(choice.rawValue).tag(Optional(choice))
                            }
                        }
                        .pickerStyle(.menu)
                        .accessibilityIdentifier("analysis-category")
                    }
                    .frame(minHeight: 44)
                }
                .tint(TideglassPalette.lime)
            }
        }
    }

    private func reportRow(_ report: TideglassAnalysisReport) -> some View {
        let definition = report.definition

        let tint: Color = switch definition.category {
        case .population: TideglassPalette.cyan
        case .turnover: TideglassPalette.coral
        case .diversity: TideglassPalette.lime
        case .foodWeb: TideglassPalette.lavender
        }
        return TideglassWorkbenchRow(
            title: definition.title, detail: definition.category.rawValue,
            icon: definition.category.icon, tint: tint
        )
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
        .background(TideglassPalette.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(TideglassPalette.line.opacity(0.65))
                .allowsHitTesting(false)
        }
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}

private struct TideglassAnalysisReportView: View {
    let report: TideglassAnalysisReport
    let dataset: TideglassAnalysisDataset
    @State private var series: TideglassAnalysisSeries?
    @State private var showsDailyValues = false

    private var unit: TideglassAnalysisUnit { report.definition.unit }

    var body: some View {
        ZStack {
            TideglassBackdrop()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 15) {
                    TideglassHeader(
                        kicker: report.definition.category.rawValue,
                        title: report.definition.title,
                        subtitle: report.definition.explanation
                    )

                    if let series {
                        TideglassAnalysisSeriesPanel(report: report, series: series)
                            .id(ObjectIdentifier(series))
                        if !series.points.isEmpty {
                            dailyPanel(series.points)
                        }
                    } else {
                        ProgressView("Measuring the run")
                            .tint(TideglassPalette.lime)
                            .frame(maxWidth: .infinity, minHeight: 120)
                    }
                }
                .padding(.horizontal, TideglassMetrics.gutter)
                .padding(.top, 10)
                .padding(.bottom, 28)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(TideglassPalette.background, for: .navigationBar)
        .task(id: dataset) {
            showsDailyValues = false
            series = nil
            let result = await dataset.measure(for: report)
            if !Task.isCancelled { series = result }
        }
    }

    private func dailyPanel(_ points: [TideglassAnalysisPoint]) -> some View {
        TideglassCard {
            DisclosureGroup("Daily values", isExpanded: $showsDailyValues) {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(points.reversed()) { point in
                        HStack {
                            Text("Day \(point.day)")
                            Spacer(minLength: 12)
                            Text(point.value.map(unit.format) ?? "Unavailable")
                                .foregroundStyle(point.value == nil ? TideglassPalette.mutedText : TideglassPalette.lime)
                        }
                        .font(TideglassType.data(12))
                        .padding(.vertical, 9)
                        .accessibilityElement(children: .combine)

                        if point.id != points.first?.id { Divider() }
                    }
                }
                .padding(.top, 10)
            }
            .font(.subheadline.weight(.semibold))
            .tint(TideglassPalette.cyan)
            .accessibilityIdentifier("analysis-daily-values")
        }
    }
}

private struct TideglassAnalysisSeriesPanel: View {
    let report: TideglassAnalysisReport
    let series: TideglassAnalysisSeries
    @State private var selectedDay: Int?

    private var unit: TideglassAnalysisUnit { report.definition.unit }

    var body: some View {
        let firstPoint = series.points.first
        let lastPoint = series.points.last
        let readings = series.readings
        let selectedPoint = selectedDay.flatMap { series.pointsByDay[$0] }
        let highlightedDay = selectedPoint?.day ?? readings.last?.day
        let highlightedValue = selectedPoint == nil ? readings.last?.value : selectedPoint?.value

        return TideglassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text(report.window.title)
                        .font(.title2).fontDesign(.serif)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 6)
                    if let firstPoint, let lastPoint {
                        Text("D\(firstPoint.day)–D\(lastPoint.day)")
                            .font(TideglassType.data(11, weight: .semibold))
                            .foregroundStyle(TideglassPalette.lime)
                    }
                }

                if !readings.isEmpty {
                    TideglassAnalysisHistoryChart(report: report, series: series, selectedDay: $selectedDay)
                        .equatable()

                    if let highlightedDay {
                        HStack {
                            if selectedPoint == nil, highlightedDay != lastPoint?.day {
                                Text("Latest value · day \(highlightedDay)")
                            } else {
                                Text("Day \(highlightedDay)")
                            }
                            Spacer()
                            Text(highlightedValue.map(unit.format) ?? "Unavailable")
                                .foregroundStyle(TideglassPalette.lime)
                        }
                        .font(TideglassType.data(13, weight: .semibold))
                        .accessibilityElement(children: .combine)
                    }

                    if let first = readings.first, let last = readings.last, first.day < last.day {
                        comparison(firstValue: first.value, lastValue: last.value, start: first.day, end: last.day)
                    }
                    if readings.count < series.points.count {
                        Text("Available for \(readings.count) of \(series.points.count) recorded days.")
                            .font(.footnote)
                            .foregroundStyle(TideglassPalette.secondaryText)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("No values in this window")
                            .font(.subheadline.weight(.semibold))
                        Text(report.metric.availabilityHint)
                            .font(.subheadline)
                            .foregroundStyle(TideglassPalette.secondaryText)
                    }
                    .accessibilityIdentifier("analysis-no-values")
                }

                if report.definition.category == .foodWeb {
                    Text("Food availability and demand use the roster and diets recorded for each day.")
                        .font(.footnote)
                        .foregroundStyle(TideglassPalette.secondaryText)
                } else if report.metric.usesRosterSnapshot {
                    Text("Organism types come from the roster recorded for each day.")
                        .font(.footnote)
                        .foregroundStyle(TideglassPalette.secondaryText)
                }
            }
        }
    }

    private func comparison(firstValue: Double, lastValue: Double, start: Int, end: Int) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Rectangle()
                .fill(TideglassPalette.line)
                .frame(height: 1)
                .accessibilityHidden(true)

            HStack {
                Text("Change · day \(start) to \(end)")
                    .font(.footnote)
                    .foregroundStyle(TideglassPalette.secondaryText)
                Spacer(minLength: 6)
                Text(unit.formatChange(lastValue - firstValue))
                    .font(TideglassType.data(13, weight: .semibold))
            }
            .accessibilityElement(children: .combine)
        }
    }

}

private struct TideglassAnalysisHistoryChart: View, Equatable {
    let report: TideglassAnalysisReport
    let series: TideglassAnalysisSeries
    @Binding var selectedDay: Int?

    private var unit: TideglassAnalysisUnit { report.definition.unit }

    nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.series === rhs.series && lhs.report.id == rhs.report.id
    }

    var body: some View {
        let firstDay = series.points.first?.day ?? 0
        let lastDay = max(firstDay + 1, series.points.last?.day ?? firstDay)
        Chart {
            if #available(iOS 18.0, *) {
                LinePlot(
                    series.readings,
                    x: .value("Model day", \.day),
                    y: .value(unit.label, \.value),
                    series: .value("Reading segment", \.segment)
                )
                .foregroundStyle(TideglassPalette.cyan)
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
            } else {
                ForEach(series.readings) { reading in
                    LineMark(
                        x: .value("Model day", reading.day),
                        y: .value(unit.label, reading.value),
                        series: .value("Reading segment", reading.segment)
                    )
                    .foregroundStyle(TideglassPalette.cyan)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
                    .accessibilityLabel(Text("Day \(reading.day)"))
                    .accessibilityValue(Text(unit.format(reading.value)))
                }
            }
            ForEach(series.isolatedReadings) { reading in
                PointMark(x: .value("Model day", reading.day), y: .value(unit.label, reading.value))
                    .foregroundStyle(TideglassPalette.cyan)
                    .symbolSize(26)
                    .accessibilityHidden(true)
            }
        }
        .chartXScale(domain: firstDay ... lastDay, range: .plotDimension(padding: 5))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { tick in
                AxisGridLine().foregroundStyle(TideglassPalette.line)
                if let day = tick.as(Int.self) {
                    AxisValueLabel {
                        Text("D\(day)")
                            .font(TideglassType.data(10))
                            .foregroundStyle(TideglassPalette.secondaryText)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { tick in
                AxisGridLine().foregroundStyle(TideglassPalette.line)
                if let value = tick.as(Double.self) {
                    AxisValueLabel {
                        Text(unit.format(value))
                            .font(TideglassType.data(10))
                            .foregroundStyle(TideglassPalette.secondaryText)
                    }
                }
            }
        }
        .chartLegend(.hidden)
        .chartOverlay { proxy in
            ZStack {
                TideglassAnalysisMarker(series: series, selectedDay: $selectedDay, proxy: proxy)
                TideglassChartScrubber(proxy: proxy, selection: $selectedDay)
            }
        }
        .frame(height: 192)
        .accessibilityLabel(Text(report.definition.title))
    }

}

private struct TideglassAnalysisMarker: View {
    let series: TideglassAnalysisSeries
    @Binding var selectedDay: Int?
    let proxy: ChartProxy

    var body: some View {
        let point = selectedDay.flatMap { series.pointsByDay[$0] }
        let day = point?.day ?? series.readings.last?.day
        let value = point == nil ? series.readings.last?.value : point?.value

        GeometryReader { geometry in
            if let frame = proxy.plotFrame, let day, let x = proxy.position(forX: day) {
                let plot = geometry[frame]
                let markerX = plot.minX + x
                Canvas { context, _ in
                    var guide = Path()
                    guide.move(to: CGPoint(x: markerX, y: plot.minY))
                    guide.addLine(to: CGPoint(x: markerX, y: plot.maxY))
                    context.stroke(guide, with: .color(TideglassPalette.line), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))

                    if let value, let y = proxy.position(forY: value) {
                        let marker = CGRect(x: markerX - 3, y: plot.minY + y - 3, width: 6, height: 6)
                        context.fill(Path(ellipseIn: marker), with: .color(TideglassPalette.cyan))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
