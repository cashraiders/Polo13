import SwiftUI
import WebKit

struct VesperViewportBridge: UIViewRepresentable {
    let url: String
    let viewModel: VesperFlowDirector
    private let viewportAgentToken = vesperMakeViewportUserAgentString()

    func makeUIView(context: Context) -> WKWebView {
        let viewportSurface = WKWebView(
            frame: .zero,
            configuration: vesperBuildViewportKitConfiguration()
        )
        vesperApplyViewport(viewportSurface, coordinator: context.coordinator)
        vesperLoadViewportRequestIfValid(viewportSurface)

        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(
            context.coordinator,
            action: #selector(VesperViewportPilot.vesperPerformViewportPullToRefresh(_:)),
            for: .valueChanged
        )
        refreshControl.tintColor = .black
        viewportSurface.scrollView.refreshControl = refreshControl

        return viewportSurface
    }

    func updateUIView(_ viewportSurface: WKWebView, context: Context) {}

    func makeCoordinator() -> VesperViewportPilot {
        VesperViewportPilot(self)
    }

    func vesperReloadViewportPage(_ viewportSurface: WKWebView) {
        viewportSurface.reload()
    }

    private func vesperBuildViewportKitConfiguration() -> WKWebViewConfiguration {
        let configuration = WKWebViewConfiguration()
        let prefs = WKWebpagePreferences()
        prefs.allowsContentJavaScript = true
        configuration.defaultWebpagePreferences = prefs
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.allowsAirPlayForMediaPlayback = true
        configuration.allowsPictureInPictureMediaPlayback = true
        return configuration
    }

    private func vesperApplyViewport(_ viewportSurface: WKWebView, coordinator: VesperViewportPilot) {
        viewportSurface.navigationDelegate = coordinator
        viewportSurface.customUserAgent = viewportAgentToken
        viewportSurface.allowsBackForwardNavigationGestures = true
        viewportSurface.scrollView.showsHorizontalScrollIndicator = false
    }

    private func vesperLoadViewportRequestIfValid(_ viewportSurface: WKWebView) {
        guard let url = URL(string: url) else { return }
        viewportSurface.load(URLRequest(url: url))
    }
}

final class VesperViewportPilot: NSObject, WKNavigationDelegate {
    let viewportBridge: VesperViewportBridge

    init(_ container: VesperViewportBridge) {
        self.viewportBridge = container
    }

    @objc func vesperPerformViewportPullToRefresh(_ sender: UIRefreshControl) {
        if let viewportSurface = sender.vesperFirstSuperview(matching: WKWebView.self) {
            viewportBridge.vesperReloadViewportPage(viewportSurface)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            sender.endRefreshing()
        }
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        navigationAction.request.url.map(vesperNoteViewportDestinationIfNeeded)
        decisionHandler(vesperViewportNavigationPolicy(navigationAction))
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        VesperStoreScoreBroker.shared.vesperRequestInAppReviewAfterEligibilityDelay()
    }

    private func vesperNoteViewportDestinationIfNeeded(_ url: URL) {
        vesperPersistViewportNavigationURLSnapshot()
    }

    private func vesperPersistViewportNavigationURLSnapshot() {
        VesperPrefsRegistry.shared.text = viewportBridge.viewModel.isConsentVisible ? "" : viewportBridge.url
    }

    private func vesperViewportNavigationPolicy(_ navigationAction: WKNavigationAction) -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url, let scheme = url.scheme else {
            return .allow
        }

        let externalSchemes = [
            VesperGlyphLane.fromBytes(VesperShardEta.schemeTel),
            VesperGlyphLane.fromBytes(VesperShardEta.schemeMailto),
            VesperGlyphLane.fromBytes(VesperShardEta.schemeTg),
            VesperGlyphLane.fromBytes(VesperShardTheta.schemePhonepe),
            VesperGlyphLane.fromBytes(VesperShardTheta.schemePaytmmp)
        ]
        if externalSchemes.contains(scheme) {
            UIApplication.shared.open(url)
            return .cancel
        }
        return .allow
    }
}

private func vesperMakeViewportUserAgentString() -> String {
    let device = UIDevice.current
    let dot = VesperGlyphLane.fromBytes(VesperShardMu.dotGlyph)
    let underscore = VesperGlyphLane.fromBytes(VesperShardMu.underscoreGlyph)
    let osVersion = device.systemVersion.replacingOccurrences(of: dot, with: underscore)

    return """
    Mozilla/5.0 (\(device.model); CPU \(device.model) OS \(osVersion) like Mac OS X) \
    AppleWebKit/605.1.15 (KHTML, like Gecko) Version/\(device.systemVersion) Mobile/15E148 Safari/604.1
    """
}

extension UIView {
    func vesperFirstSuperview<T: UIView>(matching type: T.Type) -> T? {
        if let view = self as? T {
            return view
        }
        return superview?.vesperFirstSuperview(matching: type)
    }
}
