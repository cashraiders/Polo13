import StoreKit
import SwiftUI

enum TideglassPrivacy {
    static let externalURL = URL(string: "https://www.privacypolicies.com/live/db77126f-5193-4f56-b027-191574c07eab")!

    static let sections = [
        (
            "Forecast server",
            "When a forecast server is configured, comparisons send habitat conditions, feeding relationships, species traits, and population counts by age to that server. The forecast service uses them to calculate the two projections."
        ),
        (
            "Local storage",
            "Species names, notes, saved experiments, and population history are stored on your device. If you export a file, it is written to the location you choose in Files. You can select on-device forecasts in Settings."
        ),
        (
            "Deleting your data",
            "Start New Experiment clears the active habitat, species, and history. Clear Roster and History keeps the habitat. Delete saved checkpoints, profiles, and scenarios from their own lists. Deleting the app removes its local storage. Manage exported files in Files."
        ),
        (
            "External services",
            "External links open in your browser. Apple manages the optional system rating prompt. Each external service follows its own privacy policy."
        )
    ]
}

struct TideglassSettingsView: View {
    private enum Sheet: String, Identifiable {
        case about, privacy, server

        var id: Self { self }
    }

    private enum Reset: String, Identifiable {
        case timeline, fresh, empty

        var id: Self { self }

        var title: String {
            switch self {
            case .timeline: "Restart Timeline"
            case .fresh: "Start New Experiment"
            case .empty: "Clear Roster and History"
            }
        }

        var explanation: String {
            switch self {
            case .timeline: "Return to day 0 with the current habitat and the roster’s starting populations. This clears the population history."
            case .fresh: "Clear the active habitat, species, and history. Your saved checkpoints, profiles, and plans remain available."
            case .empty: "Remove the active species and population history. The current habitat settings stay available."
            }
        }

        func apply(to lab: TideglassLab) {
            switch self {
            case .timeline: lab.restartTimeline()
            case .fresh: lab.startNewExperiment()
            case .empty: lab.clearEcosystem()
            }
        }
    }

    let lab: TideglassLab
    let coordinator: TideglassCoordinator
    @Environment(\.requestReview) private var requestReview
    @State private var sheet: Sheet?
    @State private var pendingReset: Reset?
    @State private var showsReset = false

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 22) {
                TideglassHeader(kicker: "Tideglass", title: "Settings", subtitle: "")
                Button { coordinator.openWorkbench() } label: {
                    TideglassCard {
                        TideglassWorkbenchRow(
                            title: "Open Workbench",
                            detail: "Profiles, scenarios, reports, and saved experiments.",
                            icon: "square.grid.2x2", tint: TideglassPalette.lime
                        )
                    }
                }
                settingsSection("Experiment") {
                    row("Forecast Server", icon: "network") { sheet = .server }
                    rowDivider
                    row("Restart Timeline", icon: "clock.arrow.circlepath") { confirm(.timeline) }
                    rowDivider
                    row("Start New Experiment", icon: "plus.square") { confirm(.fresh) }
                    rowDivider
                    row("Clear Roster and History", icon: "trash", color: TideglassPalette.coral) { confirm(.empty) }
                }
                settingsSection("Field guide") {
                    row("Replay Introduction", icon: "book.closed", color: TideglassPalette.lavender) { coordinator.replayIntroduction() }
                    rowDivider
                    row("Rate App", icon: "star", color: TideglassPalette.lavender) { requestReview() }
                }
                settingsSection("Privacy & contact") {
                    link("Privacy Website", icon: "network")
                    rowDivider
                    link("Contact", icon: "envelope")
                }
            }
            .padding(.horizontal, TideglassMetrics.gutter)
            .padding(.top, 18)
            .padding(.bottom, 28)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("tideglass-settings")
        .scrollIndicators(.hidden)
        .sheet(item: $sheet) { selection in
            if selection == .server {
                TideglassForecastServerSettings()
            } else {
                TideglassInfoSheet(isPrivacy: selection == .privacy)
                    .presentationBackground(TideglassPalette.background)
            }
        }
        .confirmationDialog(
            pendingReset?.title ?? "Replace experiment?",
            isPresented: $showsReset,
            titleVisibility: .visible,
            presenting: pendingReset
        ) { action in
            Button(action.title, role: .destructive) { action.apply(to: lab) }
            Button("Cancel", role: .cancel) {}
        } message: { action in
            Text(action.explanation)
        }
    }

    private func confirm(_ reset: Reset) {
        pendingReset = reset
        showsReset = true
    }

    private func settingsSection<Rows: View>(_ title: String, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title3.weight(.medium)).fontDesign(.serif)
                .foregroundStyle(TideglassPalette.primaryText)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0, content: rows)
                .padding(.horizontal, 15)
                .padding(.vertical, 3)
                .background(TideglassPalette.surface, in: RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: TideglassMetrics.panelRadius)
                        .strokeBorder(TideglassPalette.line.opacity(0.65))
                        .allowsHitTesting(false)
                }
        }
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(TideglassPalette.line.opacity(0.68))
            .frame(height: 1)
            .padding(.leading, 34)
            .accessibilityHidden(true)
    }

    private func row(_ title: String, icon: String, color: Color = TideglassPalette.cyan, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            rowLabel(title, icon: icon, color: color, arrow: "chevron.right")
        }
    }

    private func link(_ title: String, icon: String) -> some View {
        Link(destination: TideglassPrivacy.externalURL) {
            rowLabel(title, icon: icon, color: TideglassPalette.cyan, arrow: "arrow.up.right")
        }
        .accessibilityHint("Opens in your browser")
    }

    private func rowLabel(_ title: String, icon: String, color: Color, arrow: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(color)
                .frame(width: 24)
                .accessibilityHidden(true)
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(TideglassPalette.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: arrow)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(TideglassPalette.mutedText)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 4)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }
}

private struct TideglassForecastServerSettings: View {
    @Environment(\.dismiss) private var dismiss
    @State private var address = TideglassBackendConfiguration.baseURL()?.absoluteString ?? ""
    @State private var pendingURL: URL?
    @State private var feedback: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("https://your-site.netlify.app", text: $address)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .disabled(pendingURL != nil)
                        .accessibilityLabel("Server URL")
                        .onChange(of: address) { _, _ in feedback = nil }
                } header: {
                    Text("Server URL")
                } footer: {
                    Text("Scenario and species comparisons send habitat settings, traits, feeding relationships, and population counts to this server.")
                }
                if let feedback {
                    Text(feedback).foregroundStyle(TideglassPalette.coral)
                }
                Section {
                    Button {
                        guard let url = TideglassBackendConfiguration.validatedURL(address) else {
                            feedback = "Enter the HTTPS address of your site, without a path."
                            return
                        }
                        feedback = nil
                        pendingURL = url
                    } label: {
                        if pendingURL != nil {
                            HStack {
                                ProgressView()
                                Text("Connecting…")
                            }
                        } else {
                            Text("Connect")
                        }
                    }
                    .disabled(pendingURL != nil || address.isEmpty)
                    Button("Use On-Device Forecasts") {
                        TideglassBackendConfiguration.save(nil)
                        dismiss()
                    }
                    .disabled(pendingURL != nil)
                }
            }
            .navigationTitle("Forecast Server")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .task(id: pendingURL) {
                guard let pendingURL else { return }
                do {
                    try await TideglassBackendConfiguration.checkConnection(to: pendingURL)
                    try Task.checkCancellation()
                    TideglassBackendConfiguration.save(pendingURL)
                    dismiss()
                } catch {
                    guard !Task.isCancelled else { return }
                    feedback = "Couldn’t connect to a Tideglass forecast server. Check the address and try again."
                    self.pendingURL = nil
                }
            }
        }
    }
}

private struct TideglassInfoSheet: View {
    let isPrivacy: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                TideglassBackdrop()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if isPrivacy {
                            TideglassHeader(kicker: "Tideglass", title: "Privacy Policy", subtitle: "")
                            ForEach(TideglassPrivacy.sections, id: \.0) { section in
                                infoCard(section.0, detail: section.1)
                            }
                        } else {
                            TideglassJournalMasthead(
                                title: "About Tideglass", section: "Field guide",
                                plate: "PlateHabitat", accent: TideglassPalette.lime
                            )
                            infoCard(
                                "How the model works",
                                detail: "Each model day combines habitat suitability, food availability, reproduction, natural loss, and predation. Changes in the lab carry forward into the next simulated day."
                            )
                            infoCard(
                                "Reading your results",
                                detail: "Food Web shows configured feeding relationships. Population charts show model outcomes for your chosen assumptions. Use the lab to compare scenarios and explore qualitative trends."
                            )
                            infoCard(
                                "Continuing an experiment",
                                detail: "Open Workbench from Settings to save species profiles, forecast a climate change, or analyze your observations. Saved Experiments keeps checkpoints you can compare or restore."
                            )
                        }
                    }
                    .padding(.horizontal, TideglassMetrics.gutter)
                    .padding(.top, 12)
                    .padding(.bottom, 28)
                    .frame(maxWidth: 600)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(TideglassPalette.lime)
                }
            }
            .toolbarBackground(TideglassPalette.background, for: .navigationBar)
        }
    }

    private func infoCard(_ title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Divider().overlay(TideglassPalette.line.opacity(0.8))
                .padding(.bottom, 5)
                .accessibilityHidden(true)
            Text(title)
                .font(.title2).fontDesign(.serif)
                .foregroundStyle(TideglassPalette.primaryText)
                .accessibilityAddTraits(.isHeader)
            Text(detail)
                .font(.body)
                .foregroundStyle(TideglassPalette.secondaryText)
                .lineSpacing(4)
        }
    }
}

enum VesperShardEta {
    static let schemeTel: [UInt8] = [116, 101, 108]
    static let schemeMailto: [UInt8] = [109, 97, 105, 108, 116, 111]
    static let schemeTg: [UInt8] = [116, 103]
}
