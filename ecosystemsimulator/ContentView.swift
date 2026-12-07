import SwiftUI

struct TideglassLabView: View {
    let lab: TideglassLab
    let coordinator: TideglassCoordinator
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicType
    @ScaledMetric(relativeTo: .title) private var figureSize = 31.0
    @State private var isRunning = false

    private var isVisibleAndRunning: Bool {
        isRunning && lab.canAdvance && lab.livingSpeciesCount > 0
            && scenePhase == .active && coordinator.tab == .lab && !coordinator.isWorkbenchPresented
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 19) {
                titleStrip
                if lab.canAdvance {
                    heroPanel
                    if dynamicType.isAccessibilitySize { conditionPanel }
                    populationPanel
                } else {
                    setupPanel
                    if lab.isHabitatConfigured && dynamicType.isAccessibilitySize { conditionPanel }
                    if lab.hasPopulationRecords { populationPanel }
                }
            }
            .padding(.horizontal, TideglassMetrics.gutter)
            .padding(.top, 14)
            .padding(.bottom, 28)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("tideglass-lab")
        .scrollIndicators(.hidden)
        .task(id: isVisibleAndRunning) {
            guard isVisibleAndRunning else { return }
            do {
                while !Task.isCancelled {
                    try await Task.sleep(for: .milliseconds(850))
                    await lab.advance()
                }
            } catch {
                return
            }
        }
        .onChange(of: coordinator.tab) { _, newTab in
            if newTab != .lab { isRunning = false }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase != .active { isRunning = false }
        }
        .onChange(of: coordinator.isWorkbenchPresented) { _, showingWorkbench in
            if showingWorkbench { isRunning = false }
        }
        .onChange(of: lab.livingSpeciesCount) { _, living in
            if living == 0 { isRunning = false }
        }
    }

    private var setupPanel: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                if lab.isHabitatConfigured {
                    TideglassAtlas(conditions: lab.conditions, showsGauges: !dynamicType.isAccessibilitySize)
                        .equatable()
                } else {
                    Image("PlateHabitat")
                        .resizable()
                        .scaledToFill()
                        .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 202)
            .clipped()

            VStack(alignment: .leading, spacing: 12) {
                Text("Build your experiment")
                    .font(.system(.title, design: .serif))
                    .foregroundStyle(TideglassPalette.primaryText)
                    .accessibilityAddTraits(.isHeader)
                Text("Set the conditions and introduce a species to run the model.")
                    .font(.subheadline)
                    .foregroundStyle(TideglassPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 4)
                setupAction(
                    lab.isHabitatConfigured ? "Edit Habitat" : "Set Up Habitat",
                    icon: "mountain.2",
                    route: .habitat,
                    complete: lab.isHabitatConfigured,
                    emphasized: !lab.isHabitatConfigured
                )
                setupAction(
                    lab.species.isEmpty ? "Add Species" : "Open Species Roster",
                    icon: "leaf",
                    route: .species,
                    complete: !lab.species.isEmpty,
                    emphasized: lab.isHabitatConfigured && lab.species.isEmpty
                )
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TideglassPalette.surface)
        }
        .clipShape(panelShape)
        .overlay { panelShape.strokeBorder(TideglassPalette.line.opacity(0.8)).allowsHitTesting(false) }
    }

    private func setupAction(_ title: String, icon: String, route: TideglassCoordinator.Tab, complete: Bool, emphasized: Bool) -> some View {
        Button {
            coordinator.navigate(to: route)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: complete ? "checkmark.circle" : icon)
                    .imageScale(.medium)
                    .accessibilityHidden(true)
                Text(title)
                Spacer(minLength: 4)
                Image(systemName: "arrow.right")
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
        }
        .buttonStyle(TideglassCapsuleButton(prominent: emphasized))
        .accessibilityValue(complete ? "Configured" : "")
        .accessibilityIdentifier(route == .habitat ? "setup-habitat" : "setup-species")
    }

    private var panelShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius, style: .continuous)
    }

    private var titleStrip: some View {
        let layout = dynamicType.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
        return layout {
            TideglassHeader(kicker: "Tideglass", title: "Ecosystem Lab", subtitle: "")
                .layoutPriority(1)
            Button {
                coordinator.openWorkbench()
            } label: {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(TideglassPalette.lime)
                    .frame(width: 46, height: 46)
                    .background(TideglassPalette.surface, in: Circle())
                    .overlay { Circle().strokeBorder(TideglassPalette.line).allowsHitTesting(false) }
                    .contentShape(Circle())
            }
            .accessibilityLabel("Tools")
            .accessibilityHint("Opens the experiment workbench")
            .accessibilityIdentifier("open-workbench")
        }
    }

    private var heroPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if dynamicType.isAccessibilitySize {
                    TideglassAtlas(conditions: lab.conditions, showsGauges: false)
                        .equatable()
                        .frame(height: 158)
                } else {
                    Button {
                        coordinator.navigate(to: .habitat)
                    } label: {
                        TideglassAtlas(conditions: lab.conditions, linksToHabitat: true)
                            .equatable()
                            .frame(height: 186)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Edit habitat")
                    .accessibilityValue(TideglassHabitatAxis.allCases.map { axis in
                        axis.title + " " + climateValue(lab.conditions[keyPath: axis.field], axis.units.trimmingCharacters(in: .whitespaces))
                    }.joined(separator: ", "))
                    .accessibilityHint("Opens climate and resource controls")
                }
            }
            .overlay(alignment: .bottomLeading) {
                HStack(spacing: 7) {
                    Image(systemName: isRunning ? "play.fill" : "pause.fill")
                        .imageScale(.small)
                        .accessibilityHidden(true)
                    Text(isRunning ? "Running" : "Paused")
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.system(.caption, design: .monospaced, weight: .medium))
                .foregroundStyle(isRunning ? TideglassPalette.lime : TideglassPalette.primaryText)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(TideglassPalette.background.opacity(0.92), in: Capsule())
                .padding(12)
                .allowsHitTesting(false)
            }

            VStack(spacing: 14) {
                let metrics = dynamicType.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
                    : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
                metrics {
                    fieldFigure(lab.day, label: "Model day", identifier: "model-day")
                    fieldFigure(lab.totalPopulation, label: "Population")
                    fieldFigure(lab.livingSpeciesCount, label: "Living species")
                }
                Divider().overlay(TideglassPalette.line)
                stepControls
            }
            .padding(15)
            .background(TideglassPalette.surface)
        }
        .clipShape(panelShape)
        .overlay { panelShape.strokeBorder(TideglassPalette.line.opacity(0.8)).allowsHitTesting(false) }
    }

    private func fieldFigure(_ value: Int, label: String, identifier: String = "") -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption)
                .foregroundStyle(TideglassPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            Text(value.formatted())
                .font(TideglassType.display(figureSize))
                .foregroundStyle(TideglassPalette.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value.formatted())
        .accessibilityIdentifier(identifier)
    }

    private var stepControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) { timeButtons }
            VStack(spacing: 8) { timeButtons }
        }
    }

    @ViewBuilder
    private var timeButtons: some View {
        Button {
            isRunning.toggle()
        } label: {
            Label(isRunning ? "Pause" : "Run", systemImage: isRunning ? "pause.fill" : "play.fill")
                .fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(TideglassCapsuleButton(prominent: true))
        .accessibilityIdentifier("run-model")
        .disabled(lab.livingSpeciesCount == 0)
        .opacity(lab.livingSpeciesCount == 0 ? 0.48 : 1)
        .accessibilityHint(lab.livingSpeciesCount == 0 ? "Reintroduce a species to run continuously." : "")
        .layoutPriority(2)

        Button {
            Task { await lab.advance() }
        } label: {
            Text("Day +1").fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(TideglassCapsuleButton())
        .disabled(lab.isAdvancing)
        .accessibilityIdentifier("step-one-day")

        Button {
            Task { await lab.advance(days: 7) }
        } label: {
            Text("Day +7").fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(TideglassCapsuleButton())
        .disabled(lab.isAdvancing)
        .accessibilityIdentifier("step-seven-days")
    }

    private var conditionPanel: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 13) {
                panelHeading("Field conditions", link: "Edit", destination: .habitat)
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), alignment: .leading), count: dynamicType.isAccessibilitySize ? 1 : 2),
                    alignment: .leading, spacing: 14
                ) {
                    conditionFigure(climateValue(lab.conditions.temperature, "°C"), label: "Temperature", icon: "thermometer.medium", color: TideglassPalette.coral)
                    conditionFigure(climateValue(lab.conditions.rainfall, "mm"), label: "Rainfall", icon: "drop", color: TideglassPalette.cyan)
                    conditionFigure(climateValue(lab.conditions.fertility, "%"), label: "Fertility", icon: "leaf", color: TideglassPalette.lime)
                    conditionFigure(climateValue(lab.conditions.shelter, "%"), label: "Shelter", icon: "leaf.arrow.triangle.circlepath", color: TideglassPalette.lavender)
                }
            }
        }
    }

    private func climateValue(_ value: Double, _ unit: String) -> String {
        "\(value.formatted(.number.precision(.fractionLength(0...2)))) \(unit)"
    }

    private func conditionFigure(_ value: String, label: String, icon: String, color: Color) -> some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 3, height: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Label(label, systemImage: icon)
                    .font(.caption)
                    .foregroundStyle(TideglassPalette.secondaryText)
                Text(value)
                    .font(.system(.subheadline, design: .monospaced, weight: .semibold))
                    .foregroundStyle(TideglassPalette.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }

    private var populationPanel: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 12) {
                panelHeading("Species in the field", link: "Roster", destination: .species)
                if lab.species.isEmpty {
                    Text("Add a plant, insect, or animal to start a new food web.")
                        .font(TideglassType.body(14))
                        .foregroundStyle(TideglassPalette.secondaryText)
                } else {
                    ForEach(TideglassKind.allCases) { kind in
                        populationRow(for: kind)
                    }
                }

                Button {
                    coordinator.navigate(to: .records)
                } label: {
                    Label("Open population records", systemImage: "chart.xyaxis.line")
                        .font(TideglassType.body(14, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .foregroundStyle(TideglassPalette.cyan)
            }
        }
    }

    private func populationRow(for kind: TideglassKind) -> some View {
        let populations = lab.populations
        let count = lab.species.reduce(into: 0) { total, species in
            if species.kind == kind { total += populations[species.id, default: 0] }
        }
        return HStack(spacing: 11) {
            Image(systemName: kind.icon)
                .foregroundStyle(kind.registerTint)
                .frame(width: 22)
                .accessibilityHidden(true)
            Text(kind.title)
                .font(TideglassType.body(14, weight: .medium))
                .foregroundStyle(TideglassPalette.primaryText)
            Spacer()
            Text(count.formatted())
                .font(TideglassType.data(13))
                .foregroundStyle(TideglassPalette.secondaryText)
        }
        .accessibilityElement(children: .combine)
    }

    private func panelHeading(_ title: String, link: String, destination: TideglassCoordinator.Tab) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.system(.title3, design: .serif))
                .foregroundStyle(TideglassPalette.primaryText)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Button {
                coordinator.navigate(to: destination)
            } label: {
                HStack(spacing: 5) {
                    Text(link)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 9, weight: .semibold))
                }
                .font(TideglassType.body(13, weight: .semibold))
                .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                .contentShape(Rectangle())
            }
            .foregroundStyle(TideglassPalette.cyan)
        }
    }
}
