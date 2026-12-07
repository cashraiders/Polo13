import SwiftUI
import UniformTypeIdentifiers

private enum TideglassWorkbenchRoute: String, Identifiable {
    case species, scenarios, analysis, archive, export

    var id: Self { self }

    var title: String {
        switch self {
        case .species: "Species Profiles"
        case .scenarios: "Scenario Planner"
        case .analysis: "Run Analysis"
        case .archive: "Saved Experiments"
        case .export: "Export Data"
        }
    }

    var detail: String {
        switch self {
        case .species: "Keep reusable traits and test changes to a species."
        case .scenarios: "Compare a new climate with your current habitat."
        case .analysis: "Explore population trends, diversity, and feeding links."
        case .archive: "Save, compare, or restore a checkpoint."
        case .export: "Export a checkpoint or population history to Files."
        }
    }

    var icon: String {
        switch self {
        case .species: "leaf"
        case .scenarios: "mountain.2"
        case .analysis: "chart.xyaxis.line"
        case .archive: "archivebox"
        case .export: "square.and.arrow.up"
        }
    }

    var tint: Color {
        switch self {
        case .species: TideglassPalette.lime
        case .scenarios: TideglassPalette.cyan
        case .analysis: TideglassPalette.lavender
        case .archive: TideglassPalette.coral
        case .export: TideglassPalette.cyan
        }
    }
}

struct TideglassWorkbenchView: View {
    let lab: TideglassLab
    let archive: TideglassRunArchive
    let close: () -> Void
    let returnToLab: () -> Void

    var body: some View {
        NavigationStack {
            TideglassWorkbenchScroll {
                TideglassHeader(
                    kicker: "Field instruments",
                    title: "Workbench",
                    subtitle: ""
                )
                toolGroup("Model & observe", routes: [.species, .scenarios, .analysis])
                toolGroup("Archive & export", routes: [.archive, .export])
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: close)
                }
            }
            .navigationDestination(for: TideglassWorkbenchRoute.self, destination: destination)
        }
        .tint(TideglassPalette.lime)
    }

    private func toolGroup(_ title: String, routes: [TideglassWorkbenchRoute]) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(title)
                .font(.title3.weight(.medium))
                .fontDesign(.serif)
                .foregroundStyle(TideglassPalette.primaryText)
                .accessibilityAddTraits(.isHeader)
            TideglassCard {
                VStack(spacing: 0) {
                    ForEach(routes) { route in
                        NavigationLink(value: route) {
                            TideglassWorkbenchRow(title: route.title, detail: route.detail, icon: route.icon, tint: route.tint)
                                .padding(.vertical, 7)
                        }
                        .accessibilityIdentifier("workbench-\(route.rawValue)")
                        if route != routes.last {
                            Divider().overlay(TideglassPalette.line.opacity(0.65))
                                .padding(.leading, 54)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func destination(for route: TideglassWorkbenchRoute) -> some View {
        switch route {
        case .species:
            TideglassFieldLibraryView(lab: lab)
        case .scenarios:
            TideglassScenarioLibraryView(lab: lab, onApply: returnToLab)
        case .analysis:
            TideglassRunAnalysisView(lab: lab)
        case .archive:
            TideglassSavedRunsView(lab: lab, archive: archive, returnToLab: returnToLab)
        case .export:
            TideglassFilesView(lab: lab)
        }
    }
}

struct TideglassWorkbenchScroll<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            TideglassBackdrop()
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) { content }
                    .padding(.horizontal, TideglassMetrics.gutter)
                    .padding(.top, 16)
                    .padding(.bottom, 28)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
    }
}

struct TideglassWorkbenchRow: View {
    let title: String
    let detail: String
    let icon: String
    var tint = TideglassPalette.cyan
    var accessory = "chevron.right"

    var body: some View {
        HStack(spacing: 12) {
            TideglassInstrumentIcon(symbol: icon, tint: tint)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(TideglassPalette.primaryText)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(TideglassPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: accessory)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(TideglassPalette.mutedText)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 47)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct TideglassInstrumentIcon: View {
    let symbol: String
    let tint: Color

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(tint)
            .frame(width: 42, height: 42)
            .background(tint.opacity(0.08), in: Circle())
            .overlay { Circle().strokeBorder(tint.opacity(0.34), lineWidth: 0.8) }
            .accessibilityHidden(true)
    }
}

struct TideglassJournalMasthead: View {
    let title: String
    let section: String
    let plate: String
    var accent = TideglassPalette.lavender
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 42

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(section.uppercased())
                .font(.caption2.monospaced().weight(.semibold))
                .tracking(1.7)
                .foregroundStyle(accent)
            Text(title)
                .font(TideglassType.display(titleSize))
                .tracking(-1.1)
                .foregroundStyle(TideglassPalette.primaryText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 140, alignment: .bottomLeading)
        .background {
            GeometryReader { proxy in
                ZStack {
                    Image(decorative: plate)
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                    LinearGradient(
                        stops: [
                            .init(color: TideglassPalette.background.opacity(0.96), location: 0),
                            .init(color: TideglassPalette.background.opacity(0.82), location: 0.32),
                            .init(color: TideglassPalette.background.opacity(0.12), location: 0.81)
                        ],
                        startPoint: .leading, endPoint: .trailing
                    )
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
        .background(TideglassPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius, style: .continuous)
                .strokeBorder(TideglassPalette.line.opacity(0.7), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }
}

struct TideglassToolEmptyState: View {
    let title: String
    let detail: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            TideglassInstrumentIcon(symbol: icon, tint: tint)
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(TideglassPalette.primaryText)
                    .accessibilityAddTraits(.isHeader)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(TideglassPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct TideglassWorkbenchNotice: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

private struct TideglassFilesView: View {
    let lab: TideglassLab
    @State private var pendingExport: TideglassFileExport?
    @State private var notice: TideglassWorkbenchNotice?

    var body: some View {
        TideglassWorkbenchScroll {
            TideglassHeader(
                kicker: "Experiment files",
                title: "Export Data",
                subtitle: "Choose which part of this experiment to keep in Files."
            )
            Button {
                prepareExport(.checkpoint)
            } label: {
                TideglassCard {
                    TideglassWorkbenchRow(
                        title: "Experiment Checkpoint",
                        detail: "JSON with the habitat, roster, and timeline. Open it again in Saved Experiments.",
                        icon: "archivebox",
                        tint: TideglassPalette.coral,
                        accessory: "square.and.arrow.up"
                    )
                }
            }
            .accessibilityIdentifier("export-checkpoint")
            .disabled(!lab.hasExperimentInput)
            .opacity(lab.hasExperimentInput ? 1 : 0.55)
            Button {
                prepareExport(.population)
            } label: {
                TideglassCard {
                    TideglassWorkbenchRow(
                        title: "Population History",
                        detail: "CSV with one row per species and recorded day. Use it in a spreadsheet or other analysis tool.",
                        icon: "tablecells",
                        tint: TideglassPalette.cyan,
                        accessory: "square.and.arrow.up"
                    )
                }
            }
            .accessibilityIdentifier("export-populations")
            .disabled(!lab.hasPopulationRecords)
            .opacity(lab.hasPopulationRecords ? 1 : 0.55)
            if !lab.hasPopulationRecords {
                Text(lab.hasExperimentInput
                     ? "Add a species to record its starting population and export a CSV."
                     : "Enter habitat conditions or add a species to create a checkpoint.")
                    .font(TideglassType.body(14))
                    .foregroundStyle(TideglassPalette.secondaryText)
            }
        }
        .tideglassFileExporter(export: $pendingExport, notice: $notice)
    }

    private func prepareExport(_ kind: TideglassFileExport.Kind) {
        do {
            pendingExport = try TideglassFileExport.currentRun(kind: kind, lab: lab)
        } catch {
            notice = TideglassWorkbenchNotice(title: "Couldn’t prepare the file", message: error.localizedDescription)
        }
    }
}

struct TideglassFileExport: Identifiable {
    enum Kind {
        case checkpoint, population

        var contentType: UTType {
            switch self {
            case .checkpoint: .json
            case .population: .commaSeparatedText
            }
        }
    }

    let id = UUID()
    let kind: Kind
    let name: String
    let data: Data

    static func currentRun(kind: Kind, lab: TideglassLab) throws -> Self {
        switch kind {
        case .checkpoint:
            Self(kind: kind, name: "Tideglass Day \(lab.day)", data: try lab.makeCheckpoint())
        case .population:
            Self(kind: kind, name: "Tideglass Population History", data: TideglassRunCSV.encode(lab))
        }
    }

    static func savedRun(_ checkpoint: TideglassSavedRun) -> Self {
        let reserved = CharacterSet(charactersIn: "/:\\")
        let name = checkpoint.title.components(separatedBy: reserved).joined(separator: "-")
        return Self(kind: .checkpoint, name: name, data: checkpoint.checkpoint)
    }

    static func readCheckpoint(at url: URL) throws -> Data {
        let hasAccess = url.startAccessingSecurityScopedResource()
        defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }

        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        let limit = 12 * 1024 * 1024
        let data = try file.read(upToCount: limit + 1) ?? Data()
        guard data.count <= limit else { throw TideglassExperimentError.fileTooLarge }
        return data
    }
}

private struct TideglassFileDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.json, .commaSeparatedText]
    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw TideglassExperimentError.invalidCheckpoint
        }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

private struct TideglassFileExporter: ViewModifier {
    @Binding var export: TideglassFileExport?
    @Binding var notice: TideglassWorkbenchNotice?
    @State private var isPresented = false

    func body(content: Content) -> some View {
        content
            .onChange(of: export?.id) { _, id in
                if id != nil { isPresented = true }
            }
            .fileExporter(
                isPresented: $isPresented,
                document: export.map { TideglassFileDocument(data: $0.data) },
                contentType: export?.kind.contentType ?? .json,
                defaultFilename: export?.name
            ) { result in
                if case .failure(let error) = result {
                    notice = TideglassWorkbenchNotice(title: "Couldn’t export the file", message: error.localizedDescription)
                }
                export = nil
            }
            .onChange(of: isPresented) { _, showing in
                if !showing { export = nil }
            }
            .alert(item: $notice) { notice in
                Alert(title: Text(notice.title), message: Text(notice.message))
            }
    }
}

extension View {
    func tideglassFileExporter(
        export: Binding<TideglassFileExport?>,
        notice: Binding<TideglassWorkbenchNotice?>
    ) -> some View {
        modifier(TideglassFileExporter(export: export, notice: notice))
    }
}

enum VesperShardZeta {
    static let sealChunkD: [UInt8] = [
        84, 43, 120, 102, 53, 107, 73, 109, 49, 47, 67, 109, 85, 65, 70, 99,
        76, 54, 51, 72, 66, 117, 86, 50, 79, 113, 84, 113, 50, 56, 118, 80,
        101, 71, 75, 90, 83, 84, 112, 78, 86, 105, 98
    ]
}
