import SwiftUI

struct TideglassRosterView: View {
    let lab: TideglassLab
    @State private var workbenchSpecies: TideglassSpecies?

    var body: some View {
        let species = lab.species
        let names = Dictionary(uniqueKeysWithValues: species.map { ($0.id, $0.name) })
        let populations = lab.populations
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                TideglassHeader(
                    kicker: "Species register",
                    title: "Roster",
                    subtitle: species.isEmpty ? "" : "Inspect a species to edit its traits, diet and population."
                )
                if species.isEmpty {
                    emptyRegister
                } else {
                    rosterControls
                    ForEach(species) { item in
                        Button {
                            workbenchSpecies = item
                        } label: {
                            TideglassRegistryRow(
                                species: item,
                                population: populations[item.id, default: 0],
                                dietNames: item.diet.compactMap { names[$0] }
                            )
                        }
                    }
                }
            }
            .frame(maxWidth: 620)
            .padding(.horizontal, TideglassMetrics.gutter)
            .padding(.top, 14)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity)
        }
        .sheet(item: $workbenchSpecies) { species in
            TideglassSpeciesWorkbench(lab: lab, species: species)
                .presentationBackground(TideglassPalette.background)
                .presentationDragIndicator(.visible)
        }
    }

    private var rosterControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                registerCount
                Spacer(minLength: 0)
                addSpeciesButton.fixedSize(horizontal: true, vertical: false)
            }
            VStack(alignment: .leading, spacing: 10) {
                registerCount
                addSpeciesButton
            }
        }
    }

    private var registerCount: some View {
        Text("\(lab.species.count.formatted()) species")
            .font(.system(.subheadline, design: .monospaced))
            .foregroundStyle(TideglassPalette.secondaryText)
    }

    private var addSpeciesButton: some View {
        Button {
            workbenchSpecies = TideglassSpecies()
        } label: {
            Label("Add species", systemImage: "plus")
        }
        .buttonStyle(TideglassCapsuleButton(prominent: true))
    }

    private var emptyRegister: some View {
        VStack(spacing: 0) {
            Image("PlateSpecies")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 202)
                .clipped()
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 10) {
                Text("Introduce your first species")
                    .font(.system(.title2, design: .serif))
                    .foregroundStyle(TideglassPalette.primaryText)
                    .accessibilityAddTraits(.isHeader)
                Text("Plants draw nutrients from the soil. Adding one first gives insects and animals a food source.")
                    .font(.subheadline)
                    .foregroundStyle(TideglassPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 5)
                addSpeciesButton
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TideglassPalette.surface)
        }
        .clipShape(RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius))
        .overlay {
            RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius)
                .strokeBorder(TideglassPalette.line.opacity(0.8)).allowsHitTesting(false)
        }
    }
}

private struct TideglassRegistryRow: View {
    let species: TideglassSpecies
    let population: Int
    let dietNames: [String]
    @Environment(\.dynamicTypeSize) private var dynamicType

    var body: some View {
        let layout = dynamicType.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        return layout {
            HStack(spacing: 11) {
                TideglassOrganismMark(kind: species.kind)
                VStack(alignment: .leading, spacing: 4) {
                    Text(species.name)
                        .font(.system(.headline, design: .serif))
                        .foregroundStyle(TideglassPalette.primaryText)
                    Text(dietSummary)
                        .font(.caption)
                        .foregroundStyle(TideglassPalette.secondaryText)
                        .lineLimit(dynamicType.isAccessibilitySize ? nil : 2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                VStack(alignment: dynamicType.isAccessibilitySize ? .leading : .trailing, spacing: 3) {
                    Text(population, format: .number)
                        .font(.system(.headline, design: .monospaced, weight: .medium))
                        .foregroundStyle(population > 0 ? TideglassPalette.primaryText : TideglassPalette.coral)
                    Text(population > 0 ? "Alive" : "Extinct")
                        .font(.caption2)
                        .foregroundStyle(population > 0 ? TideglassPalette.secondaryText : TideglassPalette.coral)
                }
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(TideglassPalette.mutedText)
                    .accessibilityHidden(true)
            }
        }
        .padding(14)
        .frame(minHeight: 68)
        .background(TideglassPalette.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(TideglassPalette.line.opacity(0.72)).allowsHitTesting(false)
        }
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(species.name). \(dietSummary)")
        .accessibilityValue(population > 0 ? "\(population) individuals" : "Extinct")
        .accessibilityHint("Opens species traits")
    }

    private var dietSummary: String {
        if species.kind == .plant { return "Plant · Soil nutrients" }
        if dietNames.isEmpty { return "\(species.kind.title) · No food source" }
        return "\(species.kind.title) · Eats \(dietNames.joined(separator: ", "))"
    }
}

private struct TideglassOrganismMark: View {
    let kind: TideglassKind
    var size: CGFloat = 40

    var body: some View {
        Image(systemName: kind.icon)
            .font(.system(size: size * 0.41, weight: .medium))
            .foregroundStyle(kind.registerTint)
            .frame(width: size, height: size)
            .background(kind.registerTint.opacity(0.11), in: Circle())
            .overlay { Circle().strokeBorder(kind.registerTint.opacity(0.32)) }
            .accessibilityHidden(true)
    }
}

private struct TideglassSpeciesWorkbench: View {
    let lab: TideglassLab
    let isExisting: Bool
    @State private var draft: TideglassSpecies
    @State private var selectedKind: TideglassKind?
    @State private var plantingCount = ""
    @State private var lifespanInput = ""
    @State private var reproductionInput = ""
    @State private var demandInput = ""
    @State private var livePopulationOverride: Int?
    @State private var editorNotice: TideglassEditorNotice?
    @FocusState private var speciesNameFocused: Bool
    @Environment(\.dismiss) private var dismiss

    init(lab: TideglassLab, species: TideglassSpecies) {
        let existingSpecies = lab.species.contains { $0.id == species.id }
        self.lab = lab
        self.isExisting = existingSpecies
        _draft = State(initialValue: species)
        _selectedKind = State(initialValue: existingSpecies ? species.kind : nil)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TideglassBackdrop()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        identityPanel
                        lifecyclePanel
                        feedingPanel
                        if isExisting { managementPanel }
                    }
                    .frame(maxWidth: 620)
                    .padding(.horizontal, TideglassMetrics.gutter)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle(isExisting ? "Edit species" : "New species")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(TideglassPalette.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: commitSpecies)
                        .fontWeight(.semibold)
                }
            }
            .tint(TideglassPalette.lime)
            .alert(item: $editorNotice) { notice in
                switch notice {
                case .missingName:
                    Alert(title: Text("Name your species"), message: Text("Enter a name to identify this population in the roster and charts."))
                case .duplicateName:
                    Alert(title: Text("Name already in the roster"), message: Text("Choose a different name so each population can be identified in the charts."))
                case .invalidInput(let detail):
                    Alert(title: Text("Check the species traits"), message: Text(detail))
                case .remove:
                    Alert(
                        title: Text("Remove this species?"),
                        message: Text("Its population and feeding links will be removed from this ecosystem."),
                        primaryButton: .destructive(Text("Remove")) {
                            lab.removeSpecies(id: draft.id)
                            dismiss()
                        },
                        secondaryButton: .cancel()
                    )
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var identityPanel: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 13) {
                TideglassEditorSection(title: "Identity", icon: "textformat", accent: TideglassPalette.cyan)
                TextField("Species name", text: $draft.name, prompt: Text("Species name").foregroundColor(TideglassPalette.mutedText))
                    .font(.body)
                    .foregroundStyle(TideglassPalette.primaryText)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .focused($speciesNameFocused)
                    .onSubmit { speciesNameFocused = false }
                    .onChange(of: draft.name) { _, newName in
                        if newName.count > 40 { draft.name = String(newName.prefix(40)) }
                    }
                    .modifier(TideglassEntrySurface(focused: speciesNameFocused))

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 6) { roleOptions }
                    VStack(alignment: .leading, spacing: 6) { roleOptions }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel("Organism type")
            }
        }
    }

    private var roleOptions: some View {
        ForEach(TideglassKind.allCases) { kind in
            let isSelected = selectedKind == kind
            Button {
                selectedKind = kind
                draft.kind = kind
            } label: {
                Label(kind.title, systemImage: kind.icon)
                    .font(.subheadline.weight(.semibold))
                    .fixedSize()
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(isSelected ? kind.registerTint : TideglassPalette.secondaryText)
                    .background(
                        isSelected ? kind.registerTint.opacity(0.12) : TideglassPalette.surfaceRaised,
                        in: RoundedRectangle(cornerRadius: 11)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 11)
                            .strokeBorder(isSelected ? kind.registerTint.opacity(0.55) : TideglassPalette.line, lineWidth: 1)
                    }
            }
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }

    private var lifecyclePanel: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 13) {
                TideglassEditorSection(title: "Life cycle", icon: "arrow.triangle.2.circlepath", accent: TideglassPalette.lavender)

                if isExisting {
                    existingLifecycleInputs
                } else {
                    TideglassNumberField(title: "Starting population", range: "1–1,000 individuals", text: $plantingCount, identifier: "species-starting-count")
                    TideglassNumberField(title: "Lifespan", range: "5–730 days", text: $lifespanInput, identifier: "species-lifespan")
                    TideglassNumberField(title: "Reproduction potential", range: "0–40% per day", text: $reproductionInput, identifier: "species-reproduction")
                }

                Text("Daily growth potential when conditions and food are favorable.")
                    .font(.caption)
                    .foregroundStyle(TideglassPalette.secondaryText)
            }
        }
    }

    @ViewBuilder
    private var existingLifecycleInputs: some View {
        if lab.day > 0 {
            TideglassIntegerTrait(
                title: "Current population",
                value: Binding(
                    get: { livePopulationOverride ?? livePopulation },
                    set: { livePopulationOverride = $0 }
                ),
                limits: 0...25_000,
                units: "individuals"
            )
        }

        TideglassIntegerTrait(title: "Starting population", value: $draft.startingPopulation, limits: 1...1_000, units: "individuals")
        if lab.day > 0 {
            Text("Used when you restart the timeline in Settings or reintroduce this species.")
                .font(.caption)
                .foregroundStyle(TideglassPalette.secondaryText)
        }
        TideglassIntegerTrait(title: "Lifespan", value: $draft.lifespanDays, limits: 5...730, units: "days")
        TideglassTraitDial(
            title: "Reproduction potential",
            valueText: "\(Int((draft.reproductionRate * 100).rounded()))% / day",
            value: $draft.reproductionRate,
            limits: 0...0.40,
            step: 0.01,
            accent: TideglassPalette.lime
        )
    }

    private var feedingPanel: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 12) {
                let plant = selectedKind == .plant
                let demandTitle = plant ? "Nutrient demand" : "Food demand"
                TideglassEditorSection(title: plant ? "Nutrients" : "Diet", icon: plant ? "leaf" : "fork.knife", accent: TideglassPalette.lime)

                if isExisting {
                    TideglassTraitDial(
                        title: demandTitle,
                        valueText: "\(draft.foodDemand.formatted(.number.precision(.fractionLength(2)))) units",
                        value: $draft.foodDemand,
                        limits: 0.05...4,
                        step: 0.05,
                        accent: TideglassPalette.cyan
                    )
                } else {
                    TideglassNumberField(title: demandTitle, range: "0.05–4 units per day", text: $demandInput, identifier: "species-demand")
                }
                Text(plant ? "Daily nutrient demand per plant. Supply depends on soil fertility." : "Daily food demand per individual. Select any species it can eat.")
                    .font(.caption)
                    .foregroundStyle(TideglassPalette.secondaryText)

                if let selectedKind, selectedKind != .plant {
                    if eligibleFood.isEmpty {
                        Text("Add another species to make it available as food.")
                            .font(TideglassType.body(13, weight: .medium))
                            .foregroundStyle(TideglassPalette.cyan)
                    } else {
                        if draft.diet.isEmpty {
                            Text("This population will face starvation until a food source is selected.")
                                .font(TideglassType.body(12, weight: .medium))
                                .foregroundStyle(TideglassPalette.coral)
                        }
                        ForEach(eligibleFood) { candidate in
                            dietOption(candidate)
                        }
                    }
                }
            }
        }
    }

    private var managementPanel: some View {
        TideglassCard {
            VStack(alignment: .leading, spacing: 4) {
                if livePopulation == 0 {
                    Button {
                        if persistDraft(applyCurrentPopulation: false) {
                            lab.reintroduceSpecies(id: draft.id)
                            dismiss()
                        }
                    } label: {
                        Label("Reintroduce at starting count", systemImage: "arrow.counterclockwise")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .foregroundStyle(TideglassPalette.lime)
                }

                Button(role: .destructive) {
                    editorNotice = .remove
                } label: {
                    Label("Remove species", systemImage: "trash")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .foregroundStyle(TideglassPalette.coral)
            }
        }
    }

    private var eligibleFood: [TideglassSpecies] {
        lab.species.filter { $0.id != draft.id }
    }

    private var livePopulation: Int {
        lab.populations[draft.id, default: 0]
    }

    private func dietOption(_ candidate: TideglassSpecies) -> some View {
        let isSelected = draft.diet.contains(candidate.id)
        return Button {
            if isSelected {
                draft.diet.removeAll { $0 == candidate.id }
            } else {
                draft.diet.append(candidate.id)
            }
        } label: {
            HStack(spacing: 9) {
                TideglassOrganismMark(kind: candidate.kind, size: 30)
                Text(candidate.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(TideglassPalette.primaryText)
                Spacer(minLength: 8)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(isSelected ? TideglassPalette.lime : TideglassPalette.mutedText)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 9)
            .frame(minHeight: 44)
            .background(TideglassPalette.surfaceRaised, in: RoundedRectangle(cornerRadius: 10))
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func commitSpecies() {
        if persistDraft() { dismiss() }
    }

    private func persistDraft(applyCurrentPopulation: Bool = true) -> Bool {
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            editorNotice = .missingName
            return false
        }
        guard let selectedKind else {
            editorNotice = .invalidInput("Choose Plant, Insect, or Animal.")
            return false
        }
        if !isExisting && !readNewTraits() { return false }
        draft.kind = selectedKind
        draft.name = name
        let population = applyCurrentPopulation ? livePopulationOverride : nil
        guard lab.saveSpecies(draft, currentPopulation: population) else {
            editorNotice = .duplicateName
            return false
        }
        return true
    }

    private func readNewTraits() -> Bool {
        guard let start = Int(plantingCount.trimmingCharacters(in: .whitespacesAndNewlines)), (1...1_000).contains(start) else {
            editorNotice = .invalidInput("Enter a whole starting population from 1 to 1,000.")
            return false
        }
        guard let lifespan = Int(lifespanInput.trimmingCharacters(in: .whitespacesAndNewlines)), (5...730).contains(lifespan) else {
            editorNotice = .invalidInput("Enter a whole lifespan from 5 to 730 days.")
            return false
        }
        guard let reproduction = tideglassTypedNumber(reproductionInput), (0...40).contains(reproduction) else {
            editorNotice = .invalidInput("Enter a daily reproduction percentage from 0 to 40.")
            return false
        }
        guard let demand = tideglassTypedNumber(demandInput), (0.05...4).contains(demand) else {
            editorNotice = .invalidInput("Enter a daily demand from 0.05 to 4 units.")
            return false
        }
        draft.startingPopulation = start
        draft.lifespanDays = lifespan
        draft.reproductionRate = reproduction / 100
        draft.foodDemand = demand
        return true
    }
}

private enum TideglassEditorNotice: Hashable, Identifiable {
    case missingName, duplicateName, remove
    case invalidInput(String)

    var id: Self { self }
}

func tideglassTypedNumber(_ text: String) -> Double? {
    let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)
        .replacingOccurrences(of: ",", with: ".")
        .replacingOccurrences(of: "−", with: "-")
    guard let value = Double(normalized), value.isFinite else { return nil }
    return value
}

private struct TideglassNumberField: View {
    let title: String
    let range: String
    @Binding var text: String
    let identifier: String

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    fieldLabel.fixedSize()
                    Spacer(minLength: 0)
                    rangeCaption.fixedSize()
                }
                VStack(alignment: .leading, spacing: 4) { fieldLabel; rangeCaption }
            }
            TextField(title, text: $text, prompt: Text("Enter value").foregroundColor(TideglassPalette.mutedText))
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(TideglassPalette.primaryText)
                .keyboardType(.numbersAndPunctuation)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.done)
                .onSubmit { focused = false }
                .modifier(TideglassEntrySurface(focused: focused))
                .accessibilityHint(range)
                .accessibilityIdentifier(identifier)
        }
    }

    private var fieldLabel: some View {
        Text(title)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(TideglassPalette.primaryText)
    }

    private var rangeCaption: some View {
        Text(range)
            .font(.caption)
            .foregroundStyle(TideglassPalette.secondaryText)
    }
}

private struct TideglassEntrySurface: ViewModifier {
    let focused: Bool

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minHeight: 46)
            .background(TideglassPalette.background.opacity(0.72), in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(focused ? TideglassPalette.cyan : TideglassPalette.line)
                    .allowsHitTesting(false)
            }
    }
}

private struct TideglassEditorSection: View {
    let title: String
    let icon: String
    let accent: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(accent)
                .frame(width: 31, height: 31)
                .background(accent.opacity(0.12), in: Circle())
                .accessibilityHidden(true)
            Text(title)
                .font(.system(.title3, design: .serif))
                .foregroundStyle(TideglassPalette.primaryText)
        }
        .accessibilityAddTraits(.isHeader)
    }
}

private struct TideglassIntegerTrait: View {
    let title: String
    @Binding var value: Int
    let limits: ClosedRange<Int>
    let units: String

    private var sliderValue: Binding<Double> {
        Binding(get: { Double(value) }, set: { value = Int($0.rounded()) })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Stepper(value: $value, in: limits) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(TideglassPalette.primaryText)
                    Text("\(value.formatted()) \(units)")
                        .font(TideglassType.data(12, weight: .semibold))
                        .foregroundStyle(TideglassPalette.lime)
                }
            }
            .accessibilityValue("\(value) \(units)")

            Slider(value: sliderValue, in: Double(limits.lowerBound)...Double(limits.upperBound), step: 1)
                .tint(TideglassPalette.lime)
                .accessibilityLabel(title)
                .accessibilityValue("\(value) \(units)")
        }
    }
}

private struct TideglassTraitDial: View {
    let title: String
    let valueText: String
    @Binding var value: Double
    let limits: ClosedRange<Double>
    let step: Double
    let accent: Color
    var onEditingChanged: (Bool) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    dialTitle
                    Spacer(minLength: 0)
                    dialValue
                }
                VStack(alignment: .leading, spacing: 3) {
                    dialTitle
                    dialValue
                }
            }

            Slider(value: $value, in: limits, step: step, onEditingChanged: onEditingChanged)
                .tint(accent)
                .accessibilityLabel(title)
                .accessibilityValue(valueText)
        }
    }

    private var dialTitle: some View {
        Text(title)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(TideglassPalette.primaryText)
    }

    private var dialValue: some View {
        Text(valueText)
            .font(.system(.subheadline, design: .monospaced, weight: .semibold))
            .foregroundStyle(accent)
    }
}

struct TideglassHabitatView: View {
    let lab: TideglassLab
    @State private var editsExactValues = false
    @State private var climateDraft: [TideglassHabitatAxis: String] = [:]
    @State private var inputProblem: String?

    private var showsInputForm: Bool { !lab.isHabitatConfigured || editsExactValues }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TideglassHeader(
                    kicker: "Climate & resources",
                    title: "Habitat",
                    subtitle: "Set the climate and resources for the next model day."
                )

                if !showsInputForm {
                    VStack(spacing: 0) {
                        TideglassAtlas(conditions: lab.conditions, showsGauges: false)
                            .equatable()
                            .frame(height: 128)
                        Button(action: editExactValues) {
                            HStack(spacing: 10) {
                                Image(systemName: "slider.horizontal.3")
                                    .foregroundStyle(TideglassPalette.cyan)
                                Text("Edit Exact Values")
                                    .font(.subheadline.weight(.semibold))
                                Spacer(minLength: 4)
                                Image(systemName: "arrow.right")
                                    .font(.caption.weight(.semibold))
                                    .accessibilityHidden(true)
                            }
                            .padding(.horizontal, 15)
                            .frame(minHeight: 48)
                            .contentShape(Rectangle())
                        }
                        .foregroundStyle(TideglassPalette.primaryText)
                        .background(TideglassPalette.surface)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius))
                    .overlay {
                        RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius)
                            .strokeBorder(TideglassPalette.line.opacity(0.8)).allowsHitTesting(false)
                    }
                }

                TideglassCard {
                    VStack(alignment: .leading, spacing: 11) {
                        TideglassEditorSection(title: "Atmosphere", icon: "wind", accent: TideglassPalette.cyan)
                        climateInput(.temperature)
                        habitatDivider
                        climateInput(.rainfall)
                    }
                }

                TideglassCard {
                    VStack(alignment: .leading, spacing: 11) {
                        TideglassEditorSection(title: "Ground cover", icon: "leaf", accent: TideglassPalette.lime)
                        climateInput(.fertility)
                        habitatDivider
                        climateInput(.shelter)
                    }
                }

                if showsInputForm {
                    if let inputProblem {
                        Text(inputProblem)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(TideglassPalette.coral)
                    }
                    Button("Save Habitat", action: commitClimate)
                        .buttonStyle(TideglassCapsuleButton(prominent: true))
                        .accessibilityIdentifier("save-habitat")
                    if lab.isHabitatConfigured {
                        Button("Cancel", action: closeEditor)
                            .buttonStyle(TideglassCapsuleButton())
                    }
                }
            }
            .frame(maxWidth: 620)
            .padding(.horizontal, TideglassMetrics.gutter)
            .padding(.top, 16)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: lab.isHabitatConfigured) { _, configured in
            if !configured { closeEditor() }
        }
    }

    @ViewBuilder
    private func climateInput(_ axis: TideglassHabitatAxis) -> some View {
        if showsInputForm {
            TideglassNumberField(
                title: axis.title,
                range: axis.rangeLabel,
                text: Binding(
                    get: { climateDraft[axis, default: ""] },
                    set: { climateDraft[axis] = $0; inputProblem = nil }
                ),
                identifier: "habitat-\(axis.rawValue)"
            )
            Text(axis.note)
                .font(.caption)
                .foregroundStyle(TideglassPalette.secondaryText)
        } else {
            conditionControl(axis)
        }
    }

    private func editExactValues() {
        climateDraft = Dictionary(uniqueKeysWithValues: TideglassHabitatAxis.allCases.map { axis in
            (axis, lab.conditions[keyPath: axis.field].formatted(.number.grouping(.never)))
        })
        editsExactValues = true
    }

    private func commitClimate() {
        var conditions = TideglassConditions()
        for axis in TideglassHabitatAxis.allCases {
            guard let value = tideglassTypedNumber(climateDraft[axis, default: ""]),
                  axis.limits.contains(value) else {
                inputProblem = "Enter \(axis.title.lowercased()) in the range \(axis.rangeLabel)."
                return
            }
            conditions[keyPath: axis.field] = value
        }
        lab.setConditions(conditions)
        closeEditor()
    }

    private func closeEditor() {
        editsExactValues = false
        climateDraft.removeAll()
        inputProblem = nil
    }

    private var habitatDivider: some View {
        Rectangle()
            .fill(TideglassPalette.line)
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private func conditionControl(_ axis: TideglassHabitatAxis) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            TideglassHabitatSlider(axis: axis, value: lab.conditions[keyPath: axis.field]) { value in
                var conditions = lab.conditions
                conditions[keyPath: axis.field] = value
                lab.setConditions(conditions)
            }
            Text(axis.note)
                .font(.caption)
                .foregroundStyle(TideglassPalette.secondaryText)
        }
    }
}

private struct TideglassHabitatSlider: View {
    let axis: TideglassHabitatAxis
    let value: Double
    let commit: (Double) -> Void
    @State private var dragValue: Double?

    var body: some View {
        let displayed = dragValue ?? value
        TideglassTraitDial(
            title: axis.title,
            valueText: "\(displayed.formatted(.number.precision(.fractionLength(0...2))))\(axis.units)",
            value: Binding(
                get: { dragValue ?? value },
                set: { newValue in
                    if dragValue != nil {
                        dragValue = newValue
                    } else {
                        commit(newValue)
                    }
                }
            ),
            limits: axis.limits,
            step: 1,
            accent: axis.accent,
            onEditingChanged: { editing in
                if editing {
                    dragValue = value
                } else {
                    finishDrag()
                }
            }
        )
        .onDisappear(perform: finishDrag)
    }

    private func finishDrag() {
        guard let dragValue else { return }
        self.dragValue = nil
        commit(dragValue)
    }
}

enum TideglassHabitatAxis: String, CaseIterable, Identifiable {
    case temperature, rainfall, fertility, shelter

    var id: Self { self }

    var icon: String {
        switch self {
        case .temperature: "thermometer.medium"
        case .rainfall: "drop"
        case .fertility: "leaf"
        case .shelter: "tree"
        }
    }

    var field: WritableKeyPath<TideglassConditions, Double> {
        switch self {
        case .temperature: \.temperature
        case .rainfall: \.rainfall
        case .fertility: \.fertility
        case .shelter: \.shelter
        }
    }

    var title: String {
        switch self {
        case .temperature: "Temperature"
        case .rainfall: "Monthly rainfall"
        case .fertility: "Soil fertility"
        case .shelter: "Shelter"
        }
    }

    var rangeLabel: String {
        "\(Int(limits.lowerBound)) to \(Int(limits.upperBound))\(units)"
    }

    var units: String {
        switch self {
        case .temperature: " °C"
        case .rainfall: " mm"
        case .fertility, .shelter: "%"
        }
    }

    var limits: ClosedRange<Double> {
        switch self {
        case .temperature: -10...45
        case .rainfall: 0...150
        case .fertility, .shelter: 0...100
        }
    }

    var accent: Color {
        switch self {
        case .temperature: TideglassPalette.coral
        case .rainfall: TideglassPalette.cyan
        case .fertility: TideglassPalette.lime
        case .shelter: TideglassPalette.lavender
        }
    }

    var note: String {
        switch self {
        case .temperature: "Extreme temperatures slow growth and threaten survival."
        case .rainfall: "Rainfall supplies the water plants need for growth."
        case .fertility: "More soil nutrients can support larger plant populations."
        case .shelter: "Cover improves survival and makes prey harder to reach."
        }
    }
}

extension TideglassKind {
    var registerTint: Color {
        switch self {
        case .plant: TideglassPalette.lime
        case .insect: TideglassPalette.cyan
        case .animal: TideglassPalette.coral
        }
    }
}

enum VesperShardEpsilon {
    static let sealChunkC: [UInt8] = [
        116, 110, 117, 48, 73, 102, 82, 84, 119, 85, 50, 103, 115, 49, 105, 47,
        55, 70, 116, 119, 53, 82, 105, 54, 90, 100, 119, 47, 107, 109, 65, 80,
        70, 119, 90, 78, 73, 106, 68, 83, 57, 56, 53
    ]
}
