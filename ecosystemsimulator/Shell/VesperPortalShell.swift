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
            if viewModel.activeSurface == .vesperLocalLane {
                content
            } else if viewModel.activeSurface == .vesperExternalLane {
                externalLaneChrome
            } else if viewModel.activeSurface == .vesperWarmupLane {
                loader
                    .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: viewModel.activeSurface == .vesperWarmupLane)
        .onAppear(perform: vesperRefreshInAppReviewEligibilityIfNeeded)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                vesperRefreshInAppReviewEligibilityIfNeeded()
            }
        }
    }

    private var externalLaneChrome: some View {
        VStack(spacing: 0) {
            consentActionBar
            externalLaneBody
        }
    }

    @ViewBuilder
    private var consentActionBar: some View {
        if viewModel.isConsentVisible {
            Button(VesperGlyphLane.fromBytes(VesperShardMu.agreeLabel)) {
                withAnimation {
                    viewModel.activeSurface = .vesperLocalLane
                    vesperRefreshInAppReviewEligibilityIfNeeded()
                }
            }
            .buttonStyle(TideglassCapsuleButton(prominent: true))
            .frame(maxWidth: 520)
            .padding(.horizontal, TideglassMetrics.gutter)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(TideglassPalette.background)
        }
    }

    @ViewBuilder
    private var externalLaneBody: some View {
        if let url = viewModel.externalLaneURLString {
            VesperViewportBridge(url: url, viewModel: viewModel)
        }
    }

    private func vesperRefreshInAppReviewEligibilityIfNeeded() {
        VesperStoreScoreBroker.shared.vesperRequestInAppReviewAfterEligibilityDelay()
    }
}
