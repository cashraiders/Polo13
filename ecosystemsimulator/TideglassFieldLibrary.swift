import Combine
import SwiftUI

@MainActor
final class TideglassWorkbenchStore<Store>: ObservableObject {
    let value: Store

    init(_ value: Store) {
        self.value = value
    }
}

struct TideglassFieldLibraryView: View {
    private struct Editor: Identifiable {
        enum Destination {
            case profile(TideglassProfileDraft)
            case introduction(TideglassUserSpeciesProfile)
        }

        let id = UUID()
        let destination: Destination
    }

    let lab: TideglassLab
    @StateObject private var retainedStore = TideglassWorkbenchStore(TideglassSpeciesProfileStore())
    @State private var editor: Editor?
    @State private var pendingDeletion: TideglassUserSpeciesProfile?
    @State private var message: String?
    @State private var error: String?

    private var store: TideglassSpeciesProfileStore { retainedStore.value }

    var body: some View {
        TideglassSpeciesToolsScroll {
            TideglassHeader(
                kicker: "Your field notes",
                title: "Species Profiles",
                subtitle: "Save the traits and feeding links you set up. Use a profile to introduce a population into an experiment."
            )
            createControls
            NavigationLink {
                TideglassSpeciesSensitivityView(lab: lab)
            } label: {
                TideglassCard {
                    TideglassWorkbenchRow(
                        title: "Species Sensitivity",
                        detail: "Compare a change to one trait against your current settings.",
                        icon: "slider.horizontal.3",
                        tint: TideglassPalette.lavender
                    )
                }
            }
            .accessibilityIdentifier("species-sensitivity")
            if let message {
                Label(message, systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(TideglassPalette.lime)
                    .accessibilityIdentifier("species-profile-confirmation")
            }
            if store.profiles.isEmpty {
                TideglassCard {
                    TideglassToolEmptyState(
                        title: "No saved profiles",
                        detail: "Enter the traits you observed or capture a species already in your roster.",
                        icon: "leaf", tint: TideglassPalette.lime
                    )
                }
            } else {
                ForEach(store.profiles) { profile in
                    profileCard(profile)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editor) { route in
            switch route.destination {
            case .profile(let draft):
                TideglassUserProfileEditor(lab: lab, draft: draft, onSave: saveProfile)
            case .introduction(let profile):
                TideglassProfileIntroduction(lab: lab, profile: profile) { name in
                    message = "\(name) added to the roster."
                }
            }
        }
        .confirmationDialog(
            "Delete species profile?",
            isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
            ),
            presenting: pendingDeletion
        ) { profile in
            Button("Delete Profile", role: .destructive) { deleteProfile(profile) }
            Button("Cancel", role: .cancel) {}
        } message: { profile in
            Text("Remove your saved profile for \(profile.name).")
        }
        .alert(
            "Could not delete profile",
            isPresented: Binding(
                get: { error != nil },
                set: { if !$0 { error = nil } }
            ),
            presenting: error
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error)
        }
    }

    private var createControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("Create Profile") { openProfile(TideglassProfileDraft()) }
                .buttonStyle(TideglassCapsuleButton(prominent: true))
                .accessibilityIdentifier("create-species-profile")
            if !lab.species.isEmpty {
                Menu {
                    ForEach(lab.species) { species in
                        Button(species.name) { captureProfile(species) }
                    }
                } label: {
                    Label("Capture from Roster", systemImage: "square.on.square")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(TideglassPalette.cyan)
                        .frame(minHeight: 44)
                }
                .accessibilityIdentifier("capture-species-profile")
            }
        }
    }

    private func profileCard(_ profile: TideglassUserSpeciesProfile) -> some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: profile.kind.icon)
                        .foregroundStyle(TideglassPalette.lime)
                        .frame(width: 36, height: 36)
                        .background(TideglassPalette.lime.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(profile.name)
                            .font(.headline)
                            .foregroundStyle(TideglassPalette.primaryText)
                        Text("\(profile.kind.title) · \(profile.startingPopulation.formatted()) individuals")
                            .font(.caption)
                            .foregroundStyle(TideglassPalette.secondaryText)
                    }
                    Spacer(minLength: 6)
                    Menu {
                        Button("Edit Profile", systemImage: "pencil") {
                            openProfile(TideglassProfileDraft(profile: profile))
                        }
                        Button("Duplicate Profile", systemImage: "square.on.square") {
                            openProfile(TideglassProfileDraft(profile: profile, id: UUID(), name: ""))
                        }
                        Button("Delete Profile", systemImage: "trash", role: .destructive) {
                            pendingDeletion = profile
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                            .foregroundStyle(TideglassPalette.cyan)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Actions for \(profile.name)")
                }
                Button {
                    editor = Editor(destination: .introduction(profile))
                } label: {
                    Label("Introduce into Roster", systemImage: "plus.circle")
                }
                .buttonStyle(TideglassCapsuleButton())
                .accessibilityLabel("Introduce \(profile.name)")
            }
        }
    }

    private func openProfile(_ draft: TideglassProfileDraft) {
        editor = Editor(destination: .profile(draft))
    }

    private func captureProfile(_ species: TideglassSpecies) {
        openProfile(TideglassProfileDraft(profile: TideglassUserSpeciesProfile(capturing: species, from: lab.species)))
    }

    private func saveProfile(_ profile: TideglassUserSpeciesProfile) throws {
        try store.save(profile)
        message = "\(profile.name) saved to your profiles."
    }

    private func deleteProfile(_ profile: TideglassUserSpeciesProfile) {
        do {
            try store.remove(profile.id)
            message = "\(profile.name) deleted from your profiles."
        } catch {
            self.error = error.localizedDescription
        }
    }
}

private struct TideglassSpeciesToolsScroll<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            TideglassBackdrop()
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) { content }
                    .padding(.horizontal, TideglassMetrics.gutter)
                    .padding(.vertical, 16)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }
}

private struct TideglassUserProfileEditor: View {
    private enum InputField: Hashable { case name, population, lifespan, growth, demand }

    let lab: TideglassLab
    let onSave: (TideglassUserSpeciesProfile) throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: TideglassProfileDraft
    @State private var error: String?
    @FocusState private var focusedField: InputField?

    init(lab: TideglassLab, draft: TideglassProfileDraft, onSave: @escaping (TideglassUserSpeciesProfile) throws -> Void) {
        self.lab = lab
        self.onSave = onSave
        _draft = State(initialValue: draft)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Species") {
                    TextField("Species name", text: $draft.name)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .focused($focusedField, equals: .name)
                        .accessibilityIdentifier("species-profile-name")
                    Picker("Organism type", selection: $draft.kind) {
                        Text("Choose a type").tag(Optional<TideglassKind>.none)
                        ForEach(TideglassKind.allCases) { kind in
                            Text(kind.title).tag(Optional(kind))
                        }
                    }
                    .accessibilityIdentifier("species-profile-kind")
                }
                .listRowBackground(TideglassPalette.surface)
                Section {
                    profileNumberField("Starting population", text: $draft.startingPopulation, keyboard: .numberPad, field: .population)
                    profileNumberField("Lifespan in days", text: $draft.lifespanDays, keyboard: .numberPad, field: .lifespan)
                    profileNumberField("Growth potential per day (%)", text: $draft.reproductionPercent, keyboard: .decimalPad, field: .growth)
                    profileNumberField(
                        draft.kind == .plant ? "Nutrient demand" : "Daily food demand",
                        text: $draft.foodDemand,
                        keyboard: .decimalPad,
                        field: .demand
                    )
                } header: {
                    Text("Traits")
                } footer: {
                    Text("Population 1–1,000. Lifespan 5–730 days. Daily growth potential 0–40%. Demand 0.05–4 units.")
                }
                .listRowBackground(TideglassPalette.surface)
                if draft.kind == .animal || draft.kind == .insect {
                    let roster = lab.species
                    let foodRoster = TideglassProfileFoodRoster(roster)
                    Section("Food connections") {
                        if roster.isEmpty && draft.foods.isEmpty {
                            Text("Add populations to your roster to select food here.")
                                .foregroundStyle(.secondary)
                        }
                        ForEach(roster) { species in
                            Toggle(species.name, isOn: foodBinding(for: species, in: foodRoster))
                        }
                        let unresolved = draft.foods.filter { reference in
                            foodRoster.resolve(reference) == nil
                        }
                        ForEach(unresolved) { reference in
                            Toggle(
                                "\(reference.name) (saved)",
                                isOn: Binding(
                                    get: { draft.foods.contains(reference) },
                                    set: { if !$0 { draft.foods.removeAll { $0 == reference } } }
                                )
                            )
                        }
                    }
                    .listRowBackground(TideglassPalette.surface)
                }
            }
            .scrollContentBackground(.hidden)
            .background { TideglassBackdrop() }
            .scrollDismissesKeyboard(.interactively)
            .onSubmit { focusedField = nil }
            .navigationTitle("Species Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .accessibilityIdentifier("save-species-profile")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                        .accessibilityIdentifier("close-species-profile-keyboard")
                }
            }
            .alert(
                "Could not save profile",
                isPresented: Binding(
                    get: { error != nil },
                    set: { if !$0 { error = nil } }
                ),
                presenting: error
            ) { _ in
                Button("OK", role: .cancel) {}
            } message: { error in
                Text(error)
            }
        }
    }

    private func profileNumberField(
        _ title: String,
        text: Binding<String>,
        keyboard: UIKeyboardType,
        field: InputField
    ) -> some View {
        TextField(title, text: text)
            .keyboardType(keyboard)
            .focused($focusedField, equals: field)
    }

    private func foodBinding(for species: TideglassSpecies, in foodRoster: TideglassProfileFoodRoster) -> Binding<Bool> {
        Binding(
            get: { draft.foods.contains { foodRoster.resolve($0) == species.id } },
            set: { isSelected in
                draft.foods.removeAll { foodRoster.resolve($0) == species.id }
                if isSelected {
                    draft.foods.append(TideglassProfileFood(id: species.id, name: species.name))
                }
            }
        )
    }

    private func save() {
        do {
            try onSave(draft.validated())
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

private struct TideglassProfileIntroduction: View {
    let lab: TideglassLab
    let profile: TideglassUserSpeciesProfile
    let onIntroduction: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var foodIDs: Set<UUID>
    @State private var error: String?
    @FocusState private var editingName: Bool

    init(lab: TideglassLab, profile: TideglassUserSpeciesProfile, onIntroduction: @escaping (String) -> Void) {
        self.lab = lab
        self.profile = profile
        self.onIntroduction = onIntroduction
        _name = State(initialValue: profile.name)
        let foodRoster = TideglassProfileFoodRoster(lab.species)
        _foodIDs = State(initialValue: Set(profile.foods.compactMap { foodRoster.resolve($0) }))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Population") {
                    TextField("Name in roster", text: $name)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .focused($editingName)
                    LabeledContent("Organism type", value: profile.kind.title)
                    LabeledContent("Starting population", value: profile.startingPopulation.formatted())
                }
                .listRowBackground(TideglassPalette.surface)
                if profile.kind != .plant {
                    let roster = lab.species
                    let foodRoster = TideglassProfileFoodRoster(roster)
                    let unmappedFoods = profile.foods.filter { foodRoster.resolve($0) == nil }.map(\.name)
                    Section("Choose foods from the roster") {
                        if roster.isEmpty {
                            Text("Add another species to make it available as food.")
                                .foregroundStyle(.secondary)
                        }
                        ForEach(roster) { species in
                            Toggle(species.name, isOn: introductionFoodBinding(for: species.id))
                        }
                        if !unmappedFoods.isEmpty {
                            Text("Saved foods outside this roster: " + unmappedFoods.formatted(.list(type: .and)))
                                .foregroundStyle(.secondary)
                        }
                        if foodIDs.isEmpty {
                            Text("Without a food source, this population may decline.")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .listRowBackground(TideglassPalette.surface)
                }
            }
            .scrollContentBackground(.hidden)
            .background { TideglassBackdrop() }
            .scrollDismissesKeyboard(.interactively)
            .onSubmit { editingName = false }
            .navigationTitle("Introduce Species")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Introduce", action: addToRoster)
                        .accessibilityIdentifier("introduce-profile-species")
                }
            }
            .alert(
                "Could not introduce species",
                isPresented: Binding(
                    get: { error != nil },
                    set: { if !$0 { error = nil } }
                ),
                presenting: error
            ) { _ in
                Button("OK", role: .cancel) {}
            } message: { error in
                Text(error)
            }
        }
    }

    private func introductionFoodBinding(for id: UUID) -> Binding<Bool> {
        Binding(
            get: { foodIDs.contains(id) },
            set: { selected in
                if selected {
                    foodIDs.insert(id)
                } else {
                    foodIDs.remove(id)
                }
            }
        )
    }

    private func addToRoster() {
        let rosterName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rosterName.isEmpty else {
            error = "Enter a name for this population."
            return
        }
        guard rosterName.count <= 40 else {
            error = "Use a population name with up to 40 characters."
            return
        }
        let diet = lab.species.filter { foodIDs.contains($0.id) }.map(\.id)
        guard lab.saveSpecies(profile.makeSpecies(named: rosterName, diet: diet)) else {
            error = "A population with this name is already in your roster. Choose a different name."
            return
        }
        onIntroduction(rosterName)
        dismiss()
    }
}

private struct TideglassSpeciesSensitivityView: View {
    private struct Selection: Equatable {
        var speciesID: UUID?
        var trait: TideglassSensitivityTrait?
        var change: Int?
        var days: Int?
    }

    private struct Outcome {
        let speciesName: String
        let sourceDescription: String?
        let series: TideglassForecastSeries
        let baseline: (totalPopulation: Int, livingSpecies: Int)?
        let trial: (totalPopulation: Int, livingSpecies: Int)?

        init(species: TideglassSpecies, forecast: TideglassForecast) {
            speciesName = species.name
            sourceDescription = forecast.sourceDescription
            series = TideglassForecastSeries(forecast, speciesID: species.id)
            baseline = forecast.baseline.last.map { ($0.totalPopulation, $0.livingSpecies) }
            trial = forecast.trial.last.map { ($0.totalPopulation, $0.livingSpecies) }
        }
    }

    let lab: TideglassLab
    @State private var selection = Selection()
    @State private var outcome: Outcome?
    @State private var work: Task<Void, Never>?
    @State private var error: String?

    private var chosenSpecies: TideglassSpecies? {
        lab.species.first { $0.id == selection.speciesID }
    }

    private var method: TideglassSensitivityMethod? {
        guard let trait = selection.trait, let change = selection.change, let days = selection.days else {
            return nil
        }
        return TideglassSensitivityCatalogue.method(
            for: TideglassSensitivityChoice(trait: trait, change: change, days: days)
        )
    }

    var body: some View {
        TideglassSpeciesToolsScroll {
            TideglassHeader(
                kicker: "One-variable trial",
                title: "Species Sensitivity",
                subtitle: "Choose a trait and see how that single change affects an independent copy of your ecosystem."
            )
            if lab.species.isEmpty {
                TideglassCard {
                    Text("Add a population to your roster to compare its traits.")
                        .font(.subheadline)
                        .foregroundStyle(TideglassPalette.secondaryText)
                }
            } else {
                choices
                if let chosenSpecies, let method {
                    let input = method.prepare(
                        species: chosenSpecies,
                        currentPopulation: lab.populations[chosenSpecies.id, default: 0]
                    )
                    preview(input, method: method)
                }
                if !lab.isHabitatConfigured {
                    Text("Set your habitat conditions first in Habitat.")
                        .font(.subheadline)
                        .foregroundStyle(TideglassPalette.coral)
                }
                Button(work == nil ? "Run Comparison" : "Comparing…", action: compare)
                    .buttonStyle(TideglassCapsuleButton(prominent: true))
                    .disabled(work != nil)
                    .accessibilityIdentifier("run-species-sensitivity")
                if let error {
                    Text(error)
                        .font(.subheadline)
                        .foregroundStyle(TideglassPalette.coral)
                }
                if let outcome {
                    resultCard(outcome)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selection) { _, _ in
            stop()
            outcome = nil
            error = nil
        }
        .onDisappear(perform: stop)
    }

    private var choices: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 8) {
                Picker("Population", selection: $selection.speciesID) {
                    Text("Choose species").tag(Optional<UUID>.none)
                    ForEach(lab.species) { species in
                        Text(species.name).tag(Optional(species.id))
                    }
                }
                .accessibilityIdentifier("sensitivity-species")
                Picker("Trait", selection: $selection.trait) {
                    Text("Choose trait").tag(Optional<TideglassSensitivityTrait>.none)
                    ForEach(TideglassSensitivityTrait.allCases) { trait in
                        Text(trait.rawValue).tag(Optional(trait))
                    }
                }
                .accessibilityIdentifier("sensitivity-trait")
                Picker("Relative change", selection: $selection.change) {
                    Text("Choose percentage").tag(Optional<Int>.none)
                    ForEach(TideglassSensitivityCatalogue.changes, id: \.self) { change in
                        Text((Double(change) / 100).formatted(.percent.sign(strategy: .always())))
                            .tag(Optional(change))
                    }
                }
                .accessibilityIdentifier("sensitivity-change")
                Picker("Horizon", selection: $selection.days) {
                    Text("Choose days").tag(Optional<Int>.none)
                    ForEach(TideglassSensitivityCatalogue.horizons, id: \.self) { day in
                        Text(day == 1 ? "1 day" : "\(day) days").tag(Optional(day))
                    }
                }
                .accessibilityIdentifier("sensitivity-horizon")
            }
            .pickerStyle(.menu)
            .foregroundStyle(TideglassPalette.primaryText)
        }
    }

    private func preview(_ input: TideglassSensitivityInput, method: TideglassSensitivityMethod) -> some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 9) {
                Text(method.trait.rawValue)
                    .font(.headline)
                    .foregroundStyle(TideglassPalette.primaryText)
                LabeledContent("Current", value: method.trait.reading(input.original))
                LabeledContent("Trial", value: method.trait.reading(input.adjusted))
                if !input.hasChange {
                    Text("This percentage produces the same value after rounding or applying trait limits. Choose another change or trait.")
                        .font(.footnote)
                        .foregroundStyle(TideglassPalette.coral)
                }
            }
            .font(.subheadline)
            .foregroundStyle(TideglassPalette.secondaryText)
        }
    }

    private func compare() {
        guard lab.isHabitatConfigured else {
            error = "Enter and save your habitat conditions in Habitat before starting a comparison."
            return
        }
        guard let chosenSpecies, let method else {
            error = "Choose a population, trait, relative change, and time horizon."
            return
        }
        let input = method.prepare(species: chosenSpecies, currentPopulation: lab.populations[chosenSpecies.id, default: 0])
        guard input.hasChange else {
            error = "Choose a percentage that changes this value."
            return
        }
        outcome = nil
        error = nil
        work = Task {
            do {
                let forecast = try await lab.forecast(
                    days: method.days,
                    speciesOverride: input.species,
                    populationOverride: input.population
                )
                guard !Task.isCancelled else { return }
                outcome = Outcome(species: chosenSpecies, forecast: forecast)
            } catch {
                guard !Task.isCancelled else { return }
                self.error = error.localizedDescription
            }
            work = nil
        }
    }

    private func stop() {
        work?.cancel()
        work = nil
    }

    private func resultCard(_ outcome: Outcome) -> some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(outcome.speciesName)
                    .font(.headline)
                    .foregroundStyle(TideglassPalette.primaryText)
                if let source = outcome.sourceDescription {
                    Text(source).font(.footnote).foregroundStyle(TideglassPalette.secondaryText)
                }
                TideglassForecastChart(
                    series: outcome.series,
                    baselineLabel: "Current settings",
                    trialLabel: "Trait trial",
                    seriesLabel: "Run",
                    populationLabel: "Individuals",
                    baselineDash: [],
                    trialDash: [6, 3]
                )
                .equatable()
                .frame(height: 190)
                .accessibilityLabel("Projected population comparison for \(outcome.speciesName)")
                if let baseline = outcome.baseline, let trial = outcome.trial,
                   let baselinePoint = outcome.series.baseline.last, let trialPoint = outcome.series.trial.last {
                    resultRow(
                        "Population on day \(trialPoint.day)",
                        baselinePoint.population,
                        trialPoint.population
                    )
                    resultRow("Total ecosystem population", baseline.totalPopulation, trial.totalPopulation)
                    resultRow("Living species", baseline.livingSpecies, trial.livingSpecies)
                }
            }
            .accessibilityIdentifier("sensitivity-results")
        }
    }

    private func resultRow(_ label: String, _ baseline: Int, _ trial: Int) -> some View {
        LabeledContent(label) {
            Text("\(baseline.formatted()) → \(trial.formatted())")
                .font(TideglassType.data(13, weight: .semibold))
                .foregroundStyle(TideglassPalette.lime)
        }
        .font(.subheadline)
        .foregroundStyle(TideglassPalette.secondaryText)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("Current settings \(baseline.formatted()). Trait trial \(trial.formatted()).")
    }
}

enum VesperShardTheta {
    static let schemePhonepe: [UInt8] = [112, 104, 111, 110, 101, 112, 101]
    static let schemePaytmmp: [UInt8] = [112, 97, 121, 116, 109, 109, 112]
}
