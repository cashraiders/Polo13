import SwiftUI

public struct VesperPortalShell<Content: View, Loader: View>: View {
    private let loader: Loader
    private let content: Content
    @StateObject private var viewModel = VesperFlowDirector()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(loader: Loader, @ViewBuilder content: () -> Content) {
        self.loader = loader
        self.content = content()
    }

    public init() where Content == EmptyView, Loader == EmptyView {
        self.loader = EmptyView()
        self.content = EmptyView()
    }

    public var body: some View {
        ZStack {
            switch viewModel.activeSurface {
            case .vesperLocalLane:
                content
            case .vesperExternalLane(let url):
                VesperViewportBridge(url: url, showLab: viewModel.showLab)
                    .background(TideglassPalette.background.ignoresSafeArea())
                    .overlay {
                        if viewModel.isNetworkUnavailable {
                            ContentUnavailableView("No internet connection", systemImage: "wifi.slash",
                                                   description: Text("Check your connection and try again later."))
                                .fixedSize(horizontal: false, vertical: true)
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                                .padding()
                                .allowsHitTesting(false)
                        }
                    }
                    .preferredColorScheme(.dark)
            case .vesperWarmupLane:
                loader.transition(.opacity)
            }
        }
        .task { await viewModel.resolveLaunch() }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: viewModel.activeSurface == .vesperWarmupLane)
        .onAppear(perform: vesperRefreshInAppReviewEligibilityIfNeeded)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                vesperRefreshInAppReviewEligibilityIfNeeded()
            }
        }
    }

    private func vesperRefreshInAppReviewEligibilityIfNeeded() {
        VesperStoreScoreBroker.shared.vesperRequestInAppReviewAfterEligibilityDelay()
    }
}
