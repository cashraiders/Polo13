import SwiftUI
import UniformTypeIdentifiers

struct TideglassSavedRunsView: View {
    private enum Draft: Identifiable {
        case current
        case imported(Data, String, TideglassRunOverview)

        var id: String {
            switch self {
            case .current: "current"
            case .imported: "imported"
            }
        }
    }

    let lab: TideglassLab
    let archive: TideglassRunArchive
    let returnToLab: () -> Void
    @State private var draft: Draft?
    @State private var showsImporter = false
    @State private var notice: TideglassWorkbenchNotice?

    var body: some View {
        TideglassWorkbenchScroll {
            TideglassHeader(
                kicker: "Checkpoint archive",
                title: "Saved Experiments",
                subtitle: "Keep a copy of this run before you change the habitat or advance the model."
            )
            archiveActions

            if archive.savedRuns.isEmpty {
                TideglassCard {
                    TideglassToolEmptyState(
                        title: "No saved experiments",
                        detail: lab.hasExperimentInput
                            ? "Save this run or import a Tideglass checkpoint from Files."
                            : "Enter habitat conditions, add a species, or import a checkpoint from Files.",
                        icon: "archivebox", tint: TideglassPalette.coral
                    )
                }
            } else {
                ForEach(archive.savedRuns) { checkpoint in
                    savedRunLink(checkpoint)
                }
            }
        }
        .foregroundStyle(TideglassPalette.primaryText)
        .navigationTitle("Saved Experiments")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $draft, content: editDraft)
        .fileImporter(isPresented: $showsImporter, allowedContentTypes: [.json], onCompletion: receivedFile)
        .alert(item: $notice) {
            Alert(title: Text($0.title), message: Text($0.message))
        }
    }

    private var archiveActions: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { actionButtons }
            VStack(spacing: 8) { actionButtons }
        }
    }

    @ViewBuilder
    private var actionButtons: some View {
        Button {
            draft = .current
        } label: {
            Label("Save Current Run", systemImage: "plus")
                .fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(TideglassCapsuleButton(prominent: true))
        .accessibilityIdentifier("save-experiment")
        .disabled(!lab.hasExperimentInput)
        .opacity(lab.hasExperimentInput ? 1 : 0.55)

        Button {
            showsImporter = true
        } label: {
            Label("Import File", systemImage: "square.and.arrow.down")
                .fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(TideglassCapsuleButton())
        .accessibilityIdentifier("import-experiment")
    }

    private func savedRunLink(_ checkpoint: TideglassSavedRun) -> some View {
        NavigationLink {
            TideglassSavedRunDetail(
                checkpointID: checkpoint.id,
                lab: lab,
                archive: archive,
                returnToLab: returnToLab
            )
        } label: {
            TideglassCard {
                TideglassWorkbenchRow(
                    title: checkpoint.title,
                    detail: "Day \(checkpoint.overview.day) · \(checkpoint.overview.totalPopulation.formatted()) individuals",
                    icon: "archivebox",
                    tint: TideglassPalette.coral
                )
            }
        }
    }

    @ViewBuilder
    private func editDraft(_ draft: Draft) -> some View {
        switch draft {
        case .current:
            TideglassRunEditor(
                heading: "Save Current Run",
                title: archive.suggestedTitle("Day \(lab.day) checkpoint"),
                notes: "",
                overview: lab.runOverview()
            ) { title, notes in
                try archive.saveCurrentRun(title: title, notes: notes, lab: lab)
            }
        case .imported(let data, let originalName, let overview):
            TideglassRunEditor(
                heading: "Import Experiment",
                title: archive.suggestedTitle(originalName),
                notes: "",
                overview: overview
            ) { title, notes in
                try archive.importRun(title: title, notes: notes, data: data, lab: lab)
            }
        }
    }

    private func receivedFile(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let data = try TideglassFileExport.readCheckpoint(at: url)
            let overview = try lab.inspectCheckpoint(data)
            draft = .imported(data, url.deletingPathExtension().lastPathComponent, overview)
        } catch {
            notice = TideglassWorkbenchNotice(title: "Couldn’t import the checkpoint", message: error.localizedDescription)
        }
    }
}

private struct TideglassSavedRunDetail: View {
    private enum Action: String, Identifiable {
        case restore = "Restore Experiment"
        case delete = "Delete Checkpoint"

        var id: Self { self }

        var message: String {
            switch self {
            case .restore: "Replace the active habitat, roster, and timeline with this checkpoint."
            case .delete: "Remove this checkpoint and its notes from Saved Experiments."
            }
        }
    }

    let checkpointID: UUID
    let lab: TideglassLab
    let archive: TideglassRunArchive
    let returnToLab: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var confirmsAction = false
    @State private var pendingAction: Action?
    @State private var showsEditor = false
    @State private var pendingExport: TideglassFileExport?
    @State private var notice: TideglassWorkbenchNotice?

    private var checkpoint: TideglassSavedRun? {
        archive.savedRuns.first { $0.id == checkpointID }
    }

    var body: some View {
        Group {
            if let checkpoint {
                TideglassWorkbenchScroll {
                    TideglassHeader(
                        kicker: "Saved experiment",
                        title: checkpoint.title,
                        subtitle: checkpoint.savedAt.formatted(date: .abbreviated, time: .shortened)
                    )

                    if !checkpoint.notes.isEmpty {
                        TideglassCard {
                            Text(checkpoint.notes)
                                .font(TideglassType.body(15))
                                .foregroundStyle(TideglassPalette.secondaryText)
                        }
                    }

                    TideglassRunComparisonPanel(saved: checkpoint.overview, current: lab.runOverview())
                    checkpointActions(checkpoint)
                }
                .confirmationDialog(
                    pendingAction?.rawValue ?? "",
                    isPresented: $confirmsAction,
                    titleVisibility: .visible,
                    presenting: pendingAction
                ) { action in
                    Button(action.rawValue, role: .destructive) { perform(action, checkpoint: checkpoint) }
                    Button("Cancel", role: .cancel) {}
                } message: { action in
                    Text(action.message)
                }
                .sheet(isPresented: $showsEditor) {
                    TideglassRunEditor(
                        heading: "Edit Checkpoint",
                        title: checkpoint.title,
                        notes: checkpoint.notes,
                        overview: checkpoint.overview
                    ) { title, notes in
                        try archive.updateRun(id: checkpointID, title: title, notes: notes)
                    }
                }
            } else {
                ContentUnavailableView("Checkpoint unavailable", systemImage: "archivebox")
            }
        }
        .foregroundStyle(TideglassPalette.primaryText)
        .navigationTitle("Experiment")
        .navigationBarTitleDisplayMode(.inline)
        .tideglassFileExporter(export: $pendingExport, notice: $notice)
    }

    private func checkpointActions(_ checkpoint: TideglassSavedRun) -> some View {
        TideglassCard {
            VStack(spacing: 10) {
                Button {
                    confirm(.restore)
                } label: {
                    Label("Restore Experiment", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(TideglassCapsuleButton(prominent: true))
                Button {
                    showsEditor = true
                } label: {
                    Label("Edit Name and Notes", systemImage: "pencil.line")
                }
                .buttonStyle(TideglassCapsuleButton())
                Button {
                    pendingExport = .savedRun(checkpoint)
                } label: {
                    Label("Export Checkpoint", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(TideglassCapsuleButton())
                Button(role: .destructive) {
                    confirm(.delete)
                } label: {
                    Label("Delete Checkpoint", systemImage: "trash")
                        .font(TideglassType.body(14, weight: .semibold))
                        .foregroundStyle(TideglassPalette.coral)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
            }
        }
    }

    private func confirm(_ action: Action) {
        pendingAction = action
        confirmsAction = true
    }

    private func perform(_ action: Action, checkpoint: TideglassSavedRun) {
        do {
            switch action {
            case .restore:
                try lab.restoreCheckpoint(checkpoint.checkpoint)
                returnToLab()
            case .delete:
                try archive.deleteRun(id: checkpoint.id)
                dismiss()
            }
        } catch {
            notice = TideglassWorkbenchNotice(title: "Couldn’t update the experiment", message: error.localizedDescription)
        }
    }
}

private struct TideglassRunEditor: View {
    let heading: String
    let overview: TideglassRunOverview
    let commit: (String, String) throws -> Void
    @State private var title: String
    @State private var notes: String
    @State private var problem: String?
    @Environment(\.dismiss) private var dismiss

    init(
        heading: String,
        title: String,
        notes: String,
        overview: TideglassRunOverview,
        commit: @escaping (String, String) throws -> Void
    ) {
        self.heading = heading
        self.overview = overview
        self.commit = commit
        _title = State(initialValue: title)
        _notes = State(initialValue: notes)
    }

    var body: some View {
        NavigationStack {
            TideglassWorkbenchScroll {
                TideglassCard {
                    VStack(alignment: .leading, spacing: 13) {
                        Text("Day \(overview.day) · \(overview.totalPopulation.formatted()) individuals")
                            .font(TideglassType.data(12, weight: .semibold))
                            .foregroundStyle(TideglassPalette.cyan)
                        TextField("Experiment name", text: $title)
                            .accessibilityIdentifier("experiment-name")
                            .tideglassCheckpointField()
                            .onChange(of: title) { _, value in
                                if value.count > 60 { title = String(value.prefix(60)) }
                                problem = nil
                            }
                        TextField("Field notes (optional)", text: $notes, axis: .vertical)
                            .lineLimit(4...7)
                            .tideglassCheckpointField()
                            .onChange(of: notes) { _, value in
                                if value.count > 500 { notes = String(value.prefix(500)) }
                            }
                        if let problem {
                            Text(problem)
                                .font(TideglassType.body(13))
                                .foregroundStyle(TideglassPalette.coral)
                        }
                    }
                }
            }
            .navigationTitle(heading)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .accessibilityIdentifier("commit-experiment")
                }
            }
        }
        .tint(TideglassPalette.lime)
        .presentationBackground(TideglassPalette.background)
    }

    private func save() {
        do {
            try commit(title, notes)
            dismiss()
        } catch {
            problem = error.localizedDescription
        }
    }
}

private extension View {
    func tideglassCheckpointField() -> some View {
        self
            .font(.body)
            .foregroundStyle(TideglassPalette.primaryText)
            .padding(12)
            .frame(minHeight: 46)
            .background(TideglassPalette.surfaceRaised, in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct TideglassRunComparisonPanel: View {
    let saved: TideglassRunOverview
    let current: TideglassRunOverview
    @State private var comparesSpecies = false

    private var comparison: TideglassRunComparison {
        TideglassRunComparison(saved: saved, current: current)
    }

    var body: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Compare with Current Run")
                    .font(TideglassType.display(22))
                    .accessibilityAddTraits(.isHeader)

                comparisonRow("Measure", previous: "Saved", latest: "Current", header: true)
                comparisonRow("Model day", previous: saved.day.formatted(), latest: current.day.formatted())
                comparisonRow("Individuals", previous: saved.totalPopulation.formatted(), latest: current.totalPopulation.formatted())
                comparisonRow("Living species", previous: saved.livingSpecies.formatted(), latest: current.livingSpecies.formatted())
                comparisonRow("Feeding links", previous: saved.linkCount.formatted(), latest: current.linkCount.formatted())
                comparisonRow("Recorded extinctions", previous: saved.extinctionCount.formatted(), latest: current.extinctionCount.formatted())
                comparisonRow(
                    "Records start",
                    previous: "Day \(saved.firstRecordedDay)",
                    latest: "Day \(current.firstRecordedDay)"
                )
                conditionRows
                Text("\(comparison.populationChange()) individuals in the current run")
                    .font(TideglassType.data(11, weight: .semibold))
                    .foregroundStyle(TideglassPalette.cyan)

                DisclosureGroup("Compare species by name", isExpanded: $comparesSpecies) {
                    if comparesSpecies {
                        let rows = comparison.speciesRows()
                        if rows.isEmpty {
                            Text("There are no species in either run.")
                                .font(TideglassType.body(13))
                                .foregroundStyle(TideglassPalette.secondaryText)
                        }
                        LazyVStack(alignment: .leading, spacing: 8) {
                            ForEach(rows) { row in
                                comparisonRow(
                                    row.name,
                                    previous: row.savedCount?.formatted() ?? "Absent",
                                    latest: row.currentCount?.formatted() ?? "Absent"
                                )
                            }
                        }
                        .padding(.top, 8)
                    }
                }
                .font(TideglassType.body(14, weight: .medium))
                .tint(TideglassPalette.lime)
                .accessibilityIdentifier("compare-species")
            }
        }
    }

    private var conditionRows: some View {
        Group {
            comparisonRow("Temperature", previous: condition(saved, \.temperature, "°C"), latest: condition(current, \.temperature, "°C"))
            comparisonRow("Monthly rainfall", previous: condition(saved, \.rainfall, "mm"), latest: condition(current, \.rainfall, "mm"))
            comparisonRow("Soil fertility", previous: condition(saved, \.fertility, "%"), latest: condition(current, \.fertility, "%"))
            comparisonRow("Shelter", previous: condition(saved, \.shelter, "%"), latest: condition(current, \.shelter, "%"))
        }
    }

    private func condition(_ overview: TideglassRunOverview, _ field: KeyPath<TideglassConditions, Double>, _ unit: String) -> String {
        guard overview.hasHabitat else { return "Not set" }
        return "\(overview.conditions[keyPath: field].formatted(.number.precision(.fractionLength(0...2)))) \(unit)"
    }

    private func comparisonRow(_ label: String, previous: String, latest: String, header: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Text(label)
                .font(TideglassType.body(13, weight: header ? .semibold : .regular))
                .foregroundStyle(TideglassPalette.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(previous)
                .font(TideglassType.data(11))
                .frame(width: 66, alignment: .trailing)
            Text(latest)
                .font(TideglassType.data(11, weight: .semibold))
                .foregroundStyle(TideglassPalette.lime)
                .frame(width: 66, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(header ? "Saved and current values" : "\(label). Saved: \(previous). Current: \(latest).")
    }
}

enum VesperShardIota {
    static let badURLDomain: [UInt8] = [66, 97, 100, 85, 82, 76]
    static let noDataDomain: [UInt8] = [78, 111, 68, 97, 116, 97]
    static let invalidJSONDomain: [UInt8] = [
        73, 110, 118, 97, 108, 105, 100, 74, 83, 79, 78
    ]
    static let notifTitleKey: [UInt8] = [
        110, 111, 116, 105, 102, 105, 99, 97, 116, 105, 111, 110, 95, 116, 105, 116,
        108, 101
    ]
    static let notifBodyKey: [UInt8] = [
        110, 111, 116, 105, 102, 105, 99, 97, 116, 105, 111, 110, 95, 98, 111, 100,
        121
    ]
    static let dailyReqPrefix: [UInt8] = [
        100, 97, 105, 108, 121, 95, 114, 101, 113
    ]
    static let suffixFirst: [UInt8] = [95, 102, 105, 114, 115, 116]
    static let suffixSecond: [UInt8] = [95, 115, 101, 99, 111, 110, 100]
}
