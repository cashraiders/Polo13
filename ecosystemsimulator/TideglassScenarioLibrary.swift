import Charts
import SwiftUI

struct TideglassScenarioLibraryView: View {
    let lab: TideglassLab
    var onApply: () -> Void = {}

    @StateObject private var retainedPlanner = TideglassWorkbenchStore(TideglassScenarioPlanner())
    @State private var draft: TideglassScenarioPlan?

    private var planner: TideglassScenarioPlanner { retainedPlanner.value }

    var body: some View {
        TideglassWorkbenchScroll {
            TideglassHeader(
                kicker: "Habitat trials",
                title: "Scenario Planner",
                subtitle: "Record a change to your habitat, then compare its forecast with the active experiment."
            )

            Button {
                draft = TideglassScenarioPlan()
            } label: {
                Label("New Plan", systemImage: "plus")
            }
            .buttonStyle(TideglassCapsuleButton(prominent: true))
            .accessibilityIdentifier("scenario-new-plan")

            if planner.plans.isEmpty {
                emptyPlans
            } else {
                ForEach(planner.plans) { plan in
                    planLink(plan)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $draft) { plan in
            TideglassScenarioPlanEditor(plan: plan, planner: planner, lab: lab)
        }
    }

    private var emptyPlans: some View {
        TideglassCard {
            TideglassToolEmptyState(
                title: "No saved plans",
                detail: "Give your first plan a name and choose one habitat setting to change.",
                icon: "mountain.2", tint: TideglassPalette.cyan
            )
        }
    }

    private func planLink(_ plan: TideglassScenarioPlan) -> some View {
        NavigationLink {
            TideglassScenarioPlanDetail(planID: plan.id, planner: planner, lab: lab, onApply: onApply)
        } label: {
            TideglassCard {
                TideglassWorkbenchRow(
                    title: plan.name,
                    detail: plan.summary,
                    icon: plan.axis.icon
                )
            }
        }
        .accessibilityIdentifier("scenario-saved-plan")
    }
}

private struct TideglassScenarioPlanEditor: View {
    private enum InputField: Hashable { case name, notes, target }

    let planner: TideglassScenarioPlanner
    let lab: TideglassLab
    let afterSave: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var plan: TideglassScenarioPlan
    @State private var targetInput: String
    @State private var feedback: String?
    @FocusState private var focusedField: InputField?

    init(
        plan: TideglassScenarioPlan,
        planner: TideglassScenarioPlanner,
        lab: TideglassLab,
        afterSave: @escaping () -> Void = {}
    ) {
        self.planner = planner
        self.lab = lab
        self.afterSave = afterSave
        _plan = State(initialValue: plan)
        _targetInput = State(initialValue: plan.target.map(Self.editableNumber) ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Plan") {
                    TextField("Plan name", text: $plan.name)
                        .focused($focusedField, equals: .name)
                        .accessibilityIdentifier("scenario-plan-name")
                        .onChange(of: plan.name) { _, value in
                            if value.count > 64 { plan.name = String(value.prefix(64)) }
                        }
                    TextField("Notes", text: $plan.notes, axis: .vertical)
                        .focused($focusedField, equals: .notes)
                        .lineLimit(2...5)
                        .onChange(of: plan.notes) { _, value in
                            if value.count > 1_000 { plan.notes = String(value.prefix(1_000)) }
                        }
                }
                .listRowBackground(TideglassPalette.surface)

                Section("Habitat change") {
                    Picker("Setting", selection: $plan.axis) {
                        ForEach(TideglassScenarioAxis.allCases) { axis in
                            Label(axis.title, systemImage: axis.icon).tag(axis)
                        }
                    }
                    .onChange(of: plan.axis) { _, axis in
                        plan.increment = axis.increments[0]
                        targetInput = ""
                    }

                    Picker("Adjustment", selection: $plan.adjustment) {
                        ForEach(TideglassScenarioAdjustment.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }

                    switch plan.adjustment {
                    case .relative:
                        relativeInput
                    case .exact:
                        exactInput
                    }
                }
                .listRowBackground(TideglassPalette.surface)

                Section("Comparison") {
                    Picker("Forecast horizon", selection: $plan.days) {
                        ForEach(TideglassScenarioOperations.horizons, id: \.self) { days in
                            Text("\(days) days").tag(days)
                        }
                    }
                    Text("Forecasts start from the current day and populations when you run them.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .listRowBackground(TideglassPalette.surface)

                if let feedback {
                    Section {
                        Text(feedback)
                            .foregroundStyle(TideglassPalette.coral)
                            .accessibilityIdentifier("scenario-plan-error")
                    }
                    .listRowBackground(TideglassPalette.surface)
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .onSubmit { focusedField = nil }
            .background { TideglassBackdrop() }
            .navigationTitle(planner.plan(withID: plan.id) == nil ? "New Plan" : "Edit Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .accessibilityIdentifier("scenario-save-plan")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                        .accessibilityIdentifier("scenario-close-keyboard")
                }
            }
        }
    }

    private var relativeInput: some View {
        Group {
            Picker("Direction", selection: $plan.direction) {
                ForEach(TideglassScenarioDirection.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            Picker("Change size", selection: $plan.increment) {
                ForEach(plan.axis.increments, id: \.self) { increment in
                    Text(plan.axis.incrementLabel(increment)).tag(increment)
                }
            }
        }
    }

    private var exactInput: some View {
        Group {
            TextField("Target value", text: $targetInput)
                .focused($focusedField, equals: .target)
                .keyboardType(.numbersAndPunctuation)
                .accessibilityIdentifier("scenario-plan-target")
            Text("Allowed values are \(plan.axis.valueLabel(plan.axis.range.lowerBound)) through \(plan.axis.valueLabel(plan.axis.range.upperBound)).")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if lab.isHabitatConfigured {
                Button("Copy Current Setting") {
                    targetInput = Self.editableNumber(lab.conditions[keyPath: plan.axis.climateField])
                }
            }
        }
    }

    private func save() {
        if plan.adjustment == .exact {
            plan.target = tideglassTypedNumber(targetInput)
        }
        do {
            try planner.save(plan)
            afterSave()
            dismiss()
        } catch {
            feedback = error.localizedDescription
        }
    }

    private nonisolated static func editableNumber(_ value: Double) -> String {
        value.formatted(.number.precision(.significantDigits(1...17)).grouping(.never))
    }
}

private struct TideglassScenarioPlanDetail: View {
    private struct ForecastRequest: Identifiable {
        let id = UUID()
        let variation: TideglassScenarioVariation
    }

    private struct ForecastResult {
        let series: TideglassForecastSeries
        let sourceDescription: String?
        let baseline: TideglassForecastSample?
        let trial: TideglassForecastSample?

        init(_ forecast: TideglassForecast) {
            series = TideglassForecastSeries(forecast)
            sourceDescription = forecast.sourceDescription
            baseline = forecast.baseline.last
            trial = forecast.trial.last
        }
    }

    let planID: UUID
    let planner: TideglassScenarioPlanner
    let lab: TideglassLab
    let onApply: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var editPlan: TideglassScenarioPlan?
    @State private var request: ForecastRequest?
    @State private var forecast: ForecastResult?
    @State private var feedback: String?
    @State private var showsDeletion = false
    @State private var showsApply = false

    var body: some View {
        TideglassWorkbenchScroll {
            if let plan = planner.plan(withID: planID) {
                TideglassHeader(kicker: "Saved scenario", title: plan.name, subtitle: plan.summary)

                if !plan.notes.isEmpty {
                    TideglassCard {
                        Text(plan.notes)
                            .font(TideglassType.body(15))
                            .foregroundStyle(TideglassPalette.secondaryText)
                    }
                }

                habitatComparison(plan)

                if let feedback {
                    TideglassCard {
                        Text(feedback)
                            .font(TideglassType.body(14))
                            .foregroundStyle(TideglassPalette.coral)
                            .accessibilityIdentifier("scenario-forecast-error")
                    }
                }

                if request != nil {
                    progressCard
                } else {
                    Button("Compare Forecasts") { beginForecast(plan) }
                        .buttonStyle(TideglassCapsuleButton(prominent: true))
                        .accessibilityIdentifier("scenario-compare-forecasts")
                }

                if let forecast {
                    forecastCard(forecast)
                }

                Button("Apply to Active Habitat") { showsApply = true }
                    .buttonStyle(TideglassCapsuleButton())
                    .accessibilityIdentifier("scenario-apply-change")

                Button("Delete Plan", role: .destructive) { showsDeletion = true }
                    .frame(minHeight: 44)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                if let plan = planner.plan(withID: planID) {
                    Button("Edit") { editPlan = plan }
                        .accessibilityIdentifier("scenario-edit-plan")
                }
            }
        }
        .sheet(item: $editPlan) { plan in
            TideglassScenarioPlanEditor(plan: plan, planner: planner, lab: lab, afterSave: invalidateForecast)
        }
        .alert("Delete this plan?", isPresented: $showsDeletion) {
            Button("Delete", role: .destructive, action: removePlan)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the saved plan. Your experiment and population history stay available.")
        }
        .alert("Apply the plan to your habitat?", isPresented: $showsApply) {
            Button("Apply Change", action: applyPlan)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The selected setting changes from the current day forward. Population history stays available.")
        }
        .task(id: request?.id) {
            guard let request else { return }
            await runForecast(request)
        }
        .onChange(of: lab.day) { _, _ in invalidateForecast() }
        .onChange(of: lab.conditions) { _, _ in invalidateForecast() }
        .onChange(of: lab.species) { _, _ in invalidateForecast() }
        .onChange(of: lab.populations) { _, _ in invalidateForecast() }
    }

    private var progressCard: some View {
        TideglassCard {
            HStack(spacing: 12) {
                ProgressView()
                    .tint(TideglassPalette.cyan)
                Text("Running two forecasts")
                    .font(TideglassType.body(15))
                Spacer()
                Button("Cancel", role: .cancel, action: invalidateForecast)
            }
        }
    }

    private func habitatComparison(_ plan: TideglassScenarioPlan) -> some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(plan.axis.title)
                    .font(TideglassType.body(18, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)

                if lab.isHabitatConfigured {
                    let field = plan.axis.climateField
                    comparisonRow("Active habitat", plan.axis.valueLabel(lab.conditions[keyPath: field]))
                    if let variation = try? plan.resolve(from: lab.conditions) {
                        comparisonRow("Planned change", plan.axis.valueLabel(variation.conditions[keyPath: field]))
                    }
                } else {
                    Text("Save your habitat settings to see the baseline and planned values.")
                        .font(TideglassType.body(14))
                        .foregroundStyle(TideglassPalette.secondaryText)
                }
            }
        }
    }

    private func comparisonRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(TideglassType.body(14))
                .foregroundStyle(TideglassPalette.secondaryText)
            Spacer()
            Text(value)
                .font(TideglassType.data(14, weight: .semibold))
                .foregroundStyle(TideglassPalette.primaryText)
        }
        .accessibilityElement(children: .combine)
    }

    private func forecastCard(_ result: ForecastResult) -> some View {
        TideglassCard {
            LazyVStack(alignment: .leading, spacing: 16) {
                Text("Forecast comparison")
                    .font(TideglassType.body(19, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("scenario-forecast-result")

                if let source = result.sourceDescription {
                    Text(source).font(.footnote).foregroundStyle(TideglassPalette.secondaryText)
                }
                TideglassForecastChart(
                    series: result.series,
                    baselineLabel: "Active habitat",
                    trialLabel: "Planned change",
                    seriesLabel: "Habitat",
                    populationLabel: "Population",
                    baselineDash: [5, 4],
                    trialDash: []
                )
                .equatable()
                .frame(height: 210)
                .accessibilityLabel("Forecast population by day for the active habitat and the planned change")

                if let before = result.baseline, let after = result.trial {
                    comparisonRow("Final population", "\(before.totalPopulation) → \(after.totalPopulation)")
                    comparisonRow("Living species", "\(before.livingSpecies) → \(after.livingSpecies)")
                    Divider()
                    Text("Final population by species")
                        .font(TideglassType.body(15, weight: .semibold))
                    ForEach(lab.species) { organism in
                        comparisonRow(
                            organism.name,
                            "\(before.populations[organism.id, default: 0]) → \(after.populations[organism.id, default: 0])"
                        )
                    }
                }
            }
        }
    }

    private func beginForecast(_ plan: TideglassScenarioPlan) {
        invalidateForecast()
        do {
            guard lab.isHabitatConfigured else { throw TideglassScenarioError.setupRequired }
            guard !lab.species.isEmpty else { throw TideglassScenarioError.rosterRequired }
            request = ForecastRequest(variation: try plan.resolve(from: lab.conditions))
        } catch {
            feedback = error.localizedDescription
        }
    }

    private func runForecast(_ pending: ForecastRequest) async {
        do {
            let result = try await lab.forecast(days: pending.variation.days, conditions: pending.variation.conditions)
            guard !Task.isCancelled, request?.id == pending.id else { return }
            forecast = ForecastResult(result)
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled, request?.id == pending.id else { return }
            feedback = error.localizedDescription
        }
        if request?.id == pending.id { request = nil }
    }

    private func invalidateForecast() {
        request = nil
        forecast = nil
        feedback = nil
    }

    private func applyPlan() {
        guard let plan = planner.plan(withID: planID) else { return }
        do {
            guard lab.isHabitatConfigured else { throw TideglassScenarioError.setupRequired }
            let variation = try plan.resolve(from: lab.conditions)
            lab.setConditions(variation.conditions)
            onApply()
        } catch {
            feedback = error.localizedDescription
        }
    }

    private func removePlan() {
        do {
            try planner.remove(planID)
            dismiss()
        } catch {
            feedback = error.localizedDescription
        }
    }
}

struct TideglassForecastSeries: Equatable {
    struct Point: Identifiable, Equatable {
        let day: Int
        let population: Int

        var id: Int { day }
    }

    let baseline: [Point]
    let trial: [Point]

    init(_ forecast: TideglassForecast, speciesID: UUID? = nil) {
        let point: (TideglassForecastSample) -> Point = { sample in
            let population: Int
            if let speciesID {
                population = sample.populations[speciesID, default: 0]
            } else {
                population = sample.totalPopulation
            }
            return Point(day: sample.day, population: population)
        }
        baseline = forecast.baseline.map(point)
        trial = forecast.trial.map(point)
    }
}

struct TideglassForecastChart: View, Equatable {
    let series: TideglassForecastSeries
    let baselineLabel: String
    let trialLabel: String
    let seriesLabel: String
    let populationLabel: String
    let baselineDash: [CGFloat]
    let trialDash: [CGFloat]

    var body: some View {
        Chart {
            line(series.baseline, name: baselineLabel, dash: baselineDash)
            line(series.trial, name: trialLabel, dash: trialDash)
        }
        .chartForegroundStyleScale([baselineLabel: TideglassPalette.cyan, trialLabel: TideglassPalette.coral])
        .chartLegend(.visible)
    }

    private func line(_ points: [TideglassForecastSeries.Point], name: String, dash: [CGFloat]) -> some ChartContent {
        ForEach(points) { point in
            LineMark(
                x: .value("Day", point.day),
                y: .value(populationLabel, point.population),
                series: .value(seriesLabel, name)
            )
            .foregroundStyle(by: .value(seriesLabel, name))
            .lineStyle(StrokeStyle(lineWidth: 2, dash: dash))
        }
    }
}
