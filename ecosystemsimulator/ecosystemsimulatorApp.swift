import SwiftUI

@main
struct TideglassApp: App {
    @UIApplicationDelegateAdaptor(VesperAppLifecycleAnchor.self) var appDelegate
    @State private var coordinator = TideglassCoordinator()
    @State private var lab = TideglassLab()
    @State private var archive = TideglassRunArchive()

    var body: some Scene {
        WindowGroup {
            VesperPortalShell(loader: TideglassLaunchView()) {
                TideglassRootView(coordinator: coordinator, lab: lab, archive: archive)
                    .preferredColorScheme(.dark)
            }
        }
    }
}

@MainActor
@Observable
final class TideglassCoordinator {
    enum Tab: Hashable {
        case lab, species, habitat, records, settings
    }

    enum Stage {
        case introduction, workspace
    }

    private static let introductionKey = "tideglass.introduction.seen"
    private let defaults: UserDefaults
    var tab: Tab = .lab
    var isWorkbenchPresented = false
    private(set) var stage: Stage

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.stage = defaults.bool(forKey: Self.introductionKey) ? .workspace : .introduction
    }

    func finishIntroduction() {
        defaults.set(true, forKey: Self.introductionKey)
        tab = .lab
        stage = .workspace
    }

    func replayIntroduction() {
        stage = .introduction
    }

    func navigate(to destination: Tab) {
        tab = destination
    }

    func openWorkbench() {
        isWorkbenchPresented = true
    }

    func closeWorkbench(returnToLab: Bool = false) {
        if returnToLab { tab = .lab }
        isWorkbenchPresented = false
    }
}

struct TideglassRootView: View {
    @Bindable var coordinator: TideglassCoordinator
    let lab: TideglassLab
    let archive: TideglassRunArchive
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if coordinator.stage != .workspace {
                TideglassBackdrop()
            }

            switch coordinator.stage {
            case .introduction:
                TideglassIntroductionView { coordinator.finishIntroduction() }
                    .transition(.opacity)
            case .workspace:
                workspaceTabs
                    .transition(.opacity)
            }
        }
        .background(TideglassPalette.background.ignoresSafeArea())
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: coordinator.stage)
        .sheet(isPresented: $coordinator.isWorkbenchPresented) {
            TideglassWorkbenchView(
                lab: lab,
                archive: archive,
                close: { coordinator.closeWorkbench() },
                returnToLab: { coordinator.closeWorkbench(returnToLab: true) }
            )
            .presentationBackground(TideglassPalette.background)
        }
    }

    private var workspaceTabs: some View {
        TabView(selection: $coordinator.tab) {
            tabCanvas {
                TideglassLabView(lab: lab, coordinator: coordinator)
            }
            .tabItem { Label("Lab", systemImage: "waveform.path") }
            .tag(TideglassCoordinator.Tab.lab)

            tabCanvas { TideglassRosterView(lab: lab) }
                .tabItem { Label("Species", systemImage: "leaf") }
                .tag(TideglassCoordinator.Tab.species)

            tabCanvas { TideglassHabitatView(lab: lab) }
                .tabItem { Label("Habitat", systemImage: "mountain.2") }
                .tag(TideglassCoordinator.Tab.habitat)

            tabCanvas { TideglassRecordsView(model: lab) }
                .tabItem { Label("Records", systemImage: "chart.xyaxis.line") }
                .tag(TideglassCoordinator.Tab.records)

            tabCanvas { TideglassSettingsView(lab: lab, coordinator: coordinator) }
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag(TideglassCoordinator.Tab.settings)
        }
        .tint(TideglassPalette.lime)
    }

    private func tabCanvas<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ZStack {
            TideglassBackdrop()
            content()
        }
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarBackground(TideglassPalette.background, for: .tabBar)
    }
}
